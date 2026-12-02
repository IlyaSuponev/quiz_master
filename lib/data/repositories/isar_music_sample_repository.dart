import 'package:collection/collection.dart';
import 'package:flutter/services.dart';
import 'package:isar_community/isar.dart';
import 'package:quiz_master/data/database/isar_database.dart';
import 'package:quiz_master/data/dtos/music_sample_dto.dart';
import 'package:quiz_master/data/storage/managed_media_cleanup_service.dart';
import 'package:quiz_master/data/storage/video_file_storage.dart';
import 'package:quiz_master/domain/models/music_sample.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/domain/music/music_pattern_soundtrack.dart';
import 'package:result_dart/result_dart.dart';

abstract interface class MusicSampleCatalog {
  Future<List<MusicSample>> readAll();

  Future<MusicSample> savePattern({
    required String name,
    required MusicPatternSoundtrack pattern,
  });
}

class BuiltInMusicSample {
  const BuiltInMusicSample({
    required this.key,
    required this.name,
    required this.fileName,
    required this.assetPath,
  });

  final String key;
  final String name;
  final String fileName;
  final String assetPath;
}

class IsarMusicSampleRepository implements MusicSampleCatalog {
  IsarMusicSampleRepository({required this.db, VideoFileStorage? videoStorage})
    : videoStorage = videoStorage ?? VideoFileStorage.instance,
      _mediaCleanup = ManagedMediaCleanupService(
        database: db,
        videoStorage: videoStorage ?? VideoFileStorage.instance,
      );

  static const builtInSamples = [
    BuiltInMusicSample(
      key: 'kick',
      name: 'Kick',
      fileName: 'kick.wav',
      assetPath: 'assets/music_samples/kick.wav',
    ),
    BuiltInMusicSample(
      key: 'snare',
      name: 'Snare',
      fileName: 'snare.wav',
      assetPath: 'assets/music_samples/snare.wav',
    ),
    BuiltInMusicSample(
      key: 'closed_hat',
      name: 'Closed hi-hat',
      fileName: 'closed_hat.wav',
      assetPath: 'assets/music_samples/closed_hat.wav',
    ),
    BuiltInMusicSample(
      key: 'low_kick',
      name: 'Low kick',
      fileName: 'low_kick.wav',
      assetPath: 'assets/music_samples/low_kick.wav',
    ),
    BuiltInMusicSample(
      key: 'open_hat',
      name: 'Open hi-hat',
      fileName: 'open_hat.wav',
      assetPath: 'assets/music_samples/open_hat.wav',
    ),
    BuiltInMusicSample(
      key: 'clap',
      name: 'Clap',
      fileName: 'clap.wav',
      assetPath: 'assets/music_samples/clap.wav',
    ),
    BuiltInMusicSample(
      key: 'low_tom',
      name: 'Low tom',
      fileName: 'low_tom.wav',
      assetPath: 'assets/music_samples/low_tom.wav',
    ),
    BuiltInMusicSample(
      key: 'piano_c4',
      name: 'Piano C4',
      fileName: 'piano_c4.wav',
      assetPath: 'assets/music_samples/piano_c4.wav',
    ),
    BuiltInMusicSample(
      key: 'trumpet_c4',
      name: 'Trumpet C4',
      fileName: 'trumpet_c4.wav',
      assetPath: 'assets/music_samples/trumpet_c4.wav',
    ),
    BuiltInMusicSample(
      key: 'trombone_g3',
      name: 'Trombone G3',
      fileName: 'trombone_g3.wav',
      assetPath: 'assets/music_samples/trombone_g3.wav',
    ),
    BuiltInMusicSample(
      key: 'flute_c5',
      name: 'Flute C5',
      fileName: 'flute_c5.wav',
      assetPath: 'assets/music_samples/flute_c5.wav',
    ),
    BuiltInMusicSample(
      key: 'marimba_c5',
      name: 'Marimba C5',
      fileName: 'marimba_c5.wav',
      assetPath: 'assets/music_samples/marimba_c5.wav',
    ),
    BuiltInMusicSample(
      key: 'strings_c4',
      name: 'Strings C4',
      fileName: 'strings_c4.wav',
      assetPath: 'assets/music_samples/strings_c4.wav',
    ),
    BuiltInMusicSample(
      key: 'synth_bass_c2',
      name: 'Synth bass C2',
      fileName: 'synth_bass_c2.wav',
      assetPath: 'assets/music_samples/synth_bass_c2.wav',
    ),
  ];

  final IsarDatabase db;
  final VideoFileStorage videoStorage;
  final ManagedMediaCleanupService _mediaCleanup;

  @override
  Future<List<MusicSample>> readAll() async => db
      .execute<List<MusicSample>>((isar) async {
        final samples = await isar.musicSampleDtos.where().findAll();
        return samples.map((sample) => sample.domain).toList()..sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
      })
      .fold((samples) => samples, (error) => throw error);

  Stream<List<MusicSample>> watch() => db
      .executeStream<List<MusicSample>>((isar) {
        return isar.musicSampleDtos
            .where()
            .watch(fireImmediately: true)
            .map(
              (samples) => samples.map((sample) => sample.domain).toList()
                ..sort(
                  (a, b) =>
                      a.name.toLowerCase().compareTo(b.name.toLowerCase()),
                ),
            );
      })
      .map(
        (result) => result.fold((samples) => samples, (error) => throw error),
      );

  Future<MusicSample> importSample({
    required String sourcePath,
    required String fileName,
    String? name,
  }) async {
    final fileId = await videoStorage.importAudio(
      sourcePath: sourcePath,
      fileName: fileName,
    );
    try {
      final sample = MusicSample(
        id: 0,
        name: name?.trim().isNotEmpty == true
            ? name!.trim()
            : _nameFromFile(fileName),
        fileName: fileName,
        fileId: fileId,
      );
      final result = await db.execute<MusicSample>((isar) async {
        final dto = MusicSampleDto.fromDomain(sample);
        await isar.writeTxn(() => isar.musicSampleDtos.put(dto));
        return dto.domain;
      });
      final saved = result.fold((value) => value, (error) => throw error);
      return saved;
    } catch (_) {
      await videoStorage.deleteAudio(fileId);
      rethrow;
    }
  }

  @override
  Future<MusicSample> savePattern({
    required String name,
    required MusicPatternSoundtrack pattern,
  }) async {
    pattern.validatedPattern;
    final title = name.trim();
    if (title.isEmpty) throw const FormatException('Pattern name is required.');
    final item = MusicSample(
      id: 0,
      name: title,
      fileName: 'pattern',
      fileId: null,
      pattern: pattern,
    );
    final oldPattern = (await readAll())
        .where(
          (sample) =>
              sample.isPattern &&
              sample.name.toLowerCase() == title.toLowerCase(),
        )
        .firstOrNull;
    final result = await db.execute<MusicSample>((isar) async {
      final dto = MusicSampleDto.fromDomain(item);
      if (oldPattern != null) dto.id = oldPattern.id;
      await isar.writeTxn(() => isar.musicSampleDtos.put(dto));
      return dto.domain;
    });
    final saved = result.fold((value) => value, (error) => throw error);
    if (oldPattern?.pattern != null) {
      final retainedIds = {
        for (final sample in pattern.samples.values)
          if (sample.fileId != null) sample.fileId!,
      };
      final oldIds = {
        for (final sample in oldPattern!.pattern!.samples.values)
          if (sample.fileId != null) sample.fileId!,
      };
      for (final fileId in oldIds.difference(retainedIds)) {
        await _mediaCleanup.deleteIfUnreferenced(
          type: QuestionMediaType.audio,
          fileId: fileId,
        );
      }
    }
    return saved;
  }

  Future<void> deleteSample(MusicSample sample) async {
    if (sample.isBuiltIn) {
      throw StateError('Built-in samples cannot be removed.');
    }
    final result = await db.execute<bool>((isar) async {
      final current = await isar.musicSampleDtos.get(sample.id);
      if (current == null) return false;
      return isar.writeTxn(() => isar.musicSampleDtos.delete(sample.id));
    });
    final deleted = result.fold((value) => value, (error) => throw error);
    if (deleted) {
      final fileIds = <String>{
        if (sample.fileId != null) sample.fileId!,
        if (sample.pattern != null)
          for (final patternSample in sample.pattern!.samples.values)
            if (patternSample.fileId != null) patternSample.fileId!,
      };
      for (final fileId in fileIds) {
        await _mediaCleanup.deleteIfUnreferenced(
          type: QuestionMediaType.audio,
          fileId: fileId,
        );
      }
    }
  }

  Future<void> ensureBuiltIns() async {
    final existing = await readAll();
    final existingKeys = existing.map((sample) => sample.builtInKey).toSet();
    for (final builtIn in builtInSamples) {
      if (existingKeys.contains(builtIn.key)) continue;
      final data = await rootBundle.load(builtIn.assetPath);
      final bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );
      final fileId = await videoStorage.importAudioBytes(
        bytes: bytes,
        fileName: builtIn.fileName,
      );
      try {
        final sample = MusicSample(
          id: 0,
          name: builtIn.name,
          fileName: builtIn.fileName,
          fileId: fileId,
          builtInKey: builtIn.key,
        );
        final result = await db.execute<bool>((isar) async {
          await isar.writeTxn(() async {
            await isar.musicSampleDtos.put(MusicSampleDto.fromDomain(sample));
          });
          return true;
        });
        result.fold((_) {}, (error) => throw error);
      } catch (_) {
        await videoStorage.deleteAudio(fileId);
        rethrow;
      }
    }
  }

  static String _nameFromFile(String fileName) {
    final dot = fileName.lastIndexOf('.');
    return dot <= 0 ? fileName : fileName.substring(0, dot);
  }
}
