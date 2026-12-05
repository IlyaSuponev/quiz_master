import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:quiz_master/data/storage/video_file_storage.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/domain/models/quiz.dart';
import 'package:quiz_master/domain/models/quiz_soundtrack.dart';
import 'package:quiz_master/domain/models/topic.dart';
import 'package:quiz_master/domain/music/music_pattern_soundtrack.dart';

class DecodedQuizPackage {
  DecodedQuizPackage({required this.quizzes, required this.temporaryDirectory});

  final List<Quiz> quizzes;
  final Directory? temporaryDirectory;

  Future<void> dispose() async {
    final directory = temporaryDirectory;
    if (directory != null && await directory.exists()) {
      await directory.delete(recursive: true);
    }
  }
}

class QuizPackageCodec {
  QuizPackageCodec({VideoFileStorage? videoStorage})
    : _videoStorage = videoStorage ?? VideoFileStorage.instance;

  static const formatName = 'quizmaster';
  static const currentFormatVersion = 1;
  static const maxPackageBytes = 256 * 1024 * 1024;
  static const maxExpandedBytes = 1024 * 1024 * 1024;
  static const maxEntries = 10000;
  static const maxQuizzes = 1000;
  static const maxMediaBytes = 512 * 1024 * 1024;

  static const _imageExtensions = {'bmp', 'gif', 'jpeg', 'jpg', 'png', 'webp'};
  static const _videoExtensions = {'avi', 'm4v', 'mkv', 'mov', 'mp4', 'webm'};
  static const _audioExtensions = {
    'aac',
    'flac',
    'm4a',
    'mp3',
    'oga',
    'ogg',
    'opus',
    'wav',
  };
  static final _assetNamePattern = RegExp(
    r'^media/[a-f0-9]{64}\.[a-z0-9]{1,10}$',
  );

  final VideoFileStorage _videoStorage;

  Future<Uint8List> encode(
    List<Quiz> quizzes, {
    Set<String> omittedMediaReferences = const {},
  }) async {
    if (quizzes.isEmpty) {
      throw const FormatException('At least one quiz is required.');
    }
    if (quizzes.length > maxQuizzes) {
      throw const FormatException('The package contains too many quizzes.');
    }

    final assets = <String, Uint8List>{};
    final encodedQuizzes = <Map<String, Object?>>[];
    for (final quiz in quizzes) {
      final topics = quiz.topics.toList()
        ..sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
      encodedQuizzes.add({
        'title': quiz.title,
        'description': quiz.description,
        'startSoundtrack': await _encodeSoundtrack(
          quiz.startSoundtrack,
          assets,
          omittedMediaReferences,
        ),
        'questionSoundtrack': await _encodeSoundtrack(
          quiz.questionSoundtrack,
          assets,
          omittedMediaReferences,
        ),
        'winnerSoundtrack': await _encodeSoundtrack(
          quiz.winnerSoundtrack,
          assets,
          omittedMediaReferences,
        ),
        'drawSoundtrack': await _encodeSoundtrack(
          quiz.drawSoundtrack,
          assets,
          omittedMediaReferences,
        ),
        'backgroundSoundtrack': await _encodeSoundtrack(
          quiz.backgroundSoundtrack,
          assets,
          omittedMediaReferences,
        ),
        'backgroundMusicVolumePercent': quiz.backgroundMusicVolumePercent,
        'topics': [
          for (final topic in topics)
            {
              'title': topic.title,
              'description': topic.description,
              'easyQuestion': await _encodeQuestion(
                topic.easyQuestion,
                assets,
                omittedMediaReferences,
              ),
              'hardQuestion': await _encodeQuestion(
                topic.hardQuestion,
                assets,
                omittedMediaReferences,
              ),
            },
        ],
      });
    }

    final manifestBytes = utf8.encode(
      jsonEncode({
        'format': formatName,
        'formatVersion': currentFormatVersion,
        'exportedAt': DateTime.now().toUtc().toIso8601String(),
        'quizCount': encodedQuizzes.length,
      }),
    );
    final quizDocumentBytes = utf8.encode(
      jsonEncode({'quizzes': encodedQuizzes}),
    );
    if (quizDocumentBytes.length > 16 * 1024 * 1024) {
      throw const FormatException('The exported quiz data is too large.');
    }
    if (assets.length + 2 > maxEntries) {
      throw const FormatException('The export contains too many files.');
    }
    final expandedSize =
        manifestBytes.length +
        quizDocumentBytes.length +
        assets.values.fold<int>(0, (total, bytes) => total + bytes.length);
    if (expandedSize > maxExpandedBytes) {
      throw const FormatException('The exported package is too large.');
    }

    final archive = Archive()
      ..add(
        ArchiveFile.bytes('manifest.json', Uint8List.fromList(manifestBytes)),
      )
      ..add(
        ArchiveFile.bytes(
          'quizzes.json',
          Uint8List.fromList(quizDocumentBytes),
        ),
      );
    for (final entry in assets.entries) {
      archive.add(ArchiveFile.bytes(entry.key, entry.value));
    }

    final bytes = ZipEncoder().encodeBytes(archive);
    if (bytes.length > maxPackageBytes) {
      throw const FormatException('The exported package is too large.');
    }
    return bytes;
  }

  Future<DecodedQuizPackage> decode(Uint8List bytes) async {
    if (bytes.isEmpty || bytes.length > maxPackageBytes) {
      throw const FormatException('The package is empty or too large.');
    }

    final archive = ZipDecoder().decodeBytes(bytes, verify: true);
    if (archive.length > maxEntries) {
      throw const FormatException('The package contains too many files.');
    }

    var expandedSize = 0;
    final entries = <String, ArchiveFile>{};
    for (final entry in archive.files) {
      if (entry.isSymbolicLink) {
        throw const FormatException('Symbolic links are not allowed.');
      }
      if (entry.isDirectory) continue;
      if (!_isAllowedEntryName(entry.name)) {
        throw const FormatException(
          'The package contains an invalid file path.',
        );
      }
      if (entries.containsKey(entry.name)) {
        throw const FormatException(
          'The package contains duplicate file paths.',
        );
      }
      expandedSize += entry.size;
      if (expandedSize > maxExpandedBytes) {
        throw const FormatException('The uncompressed package is too large.');
      }
      entries[entry.name] = entry;
    }

    final manifest = _readJsonEntry(entries, 'manifest.json');
    if (manifest['format'] != formatName) {
      throw const FormatException('This is not a QuizMaster package.');
    }
    if (manifest['formatVersion'] != currentFormatVersion) {
      throw FormatException(
        'Unsupported QuizMaster package version: ${manifest['formatVersion']}.',
      );
    }

    final quizDocument = _readJsonEntry(entries, 'quizzes.json');
    final rawQuizzes = quizDocument['quizzes'];
    if (rawQuizzes is! List ||
        rawQuizzes.isEmpty ||
        rawQuizzes.length > maxQuizzes) {
      throw const FormatException('The package contains an invalid quiz list.');
    }
    if (manifest['quizCount'] != rawQuizzes.length) {
      throw const FormatException(
        'The package manifest does not match its contents.',
      );
    }

    final mediaEntries = <String, Uint8List>{};
    final referencedAssets = <String>{};
    final temporaryDirectory = await Directory.systemTemp.createTemp(
      'quizmaster-import-',
    );
    try {
      for (final entry in entries.entries) {
        if (!entry.key.startsWith('media/')) continue;
        if (!_assetNamePattern.hasMatch(entry.key)) {
          throw const FormatException(
            'The package contains an invalid media path.',
          );
        }
        if (entry.value.size > maxMediaBytes) {
          throw const FormatException(
            'A media file in the package is too large.',
          );
        }
        final content = entry.value.readBytes();
        if (content == null) {
          throw FormatException('Could not read media asset ${entry.key}.');
        }
        final digest = sha256.convert(content).toString();
        if (entry.key.split('/').last.split('.').first != digest) {
          throw FormatException('Media checksum mismatch for ${entry.key}.');
        }
        mediaEntries[entry.key] = Uint8List.fromList(content);
      }

      final quizzes = <Quiz>[];
      for (final rawQuiz in rawQuizzes) {
        final quizJson = _asStringMap(rawQuiz, 'quiz');
        final rawTopics = quizJson['topics'];
        if (rawTopics is! List) {
          throw const FormatException('A quiz has an invalid topic list.');
        }
        final topics = <Topic>{};
        for (final rawTopic in rawTopics) {
          final topicJson = _asStringMap(rawTopic, 'topic');
          final easy = await _decodeQuestion(
            topicJson['easyQuestion'],
            mediaEntries,
            referencedAssets,
            temporaryDirectory,
          );
          final hard = await _decodeQuestion(
            topicJson['hardQuestion'],
            mediaEntries,
            referencedAssets,
            temporaryDirectory,
          );
          topics.add(
            Topic(
              title: _requiredString(topicJson, 'title', 'topic'),
              description: _optionalString(topicJson, 'description'),
              easyQuestion: easy,
              hardQuestion: hard,
            ),
          );
        }
        final startSoundtrack = await _decodeSoundtrack(
          quizJson['startSoundtrack'],
          mediaEntries,
          referencedAssets,
          temporaryDirectory,
        );
        final questionSoundtrack = await _decodeSoundtrack(
          quizJson['questionSoundtrack'],
          mediaEntries,
          referencedAssets,
          temporaryDirectory,
        );
        final winnerSoundtrack = await _decodeSoundtrack(
          quizJson['winnerSoundtrack'],
          mediaEntries,
          referencedAssets,
          temporaryDirectory,
        );
        final drawSoundtrack = await _decodeSoundtrack(
          quizJson['drawSoundtrack'],
          mediaEntries,
          referencedAssets,
          temporaryDirectory,
        );
        final backgroundSoundtrack = await _decodeSoundtrack(
          quizJson['backgroundSoundtrack'],
          mediaEntries,
          referencedAssets,
          temporaryDirectory,
        );
        quizzes.add(
          Quiz(
            title: _requiredString(quizJson, 'title', 'quiz'),
            description: _optionalString(quizJson, 'description'),
            topics: topics,
            startSoundtrack: startSoundtrack,
            questionSoundtrack: questionSoundtrack,
            winnerSoundtrack: winnerSoundtrack,
            drawSoundtrack: drawSoundtrack,
            backgroundSoundtrack: backgroundSoundtrack,
            backgroundMusicVolumePercent:
                _optionalInt(
                  quizJson,
                  'backgroundMusicVolumePercent',
                )?.clamp(0, 100) ??
                Quiz.defaultBackgroundMusicVolumePercent,
          ),
        );
      }

      if (referencedAssets.length != mediaEntries.length ||
          !referencedAssets.containsAll(mediaEntries.keys)) {
        throw const FormatException('The package contains unused media files.');
      }
      return DecodedQuizPackage(
        quizzes: List.unmodifiable(quizzes),
        temporaryDirectory: temporaryDirectory,
      );
    } catch (_) {
      if (await temporaryDirectory.exists()) {
        await temporaryDirectory.delete(recursive: true);
      }
      rethrow;
    }
  }

  Future<Map<String, Object?>?> _encodeSoundtrack(
    QuizSoundtrack? soundtrack,
    Map<String, Uint8List> assets,
    Set<String> omittedMediaReferences,
  ) async {
    if (soundtrack == null) return null;
    final pattern = soundtrack.pattern;
    if (pattern != null) {
      pattern.validatedPattern;
      if (pattern.samples.values.any((sample) {
        final reference = sample.sourcePath ?? sample.fileId ?? '';
        return omittedMediaReferences.contains(reference);
      })) {
        return null;
      }
      final samples = <String, Object?>{};
      for (final entry in pattern.samples.entries) {
        final sample = entry.value;
        final path =
            sample.sourcePath ??
            await _videoStorage.resolveAudio(sample.fileId!);
        samples[entry.key] = {
          'fileName': sample.fileName,
          ...await _encodeAudioAsset(
            fileName: sample.fileName,
            path: path,
            assets: assets,
          ),
        };
      }
      return {
        'kind': 'pattern',
        'fileName': soundtrack.fileName,
        'source': pattern.source,
        'samples': samples,
      };
    }

    final reference = soundtrack.sourcePath ?? soundtrack.fileId ?? '';
    if (omittedMediaReferences.contains(reference)) return null;
    final path =
        soundtrack.sourcePath ??
        await _videoStorage.resolveAudio(soundtrack.fileId!);
    return {
      'fileName': soundtrack.fileName,
      ...await _encodeAudioAsset(
        fileName: soundtrack.fileName,
        path: path,
        assets: assets,
      ),
    };
  }

  Future<Map<String, Object?>> _encodeAudioAsset({
    required String fileName,
    required String path,
    required Map<String, Uint8List> assets,
  }) async {
    final content = await File(path).readAsBytes();
    if (content.length > maxMediaBytes) {
      throw FormatException('Media file $fileName is too large.');
    }
    final extension = _safeExtension(fileName);
    if (!_audioExtensions.contains(extension)) {
      throw FormatException('Unsupported audio format: $extension.');
    }
    final checksum = sha256.convert(content).toString();
    final assetPath = 'media/$checksum.$extension';
    assets.putIfAbsent(assetPath, () => Uint8List.fromList(content));
    return {'asset': assetPath, 'sha256': checksum};
  }

  Future<QuizSoundtrack?> _decodeSoundtrack(
    Object? value,
    Map<String, Uint8List> mediaEntries,
    Set<String> referencedAssets,
    Directory temporaryDirectory,
  ) async {
    if (value == null) return null;
    final json = _asStringMap(value, 'quiz soundtrack');
    final fileName = _requiredString(json, 'fileName', 'quiz soundtrack');
    if (json['kind'] == 'pattern') {
      final source = _requiredString(json, 'source', 'quiz pattern');
      final rawSamples = _asStringMap(json['samples'], 'pattern samples');
      final samples = <String, MusicPatternSample>{};
      for (final entry in rawSamples.entries) {
        final sampleJson = _asStringMap(entry.value, 'pattern sample');
        final sampleName = _requiredString(
          sampleJson,
          'fileName',
          'pattern sample',
        );
        final file = await _decodeAudioAsset(
          fileName: sampleName,
          value: sampleJson,
          mediaEntries: mediaEntries,
          referencedAssets: referencedAssets,
          temporaryDirectory: temporaryDirectory,
        );
        samples[entry.key] = MusicPatternSample(
          fileName: sampleName,
          sourcePath: file.path,
        );
      }
      final pattern = MusicPatternSoundtrack(source: source, samples: samples);
      pattern.validatedPattern;
      return QuizSoundtrack(fileName: fileName, pattern: pattern);
    }

    final file = await _decodeAudioAsset(
      fileName: fileName,
      value: json,
      mediaEntries: mediaEntries,
      referencedAssets: referencedAssets,
      temporaryDirectory: temporaryDirectory,
    );
    return QuizSoundtrack(fileName: fileName, sourcePath: file.path);
  }

  Future<File> _decodeAudioAsset({
    required String fileName,
    required Map<String, Object?> value,
    required Map<String, Uint8List> mediaEntries,
    required Set<String> referencedAssets,
    required Directory temporaryDirectory,
  }) async {
    final assetPath = _requiredString(value, 'asset', 'audio asset');
    final checksum = _requiredString(value, 'sha256', 'audio asset');
    if (!_assetNamePattern.hasMatch(assetPath) ||
        !_audioExtensions.contains(_safeExtension(fileName))) {
      throw const FormatException('An audio asset has an invalid media path.');
    }
    final bytes = mediaEntries[assetPath];
    if (bytes == null || sha256.convert(bytes).toString() != checksum) {
      throw FormatException('Missing or invalid media asset: $assetPath.');
    }
    referencedAssets.add(assetPath);
    final file = File(
      '${temporaryDirectory.path}${Platform.pathSeparator}${assetPath.split('/').last}',
    );
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  Future<Map<String, Object?>> _encodeQuestion(
    Question question,
    Map<String, Uint8List> assets,
    Set<String> omittedMediaReferences,
  ) async {
    final media = question.media;
    return {
      'text': question.text,
      'answer': question.answer,
      'media': media == null
          ? null
          : await _encodeMedia(media, assets, omittedMediaReferences),
    };
  }

  Future<Map<String, Object?>?> _encodeMedia(
    QuestionMedia media,
    Map<String, Uint8List> assets,
    Set<String> omittedMediaReferences,
  ) async {
    final reference =
        media.sourcePath ?? media.videoFileId ?? media.audioFileId ?? '';
    if (media.type != QuestionMediaType.image &&
        omittedMediaReferences.contains(reference)) {
      return null;
    }

    Uint8List content;
    if (media.type == QuestionMediaType.image) {
      content = media.imageBytes!;
    } else {
      final sourcePath =
          media.sourcePath ??
          switch (media.type) {
            QuestionMediaType.image => throw StateError(
              'Image attachments are stored as bytes.',
            ),
            QuestionMediaType.video => await _videoStorage.resolveVideo(
              media.videoFileId!,
            ),
            QuestionMediaType.audio => await _videoStorage.resolveAudio(
              media.audioFileId!,
            ),
          };
      content = await File(sourcePath).readAsBytes();
    }
    if (content.length > maxMediaBytes) {
      throw FormatException('Media file ${media.fileName} is too large.');
    }
    final checksum = sha256.convert(content).toString();
    final extension = _safeExtension(media.fileName);
    final supportedExtensions = switch (media.type) {
      QuestionMediaType.image => _imageExtensions,
      QuestionMediaType.video => _videoExtensions,
      QuestionMediaType.audio => _audioExtensions,
    };
    if (!supportedExtensions.contains(extension)) {
      throw FormatException(
        'Unsupported ${media.type.name} format: $extension.',
      );
    }
    final assetPath = 'media/$checksum.$extension';
    assets.putIfAbsent(assetPath, () => Uint8List.fromList(content));
    return {
      'type': media.type.name,
      'fileName': media.fileName,
      'asset': assetPath,
      'sha256': checksum,
    };
  }

  Future<Question> _decodeQuestion(
    Object? value,
    Map<String, Uint8List> mediaEntries,
    Set<String> referencedAssets,
    Directory temporaryDirectory,
  ) async {
    final questionJson = _asStringMap(value, 'question');
    final rawMedia = questionJson['media'];
    QuestionMedia? media;
    if (rawMedia != null) {
      final mediaJson = _asStringMap(rawMedia, 'question media');
      final fileName = _requiredString(mediaJson, 'fileName', 'question media');
      final type = _requiredString(mediaJson, 'type', 'question media');
      final assetPath = _requiredString(mediaJson, 'asset', 'question media');
      final expectedChecksum = _requiredString(
        mediaJson,
        'sha256',
        'question media',
      );
      if (!_assetNamePattern.hasMatch(assetPath)) {
        throw const FormatException('A question has an invalid media path.');
      }
      final bytes = mediaEntries[assetPath];
      if (bytes == null ||
          sha256.convert(bytes).toString() != expectedChecksum) {
        throw FormatException('Missing or invalid media asset: $assetPath.');
      }
      referencedAssets.add(assetPath);
      final extension = _safeExtension(fileName);
      if (type == QuestionMediaType.image.name) {
        if (!_imageExtensions.contains(extension)) {
          throw FormatException('Unsupported image format: $extension.');
        }
        media = QuestionMedia.image(
          fileName: fileName,
          bytes: Uint8List.fromList(bytes),
        );
      } else if (type == QuestionMediaType.video.name) {
        if (!_videoExtensions.contains(extension)) {
          throw FormatException('Unsupported video format: $extension.');
        }
        final file = File(
          '${temporaryDirectory.path}${Platform.pathSeparator}${assetPath.split('/').last}',
        );
        await file.writeAsBytes(bytes, flush: true);
        media = QuestionMedia.videoSource(
          fileName: fileName,
          sourcePath: file.path,
        );
      } else if (type == QuestionMediaType.audio.name) {
        if (!_audioExtensions.contains(extension)) {
          throw FormatException('Unsupported audio format: $extension.');
        }
        final file = File(
          '${temporaryDirectory.path}${Platform.pathSeparator}${assetPath.split('/').last}',
        );
        await file.writeAsBytes(bytes, flush: true);
        media = QuestionMedia.audioSource(
          fileName: fileName,
          sourcePath: file.path,
        );
      } else {
        throw FormatException('Unsupported media type: $type.');
      }
    }
    return Question(
      text: _requiredString(questionJson, 'text', 'question'),
      answer: _requiredString(questionJson, 'answer', 'question'),
      media: media,
    );
  }

  Map<String, dynamic> _readJsonEntry(
    Map<String, ArchiveFile> entries,
    String name,
  ) {
    final entry = entries[name];
    if (entry == null || entry.size > 16 * 1024 * 1024) {
      throw FormatException('Missing or invalid $name.');
    }
    final bytes = entry.readBytes();
    if (bytes == null) throw FormatException('Could not read $name.');
    final value = jsonDecode(utf8.decode(bytes));
    return _asStringMap(value, name);
  }

  Map<String, dynamic> _asStringMap(Object? value, String label) {
    if (value is Map<String, dynamic>) return value;
    throw FormatException('Invalid $label data.');
  }

  String _requiredString(Map<String, dynamic> data, String key, String label) {
    final value = data[key];
    if (value is! String || value.trim().isEmpty) {
      throw FormatException('Missing or invalid $key in $label.');
    }
    return value;
  }

  String _optionalString(Map<String, dynamic> data, String key) {
    final value = data[key];
    if (value == null) return '';
    if (value is! String) throw FormatException('Invalid $key value.');
    return value;
  }

  int? _optionalInt(Map<String, dynamic> data, String key) {
    final value = data[key];
    if (value == null) return null;
    if (value is! int) throw FormatException('Invalid $key value.');
    return value;
  }

  String _safeExtension(String fileName) {
    final dot = fileName.lastIndexOf('.');
    final candidate = dot < 0 ? '' : fileName.substring(dot + 1).toLowerCase();
    if (RegExp(r'^[a-z0-9]{1,10}$').hasMatch(candidate)) return candidate;
    return '';
  }

  bool _isAllowedEntryName(String name) {
    if (name == 'manifest.json' || name == 'quizzes.json') return true;
    return _assetNamePattern.hasMatch(name);
  }
}
