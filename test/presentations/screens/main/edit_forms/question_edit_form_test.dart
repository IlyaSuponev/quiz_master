import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/domain/respositories/model_repository.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';
import 'package:quiz_master/presentations/screens/main/edit_forms/question_edit_form.dart';
import 'package:result_dart/result_dart.dart';

void main() {
  testWidgets('an existing attachment disables all add buttons until removed', (
    tester,
  ) async {
    final attachments = <QuestionMedia>[
      QuestionMedia.image(
        fileName: 'pixel.png',
        bytes: base64Decode(
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADUlEQVR4nGP4z8AAAAMBAQDJ/pLvAAAAAElFTkSuQmCC',
        ),
      ),
      const QuestionMedia.video(fileName: 'clip.mp4', videoFileId: 'clip-id'),
      const QuestionMedia.audio(
        fileName: 'clip.mp3',
        audioFileId: 'managed-id.mp3',
      ),
    ];

    for (final attachment in attachments) {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: QuestionEditForm.edit(
            key: ValueKey(attachment.type),
            repo: _UnusedQuestionRepository(),
            model: Question(
              text: 'Question',
              answer: 'Answer',
              media: attachment,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final imageButton = tester.widget<OutlinedButton>(
        find.ancestor(
          of: find.text('Add image'),
          matching: find.byType(OutlinedButton),
        ),
      );
      final videoButton = tester.widget<OutlinedButton>(
        find.ancestor(
          of: find.text('Add video'),
          matching: find.byType(OutlinedButton),
        ),
      );
      final audioButton = tester.widget<OutlinedButton>(
        find.ancestor(
          of: find.text('Add audio'),
          matching: find.byType(OutlinedButton),
        ),
      );
      expect(imageButton.onPressed, isNull);
      expect(videoButton.onPressed, isNull);
      expect(audioButton.onPressed, isNull);

      await tester.tap(find.text('Remove attachment'));
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<OutlinedButton>(
              find.ancestor(
                of: find.text('Add image'),
                matching: find.byType(OutlinedButton),
              ),
            )
            .onPressed,
        isNotNull,
      );
      expect(
        tester
            .widget<OutlinedButton>(
              find.ancestor(
                of: find.text('Add video'),
                matching: find.byType(OutlinedButton),
              ),
            )
            .onPressed,
        isNotNull,
      );
      expect(
        tester
            .widget<OutlinedButton>(
              find.ancestor(
                of: find.text('Add audio'),
                matching: find.byType(OutlinedButton),
              ),
            )
            .onPressed,
        isNotNull,
      );
    }
  });
}

class _UnusedQuestionRepository extends ModelRepository<Question> {
  @override
  Future<Result<Question>> create(Question model) async =>
      throw UnimplementedError();

  @override
  Future<Result<bool>> delete(Question model) async =>
      throw UnimplementedError();

  @override
  Future<Result<bool>> deleteById(int id) async => throw UnimplementedError();

  @override
  Future<Result<Unit>> clear() async => throw UnimplementedError();

  @override
  Future<Result<Question>> read(int id) async => throw UnimplementedError();

  @override
  Future<Result<List<Question>>> readAll() async => throw UnimplementedError();

  @override
  Future<Result<Question>> update(Question model) async =>
      throw UnimplementedError();

  @override
  Stream<Result<List<Question>>> watch() => throw UnimplementedError();
}
