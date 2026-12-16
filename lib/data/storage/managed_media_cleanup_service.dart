import 'dart:convert';

import 'package:isar_community/isar.dart';
import 'package:quiz_master/data/database/isar_database.dart';
import 'package:quiz_master/data/dtos/question_dto.dart';
import 'package:quiz_master/data/dtos/quiz_dto.dart';
import 'package:quiz_master/data/dtos/music_sample_dto.dart';
import 'package:quiz_master/data/storage/video_file_storage.dart';
import 'package:quiz_master/domain/models/question.dart';

class ManagedMediaCleanupService {
  const ManagedMediaCleanupService({
    required this.database,
    required this.videoStorage,
  });

  final IsarDatabase database;
  final VideoFileStorage videoStorage;

  Future<void> deleteIfUnreferenced({
    required QuestionMediaType type,
    required String? fileId,
  }) async {
    if (fileId == null || type == QuestionMediaType.image) return;

    final unusedResult = await database.execute<bool>((isar) async {
      final questions = await isar.questionDtos.where().findAll();
      final questionStillUsesFile = questions.any((question) {
        final attachment = question.visualAttachment;
        return switch (type) {
          QuestionMediaType.video => attachment?.videoFileId == fileId,
          QuestionMediaType.audio => attachment?.audioFileId == fileId,
          QuestionMediaType.image => false,
        };
      });
      if (questionStillUsesFile) return false;

      if (type == QuestionMediaType.audio) {
        final librarySamples = await isar.musicSampleDtos.where().findAll();
        if (librarySamples.any(
          (sample) =>
              sample.fileId == fileId ||
              _legacyPatternUsesAudio(sample.zzPatternJson, fileId),
        )) {
          return false;
        }
        final quizzes = await isar.quizDtos.where().findAll();
        return !quizzes.any((quiz) {
          if (quiz.trackQuestionSoundtrackFileId == fileId ||
              quiz.trackStartSoundtrackFileId == fileId ||
              quiz.zWinnerSoundtrackFileId == fileId ||
              quiz.zDrawSoundtrackFileId == fileId ||
              quiz.zzzBackgroundSoundtrackFileId == fileId) {
            return true;
          }
          return _legacyQuizPatternUsesAudio(
            quiz.zzSoundtrackPatternsJson,
            fileId,
          );
        });
      }
      return true;
    });

    final isUnused = unusedResult.fold((unused) => unused, (_) => false);
    if (!isUnused) return;

    try {
      switch (type) {
        case QuestionMediaType.image:
          return;
        case QuestionMediaType.video:
          await videoStorage.deleteVideo(fileId);
        case QuestionMediaType.audio:
          await videoStorage.deleteAudio(fileId);
      }
    } catch (_) {
      // Keeping an orphaned managed file is safer than reporting a failed record deletion.
    }
  }

  bool _legacyPatternUsesAudio(String? json, String fileId) {
    if (json == null) return false;
    try {
      final decoded = jsonDecode(json);
      return _sampleIds(decoded).contains(fileId);
    } on Object {
      return true;
    }
  }

  bool _legacyQuizPatternUsesAudio(String? json, String fileId) {
    if (json == null) return false;
    try {
      final decoded = jsonDecode(json);
      if (decoded is! Map<String, dynamic>) return true;
      return decoded.values.any((value) => _sampleIds(value).contains(fileId));
    } on Object {
      return true;
    }
  }

  Set<String> _sampleIds(Object? value) {
    if (value is! Map<String, dynamic>) return const {};
    final samples = value['samples'];
    if (samples is! Map<String, dynamic>) return const {};
    return {
      for (final sample in samples.values)
        if (sample is Map<String, dynamic> && sample['fileId'] is String)
          sample['fileId'] as String,
    };
  }
}
