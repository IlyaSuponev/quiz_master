import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

class VideoFileStorage {
  VideoFileStorage({
    Uuid? uuid,
    Future<Directory> Function()? supportDirectoryProvider,
    Future<String?> Function()? legacyMediaDirectoryProvider,
  }) : _uuid = uuid ?? const Uuid(),
       _supportDirectoryProvider =
           supportDirectoryProvider ?? getApplicationSupportDirectory,
       _legacyMediaDirectoryProvider =
           legacyMediaDirectoryProvider ??
           VideoFileStorage._defaultLegacyMediaDirectory;

  static final VideoFileStorage instance = VideoFileStorage();

  static const _supportedVideoExtensions = {
    'avi',
    'm4v',
    'mkv',
    'mov',
    'mp4',
    'webm',
  };
  static const _supportedAudioExtensions = {
    'aac',
    'flac',
    'm4a',
    'mp3',
    'oga',
    'ogg',
    'opus',
    'wav',
  };

  final Uuid _uuid;
  final Future<Directory> Function() _supportDirectoryProvider;
  final Future<String?> Function() _legacyMediaDirectoryProvider;

  Future<String> importVideo({
    required String sourcePath,
    required String fileName,
  }) => _importManagedFile(
    sourcePath: sourcePath,
    fileName: fileName,
    supportedExtensions: _supportedVideoExtensions,
    mediaKind: 'video',
  );

  Future<String> importAudio({
    required String sourcePath,
    required String fileName,
  }) => _importManagedFile(
    sourcePath: sourcePath,
    fileName: fileName,
    supportedExtensions: _supportedAudioExtensions,
    mediaKind: 'audio',
  );

  Future<String> importAudioBytes({
    required Uint8List bytes,
    required String fileName,
  }) async {
    final extension = _extension(fileName);
    if (!_supportedAudioExtensions.contains(extension)) {
      throw FormatException('Unsupported audio extension: $extension');
    }
    final directory = await _mediaDirectory();
    final fileId = '${_uuid.v4()}.$extension';
    final destination = File(_join(directory.path, fileId));
    final temporary = File(_join(directory.path, '.$fileId.importing'));
    try {
      await temporary.writeAsBytes(bytes, flush: true);
      await temporary.rename(destination.path);
      return fileId;
    } catch (_) {
      if (await temporary.exists()) await temporary.delete();
      rethrow;
    }
  }

  Future<String> _importManagedFile({
    required String sourcePath,
    required String fileName,
    required Set<String> supportedExtensions,
    required String mediaKind,
  }) async {
    final extension = _extension(fileName);
    if (!supportedExtensions.contains(extension)) {
      throw FormatException('Unsupported $mediaKind extension: $extension');
    }

    final directory = await _mediaDirectory();
    final fileId = '${_uuid.v4()}.$extension';
    final destination = File(_join(directory.path, fileId));
    final temporary = File(_join(directory.path, '.$fileId.importing'));

    try {
      await File(sourcePath).copy(temporary.path);
      await temporary.rename(destination.path);
      return fileId;
    } catch (_) {
      if (await temporary.exists()) await temporary.delete();
      rethrow;
    }
  }

  Future<String> resolveVideo(String fileId) async {
    if (!_isValidVideoFileId(fileId)) {
      throw const FormatException('Invalid video asset ID');
    }
    final file = File(_join((await _mediaDirectory()).path, fileId));
    final legacyDirectory = await _legacyMediaDirectoryProvider();
    final legacyFile = legacyDirectory == null
        ? null
        : File(_join(legacyDirectory, fileId));

    if (await file.exists()) {
      if (legacyFile != null) await _tryDeleteLegacyFile(legacyFile);
      return file.path;
    }

    if (legacyFile != null && await legacyFile.exists()) {
      try {
        await legacyFile.copy(file.path);
        if (await file.exists() &&
            await file.length() == await legacyFile.length()) {
          await _tryDeleteLegacyFile(legacyFile);
          return file.path;
        }
      } on FileSystemException {
        // If copying is not possible, allow read-only use from the old location.
      }
      if (await file.exists()) await file.delete();
      return legacyFile.path;
    }

    throw FileSystemException('Video file is missing', file.path);
  }

  Future<String> resolveAudio(String fileId) async {
    if (!_isValidAudioFileId(fileId)) {
      throw const FormatException('Invalid audio asset ID');
    }
    final file = File(_join((await _mediaDirectory()).path, fileId));
    if (!await file.exists()) {
      throw FileSystemException('Audio file is missing', file.path);
    }
    return file.path;
  }

  Future<void> deleteVideo(String fileId) async {
    if (!_isValidVideoFileId(fileId)) return;
    final file = File(_join((await _mediaDirectory()).path, fileId));
    if (await file.exists()) await file.delete();

    final legacyDirectory = await _legacyMediaDirectoryProvider();
    if (legacyDirectory != null) {
      final legacyFile = File(_join(legacyDirectory, fileId));
      if (await legacyFile.exists()) await legacyFile.delete();
    }
  }

  Future<void> deleteAudio(String fileId) async {
    if (!_isValidAudioFileId(fileId)) return;
    final file = File(_join((await _mediaDirectory()).path, fileId));
    if (await file.exists()) await file.delete();
  }

  Future<Directory> _mediaDirectory() async {
    final supportDirectory = await _supportDirectoryProvider();
    final directory = Directory(
      _join(_join(supportDirectory.path, 'quiz_master'), 'media'),
    );
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    return directory;
  }

  String _extension(String fileName) =>
      fileName.contains('.') ? fileName.split('.').last.toLowerCase() : '';

  bool _isValidVideoFileId(String fileId) =>
      RegExp(r'^[0-9a-fA-F-]{36}\.(avi|m4v|mkv|mov|mp4|webm)$')
          .hasMatch(fileId);

  bool _isValidAudioFileId(String fileId) =>
      RegExp(r'^[0-9a-fA-F-]{36}\.(aac|flac|m4a|mp3|oga|ogg|opus|wav)$')
          .hasMatch(fileId);

  static String _join(String parent, String child) =>
      '$parent${Platform.pathSeparator}$child';

  Future<void> _tryDeleteLegacyFile(File legacyFile) async {
    try {
      if (await legacyFile.exists()) await legacyFile.delete();
    } on FileSystemException {
      // The current copy remains usable; a later resolve retries cleanup.
    }
  }

  static Future<String?> _defaultLegacyMediaDirectory() async {
    if (!Platform.isLinux) return null;

    final configuredDataHome = Platform.environment['XDG_DATA_HOME'];
    final home = Platform.environment['HOME'];
    final dataHome = configuredDataHome != null && configuredDataHome.isNotEmpty
        ? configuredDataHome
        : home == null || home.isEmpty
        ? null
        : _join(home, '.local${Platform.pathSeparator}share');
    if (dataHome == null) return null;

    // Video support was first released while the Linux application ID was
    // com.example.quiz_master. Preserve those managed files after the ID change.
    return _join(
      _join(_join(dataHome, 'com.example.quiz_master'), 'quiz_master'),
      'media',
    );
  }
}
