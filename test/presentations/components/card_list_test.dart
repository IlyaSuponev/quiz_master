import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/domain/models/quiz.dart';
import 'package:quiz_master/domain/models/topic.dart';
import 'package:quiz_master/domain/respositories/model_repository.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';
import 'package:quiz_master/presentations/components/card_list.dart';
import 'package:quiz_master/presentations/components/cards/model_card.dart';
import 'package:result_dart/result_dart.dart';

void main() {
  testWidgets('searches items and applies the selected filter', (tester) async {
    final repository = _QuizRepository([
      Quiz(
        id: 1,
        title: 'Alpha',
        topics: {
          Topic(
            title: 'Q2',
            easyQuestion: Question(text: 'Nested Q2', answer: 'A'),
            hardQuestion: Question(text: 'Hard nested Q2', answer: 'B'),
          ),
        },
      ),
      Quiz.empty(id: 2, title: 'Beta'),
    ]);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ModelCardList<Quiz>(
            repo: repository,
            searchText: (quiz) => '${quiz.title} ${quiz.description}',
            filters: [
              ModelCardListFilter(
                label: 'All quizzes',
                matches: (_, _) => true,
              ),
              ModelCardListFilter(
                label: 'Alpha only',
                matches: (quiz, _) => quiz.title == 'Alpha',
              ),
            ],
            cardFabric: (quiz) => _TestQuizCard(quiz),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'beta');
    await tester.pumpAndSettle();
    expect(find.text('Beta'), findsOneWidget);
    expect(find.text('Alpha'), findsNothing);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Q2');
    await tester.pumpAndSettle();
    expect(find.text('Alpha'), findsNothing);
    expect(find.text('Beta'), findsNothing);
    expect(find.text('No items match your search or filter.'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alpha only').last);
    await tester.pumpAndSettle();

    expect(find.text('Alpha'), findsOneWidget);
    expect(find.text('Beta'), findsNothing);
  });
}

class _TestQuizCard extends ModelCard<Quiz> {
  const _TestQuizCard(Quiz quiz) : super(model: quiz);

  @override
  Widget build(BuildContext context) => ListTile(title: Text(model.title));
}

class _QuizRepository implements ModelRepository<Quiz> {
  _QuizRepository(this.quizzes);

  final List<Quiz> quizzes;

  @override
  Future<Result<Quiz>> create(Quiz model) => throw UnimplementedError();

  @override
  Future<Result<bool>> delete(Quiz model) => throw UnimplementedError();

  @override
  Future<Result<bool>> deleteById(int id) => throw UnimplementedError();

  @override
  Future<Result<Unit>> clear() => throw UnimplementedError();

  @override
  Future<Result<Quiz>> read(int id) => throw UnimplementedError();

  @override
  Future<Result<List<Quiz>>> readAll() => throw UnimplementedError();

  @override
  Future<Result<Quiz>> update(Quiz model) => throw UnimplementedError();

  @override
  Stream<Result<List<Quiz>>> watch() async* {
    yield Success(quizzes);
  }
}
