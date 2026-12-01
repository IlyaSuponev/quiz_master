import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/domain/models/quiz.dart';
import 'package:quiz_master/domain/models/topic.dart';
import 'package:quiz_master/domain/services/duplicate_detector.dart';

void main() {
  group('DuplicateDetector', () {
    test('matches normalized quiz, topic, and question names', () {
      final quiz = Quiz.empty(id: 1, title: '  Space   Quiz ');
      final quizCopy = Quiz.empty(id: 2, title: 'space quiz');
      final topic = _topic(3, '  Solar   System ');
      final topicCopy = _topic(4, 'solar system');
      final question = Question(id: 5, text: '  What is   Mars? ', answer: 'A');
      final questionCopy = Question(id: 6, text: 'what is mars?', answer: 'B');

      expect(DuplicateDetector.quizzesWithSameTitle(quiz, [quizCopy]), [
        quizCopy,
      ]);
      expect(DuplicateDetector.topicsWithSameTitle(topic, [topicCopy]), [
        topicCopy,
      ]);
      expect(
        DuplicateDetector.questionsWithSameText(question, [questionCopy]),
        [questionCopy],
      );
    });

    test('does not report self or stale matches after text changes', () {
      final quiz = Quiz.empty(id: 7, title: 'New quiz');
      final topic = _topic(8, 'New topic');
      final question = Question(id: 9, text: 'New question', answer: 'A');

      expect(DuplicateDetector.quizzesWithSameTitle(quiz, [quiz]), isEmpty);
      expect(DuplicateDetector.topicsWithSameTitle(topic, [topic]), isEmpty);
      expect(
        DuplicateDetector.questionsWithSameText(question, [question]),
        isEmpty,
      );
    });
  });
}

Topic _topic(int id, String title) => Topic(
  id: id,
  title: title,
  easyQuestion: Question(text: 'Easy', answer: 'A'),
  hardQuestion: Question(text: 'Hard', answer: 'B'),
);
