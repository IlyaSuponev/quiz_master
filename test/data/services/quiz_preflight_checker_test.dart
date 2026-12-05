import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/data/services/quiz_preflight_checker.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/domain/models/quiz.dart';
import 'package:quiz_master/domain/models/quiz_soundtrack.dart';
import 'package:quiz_master/domain/models/topic.dart';

void main() {
  test(
    'reports empty quizzes, incomplete topics, and duplicate questions',
    () async {
      final checker = QuizPreflightChecker(mediaExists: (_, _) async => true);
      final report = await checker.check(
        Quiz(
          title: 'Readiness check',
          topics: {
            Topic(
              id: 1,
              title: 'History',
              easyQuestion: const Question(
                text: '  First  question ',
                answer: 'A',
              ),
              hardQuestion: const Question(text: '', answer: ''),
            ),
            Topic(
              id: 2,
              title: 'Culture',
              easyQuestion: const Question(text: 'Other', answer: 'B'),
              hardQuestion: const Question(text: 'first question', answer: 'C'),
            ),
          },
        ),
      );

      expect(
        report.issues.map((issue) => issue.type),
        containsAll([
          QuizPreflightIssueType.emptyQuestion,
          QuizPreflightIssueType.duplicateQuestion,
        ]),
      );
      final duplicate = report.issues.singleWhere(
        (issue) => issue.type == QuizPreflightIssueType.duplicateQuestion,
      );
      expect(duplicate.locations, hasLength(2));
    },
  );

  test(
    'reports empty quizzes and missing question and soundtrack media',
    () async {
      final checker = QuizPreflightChecker(mediaExists: (_, _) async => false);
      final emptyReport = await checker.check(Quiz.empty(title: 'Empty'));
      expect(emptyReport.issues.single.type, QuizPreflightIssueType.noTopics);

      final report = await checker.check(
        Quiz(
          title: 'Missing files',
          topics: {
            Topic(
              id: 1,
              title: 'Topic',
              easyQuestion: const Question(
                text: 'Question',
                answer: 'Answer',
                media: QuestionMedia.audio(
                  fileName: 'question.wav',
                  audioFileId: 'audio-id',
                ),
              ),
              hardQuestion: const Question(
                text: 'Hard question',
                answer: 'Answer',
              ),
            ),
          },
          startSoundtrack: const QuizSoundtrack(
            fileName: 'opening.wav',
            fileId: 'opening-id',
          ),
          backgroundSoundtrack: const QuizSoundtrack(
            fileName: 'background.wav',
            fileId: 'background-id',
          ),
        ),
      );
      expect(
        report.issues.where(
          (issue) => issue.type == QuizPreflightIssueType.missingMedia,
        ),
        hasLength(3),
      );
    },
  );

  test('does not warn for a complete quiz with available media', () async {
    final report = await QuizPreflightChecker(mediaExists: (_, _) async => true)
        .check(
          Quiz(
            title: 'Ready',
            topics: {
              Topic(
                id: 1,
                title: 'Topic',
                easyQuestion: const Question(text: 'Easy?', answer: 'Yes'),
                hardQuestion: const Question(text: 'Hard?', answer: 'Yes'),
              ),
            },
          ),
        );

    expect(report.hasWarnings, isFalse);
  });
}
