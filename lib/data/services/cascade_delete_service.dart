import 'dart:convert';

import 'package:isar_community/isar.dart';
import 'package:quiz_master/data/database/isar_database.dart';
import 'package:quiz_master/data/dtos/question_dto.dart';
import 'package:quiz_master/data/dtos/quiz_dto.dart';
import 'package:quiz_master/data/dtos/topic_dto.dart';
import 'package:quiz_master/data/storage/managed_media_cleanup_service.dart';
import 'package:quiz_master/data/storage/video_file_storage.dart';
import 'package:quiz_master/domain/models/model.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/domain/models/quiz.dart';
import 'package:quiz_master/domain/models/topic.dart';
import 'package:result_dart/functions.dart';
import 'package:result_dart/result_dart.dart';

class CascadeDeleteService {
  CascadeDeleteService({required this.database, VideoFileStorage? videoStorage})
    : _mediaCleanup = ManagedMediaCleanupService(
        database: database,
        videoStorage: videoStorage ?? VideoFileStorage.instance,
      );

  final IsarDatabase database;
  final ManagedMediaCleanupService _mediaCleanup;

  Future<Result<bool>> cascadeDelete(Model model) => switch (model) {
    Quiz() => _cascadeDeleteQuiz(model.id),
    Topic() => _cascadeDeleteTopic(model.id),
    Question() => _cascadeDeleteQuestion(model.id),
    _ => Future.value(failureOf(Exception('Unsupported cascade delete type.'))),
  };

  Future<Result<bool>> _cascadeDeleteQuestion(int id) async {
    QuestionMedia? deletedMedia;
    final result = await database.execute<bool>((isar) async {
      return isar.writeTxn(() async {
        final question = await isar.questionDtos.get(id);
        if (question == null) return false;

        final usingTopics = await _topicsUsingQuestion(isar, id);
        if (usingTopics.isNotEmpty) {
          final names = usingTopics
              .map((topic) => "'${topic.title}'")
              .join(', ');
          throw Exception('Cannot delete question: used in topics: $names');
        }

        deletedMedia = question.visualAttachment?.domain;
        return isar.questionDtos.delete(id);
      });
    });

    if (result.isSuccess() && result.getOrThrow()) {
      await _cleanupQuestionMedia(
        deletedMedia == null ? const [] : [deletedMedia!],
      );
    }
    return result;
  }

  Future<Result<bool>> _cascadeDeleteTopic(int id) async {
    final deletedQuestionMedia = <QuestionMedia>[];
    final result = await database.execute<bool>((isar) async {
      return isar.writeTxn(() async {
        final topic = await isar.topicDtos.get(id);
        if (topic == null) return false;

        final usingQuizzes = await _quizzesUsingTopic(isar, id);
        if (usingQuizzes.isNotEmpty) {
          final names = usingQuizzes
              .map((quiz) => "'${quiz.title}'")
              .join(', ');
          throw Exception('Cannot delete topic: used in quizzes: $names');
        }

        await topic.easyQuestion.load();
        await topic.hardQuestion.load();
        final questionIds = _questionIds(topic);
        final deleted = await isar.topicDtos.delete(id);
        if (!deleted) return false;

        await _deleteUnreferencedQuestions(
          isar,
          questionIds,
          deletedQuestionMedia,
        );
        return true;
      });
    });

    if (result.isSuccess() && result.getOrThrow()) {
      await _cleanupQuestionMedia(deletedQuestionMedia);
    }
    return result;
  }

  Future<Result<bool>> _cascadeDeleteQuiz(int id) async {
    final deletedQuestionMedia = <QuestionMedia>[];
    final deletedAudioFileIds = <String>{};
    final result = await database.execute<bool>((isar) async {
      return isar.writeTxn(() async {
        final quiz = await isar.quizDtos.get(id);
        if (quiz == null) return false;

        await quiz.topics.load();
        final topicIds = quiz.topics.map((topic) => topic.id).toSet();
        deletedAudioFileIds.addAll(_audioFileIds(quiz));

        final deleted = await isar.quizDtos.delete(id);
        if (!deleted) return false;

        final questionIds = <int>{};
        for (final topicId in topicIds) {
          final topic = await isar.topicDtos.get(topicId);
          if (topic == null) continue;

          final otherQuizzes = await _quizzesUsingTopic(isar, topicId);
          if (otherQuizzes.isNotEmpty) continue;

          await topic.easyQuestion.load();
          await topic.hardQuestion.load();
          questionIds.addAll(_questionIds(topic));
          await isar.topicDtos.delete(topicId);
        }

        await _deleteUnreferencedQuestions(
          isar,
          questionIds,
          deletedQuestionMedia,
        );
        return true;
      });
    });

    if (result.isSuccess() && result.getOrThrow()) {
      await _cleanupQuestionMedia(deletedQuestionMedia);
      for (final fileId in deletedAudioFileIds) {
        await _mediaCleanup.deleteIfUnreferenced(
          type: QuestionMediaType.audio,
          fileId: fileId,
        );
      }
    }
    return result;
  }

  Future<List<TopicDto>> _topicsUsingQuestion(Isar isar, int id) async => isar
      .topicDtos
      .filter()
      .easyQuestion((question) => question.idEqualTo(id))
      .or()
      .hardQuestion((question) => question.idEqualTo(id))
      .findAll();

  Future<List<QuizDto>> _quizzesUsingTopic(Isar isar, int id) async =>
      isar.quizDtos.filter().topics((topic) => topic.idEqualTo(id)).findAll();

  Set<int> _questionIds(TopicDto topic) => {
    if (topic.easyQuestion.value != null) topic.easyQuestion.value!.id,
    if (topic.hardQuestion.value != null) topic.hardQuestion.value!.id,
  };

  Set<String> _audioFileIds(QuizDto quiz) => {
    if (quiz.trackStartSoundtrackFileId != null)
      quiz.trackStartSoundtrackFileId!,
    if (quiz.trackQuestionSoundtrackFileId != null)
      quiz.trackQuestionSoundtrackFileId!,
    if (quiz.zWinnerSoundtrackFileId != null) quiz.zWinnerSoundtrackFileId!,
    if (quiz.zDrawSoundtrackFileId != null) quiz.zDrawSoundtrackFileId!,
    if (quiz.zzzBackgroundSoundtrackFileId != null)
      quiz.zzzBackgroundSoundtrackFileId!,
    if (quiz.zzSoundtrackPatternsJson != null)
      ..._legacyPatternAudioIds(quiz.zzSoundtrackPatternsJson!),
  };

  Set<String> _legacyPatternAudioIds(String json) {
    try {
      final decoded = jsonDecode(json);
      if (decoded is! Map<String, dynamic>) return const {};
      return {
        for (final value in decoded.values)
          if (value is Map<String, dynamic> &&
              value['samples'] is Map<String, dynamic>)
            for (final sample
                in (value['samples'] as Map<String, dynamic>).values)
              if (sample is Map<String, dynamic> && sample['fileId'] is String)
                sample['fileId'] as String,
      };
    } on Object {
      // Conservatively skip cleanup on malformed legacy metadata.
      return const {};
    }
  }

  Future<void> _deleteUnreferencedQuestions(
    Isar isar,
    Set<int> questionIds,
    List<QuestionMedia> deletedMedia,
  ) async {
    for (final questionId in questionIds) {
      if ((await _topicsUsingQuestion(isar, questionId)).isNotEmpty) continue;
      final question = await isar.questionDtos.get(questionId);
      if (question == null) continue;
      final deleted = await isar.questionDtos.delete(questionId);
      if (deleted) {
        final media = question.visualAttachment?.domain;
        if (media != null) deletedMedia.add(media);
      }
    }
  }

  Future<void> _cleanupQuestionMedia(List<QuestionMedia> mediaItems) async {
    for (final media in mediaItems) {
      final fileId = switch (media.type) {
        QuestionMediaType.image => null,
        QuestionMediaType.video => media.videoFileId,
        QuestionMediaType.audio => media.audioFileId,
      };
      await _mediaCleanup.deleteIfUnreferenced(
        type: media.type,
        fileId: fileId,
      );
    }
  }
}
