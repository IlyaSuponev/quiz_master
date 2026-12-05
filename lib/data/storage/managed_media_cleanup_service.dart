import 'dart:convert';

import 'package:isar_community/isar.dart';
import 'package:quiz_master/data/database/isar_database.dart';
import 'package:quiz_master/data/dtos/question_dto.dart';
import 'package:quiz_master/data/dtos/quiz_dto.dart';
import 'package:quiz_master/data/dtos/music_sample_dto.dart';
import 'package:quiz_master/data/storage/video_file_storage.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/domain/music/music_pattern_soundtrack.dart';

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
              _savedPatternUsesAudio(sample.zzPatternJson, fileId),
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
          return _patternUsesAudio(quiz.zzSoundtrackPatternsJson, fileId);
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

  bool _savedPatternUsesAudio(String? json, String fileId) {
    if (json == null) return false;
    try {
      return MusicPatternSoundtrack.fromJson(jsonDecode(json)).samples.values
          .any((sample) => sample.fileId == fileId);
    } on Object {
      return true;
    }
  }

  bool _patternUsesAudio(String? json, String fileId) {
    if (json == null) return false;
    try {
      final decoded = jsonDecode(json);
      if (decoded is! Map<String, dynamic>) return true;
      return decoded.values.any(
        (value) =>
            MusicPatternSoundtrack.fromJson(value).samples.values
                .any((sample) => sample.fileId == fileId),
      );
    } on Object {
      // Invalid metadata must not make a potentially referenced asset deletable.
      return true;
    }
  }
}
