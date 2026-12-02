import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:isar_community/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:quiz_master/data/dtos/game_session_dto.dart';
import 'package:quiz_master/data/dtos/music_sample_dto.dart';
import 'package:result_dart/functions.dart';
import 'package:result_dart/result_dart.dart';
import 'package:quiz_master/data/dtos/question_dto.dart';
import 'package:quiz_master/data/dtos/settings_dto.dart';
import 'package:quiz_master/data/dtos/quiz_dto.dart';
import 'package:quiz_master/data/dtos/topic_dto.dart';

class IsarDatabase {
  static final IsarDatabase instance = IsarDatabase._internal();

  IsarDatabase._internal();

  Isar? _db;

  Future<Result<T>> execute<T extends Object>(
    Future<T> Function(Isar isar) action,
  ) async {
    final currentDb = _db;
    if (currentDb == null) {
      return failureOf(
        Exception("Try execute operation on not uninitialized db"),
      );
    }

    try {
      final T data = await action(currentDb);
      return successOf(data);
    } on Exception catch (e) {
      return failureOf(e);
    }
  }

  Stream<Result<T>> executeStream<T extends Object>(
    Stream<T> Function(Isar isar) streamBuilder,
  ) {
    final currentDb = _db;
    if (currentDb == null) {
      return Stream.value(
        failureOf(Exception("Try listen stream on not uninitialized db")),
      );
    }

    try {
      final Stream<T> rawStream = streamBuilder(currentDb);
      return rawStream
          .map<Result<T>>((data) => successOf(data))
          .handleError(
            (error) => failureOf(
              error is Exception ? error : Exception(error.toString()),
            ),
          );
    } on Exception catch (e) {
      return Stream.value(failureOf(e));
    } catch (e) {
      return Stream.value(
        failureOf(Exception('Critical stream building error: $e')),
      );
    }
  }

  bool get isInitialized => _db != null;

  Future<Result<Unit>> init({
    Future<Directory> Function()? documentsDirectoryProvider,
  }) async {
    if (_db != null) return successOf(unit);

    try {
      final documentsDirectory =
          await (documentsDirectoryProvider ??
              getApplicationDocumentsDirectory)();
      final dir = Directory("${documentsDirectory.absolute.path}/quiz_master");
      if (!(await dir.exists())) await dir.create();
      _db = await Isar.open(
        [
          QuestionDtoSchema,
          TopicDtoSchema,
          QuizDtoSchema,
          GameSessionDtoSchema,
          SettingsDtoSchema,
          MusicSampleDtoSchema,
        ],
        directory: dir.path,
        name: 'app.${kReleaseMode ? "" : "dev"}.db',
      );

      return successOf(unit);
    } on Exception catch (e) {
      return failureOf(e);
    } catch (e) {
      return failureOf(Exception('Critical error on initialize DB: $e'));
    }
  }

  Future<Result<Unit>> close() async {
    if (_db == null) return successOf(unit);

    try {
      await _db!.close();
      _db = null;
      return successOf(unit);
    } on Exception catch (e) {
      return failureOf(e);
    }
  }
}
