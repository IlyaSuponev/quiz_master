import 'dart:convert';

import 'package:isar_community/isar.dart';
import 'package:quiz_master/data/database/isar_database.dart';
import 'package:quiz_master/data/dtos/music_sample_dto.dart';
import 'package:quiz_master/data/dtos/quiz_dto.dart';
import 'package:quiz_master/data/storage/managed_media_cleanup_service.dart';
import 'package:quiz_master/data/storage/video_file_storage.dart';
import 'package:quiz_master/domain/models/music_sample.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:result_dart/result_dart.dart';

abstract interface class MusicSampleCatalog {
  Future<List<MusicSample>> readAll();
}

class MusicSampleInUseException implements Exception {
  const MusicSampleInUseException(this.quizTitles);

  final List<String> quizTitles;
}

class IsarMusicSampleRepository implements MusicSampleCatalog {
  IsarMusicSampleRepository({required this.db, VideoFileStorage? videoStorage})
    : videoStorage = videoStorage ?? VideoFileStorage.instance,
      _mediaCleanup = ManagedMediaCleanupService(
        database: db,
        videoStorage: videoStorage ?? VideoFileStorage.instance,
      );

  final IsarDatabase db;
  final VideoFileStorage videoStorage;
  final ManagedMediaCleanupService _mediaCleanup;

  @override
  Future<List<MusicSample>> readAll() async => db
      .execute<List<MusicSample>>((isar) async {
        final samples = await isar.musicSampleDtos.where().findAll();
        return samples
            .where(
              (sample) => sample.fileId != null && sample.zzPatternJson == null,
            )
            .map((sample) => sample.domain)
            .toList()
          ..sort(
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
              (samples) =>
                  samples
                      .where(
                        (sample) =>
                            sample.fileId != null &&
                            sample.zzPatternJson == null,
                      )
                      .map((sample) => sample.domain)
                      .toList()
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

  Future<void> deleteSample(MusicSample sample) async {
    if (sample.id == 0) {
      throw StateError('Only saved audio samples can be removed.');
    }
    final result = await db.execute<bool>((isar) async {
      return isar.writeTxn(() async {
        final current = await isar.musicSampleDtos.get(sample.id);
        if (current == null) return false;
        final fileId = current.fileId;
        if (fileId != null) {
          final quizzes = await isar.quizDtos.where().findAll();
          final usingQuizTitles =
              quizzes
                  .where((quiz) => _quizUsesAudio(quiz, fileId))
                  .map((quiz) => quiz.title)
                  .toList()
                ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
          if (usingQuizTitles.isNotEmpty) {
            throw MusicSampleInUseException(List.unmodifiable(usingQuizTitles));
          }
        }
        return isar.musicSampleDtos.delete(sample.id);
      });
    });
    final deleted = result.fold((value) => value, (error) => throw error);
    if (deleted) {
      final fileIds = <String>{if (sample.fileId != null) sample.fileId!};
      for (final fileId in fileIds) {
        await _mediaCleanup.deleteIfUnreferenced(
          type: QuestionMediaType.audio,
          fileId: fileId,
        );
      }
    }
  }

  bool _quizUsesAudio(QuizDto quiz, String fileId) {
    if (quiz.trackQuestionSoundtrackFileId == fileId ||
        quiz.trackStartSoundtrackFileId == fileId ||
        quiz.zWinnerSoundtrackFileId == fileId ||
        quiz.zDrawSoundtrackFileId == fileId ||
        quiz.zzzBackgroundSoundtrackFileId == fileId) {
      return true;
    }
    return _legacyPatternUsesAudio(quiz.zzSoundtrackPatternsJson, fileId);
  }

  bool _legacyPatternUsesAudio(String? json, String fileId) {
    if (json == null) return false;
    try {
      final decoded = jsonDecode(json);
      if (decoded is! Map<String, dynamic>) return false;
      return decoded.values.any((value) {
        if (value is! Map<String, dynamic>) return false;
        final samples = value['samples'];
        if (samples is! Map<String, dynamic>) return false;
        return samples.values.any(
          (sample) =>
              sample is Map<String, dynamic> && sample['fileId'] == fileId,
        );
      });
    } on Object {
      // Treat malformed legacy metadata as a reference to avoid deleting media.
      return true;
    }
  }

  static String _nameFromFile(String fileName) {
    final dot = fileName.lastIndexOf('.');
    return dot <= 0 ? fileName : fileName.substring(0, dot);
  }
}
