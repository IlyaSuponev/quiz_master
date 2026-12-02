import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/domain/respositories/model_repository.dart';
import 'package:quiz_master/presentations/apps/app_localization_config.dart';
import 'package:quiz_master/presentations/components/delete_dialog.dart';
import 'package:result_dart/result_dart.dart';

void main() {
  testWidgets('keeps regular deletion as a separate action', (tester) async {
    final repository = _QuestionRepository();
    var cascadeDeletes = 0;

    await tester.pumpWidget(
      _DeleteDialogTestApp(
        repository: repository,
        cascadeDelete: (_) async {
          cascadeDeletes++;
          return const Success(true);
        },
      ),
    );

    await tester.tap(find.text('Open delete dialog'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(repository.deleteCalls, 1);
    expect(cascadeDeletes, 0);
  });

  testWidgets('cascade deletion requires explicit irreversible confirmation', (
    tester,
  ) async {
    final repository = _QuestionRepository();
    var cascadeDeletes = 0;

    await tester.pumpWidget(
      _DeleteDialogTestApp(
        repository: repository,
        cascadeDelete: (_) async {
          cascadeDeletes++;
          return const Success(true);
        },
      ),
    );

    await tester.tap(find.text('Open delete dialog'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cascade delete'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('This action cannot be undone.'),
      findsOneWidget,
    );
    expect(repository.deleteCalls, 0);
    expect(cascadeDeletes, 0);

    await tester.tap(find.text('Cascade delete').last);
    await tester.pumpAndSettle();

    expect(repository.deleteCalls, 0);
    expect(cascadeDeletes, 1);
  });

  testWidgets('localizes the cascade warning in Russian', (tester) async {
    final repository = _QuestionRepository();

    await tester.pumpWidget(
      _DeleteDialogTestApp(
        repository: repository,
        locale: const Locale('ru'),
        cascadeDelete: (_) async => const Success(true),
      ),
    );

    await tester.tap(find.text('Open delete dialog'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Удалить каскадно'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Это действие нельзя отменить.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Отмена'));
    await tester.pumpAndSettle();
  });

  testWidgets('cancelling cascade warning does not delete anything', (
    tester,
  ) async {
    final repository = _QuestionRepository();
    var cascadeDeletes = 0;

    await tester.pumpWidget(
      _DeleteDialogTestApp(
        repository: repository,
        cascadeDelete: (_) async {
          cascadeDeletes++;
          return const Success(true);
        },
      ),
    );

    await tester.tap(find.text('Open delete dialog'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cascade delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(repository.deleteCalls, 0);
    expect(cascadeDeletes, 0);
  });
}

class _DeleteDialogTestApp extends StatelessWidget {
  const _DeleteDialogTestApp({
    required this.repository,
    required this.cascadeDelete,
    this.locale = const Locale('en'),
  });

  final _QuestionRepository repository;
  final Future<Result<bool>> Function(Question) cascadeDelete;
  final Locale locale;

  @override
  Widget build(BuildContext context) => MaterialApp(
    locale: locale,
    supportedLocales: appSupportedLocales,
    localizationsDelegates: appLocalizationDelegates,
    home: Builder(
      builder: (context) => Scaffold(
        body: TextButton(
          onPressed: () => showDeleteConfirmationDialog(
            context,
            repository,
            const Question(text: 'Sample question', answer: 'Answer'),
            (question) => question.text,
            cascadeDelete: cascadeDelete,
          ),
          child: const Text('Open delete dialog'),
        ),
      ),
    ),
  );
}

class _QuestionRepository implements ModelRepository<Question> {
  int deleteCalls = 0;

  @override
  Future<Result<Question>> create(Question model) async => Success(model);

  @override
  Future<Result<bool>> delete(Question model) async {
    deleteCalls++;
    return const Success(true);
  }

  @override
  Future<Result<bool>> deleteById(int id) async => const Success(true);

  @override
  Future<Result<Unit>> clear() async => Success(unit);

  @override
  Future<Result<Question>> read(int id) async =>
      const Success(Question(text: 'Sample question', answer: 'Answer'));

  @override
  Future<Result<List<Question>>> readAll() async => const Success(<Question>[]);

  @override
  Future<Result<Question>> update(Question model) async => Success(model);

  @override
  Stream<Result<List<Question>>> watch() =>
      Stream.value(const Success(<Question>[]));
}
