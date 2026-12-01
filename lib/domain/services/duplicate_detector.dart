import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/domain/models/quiz.dart';
import 'package:quiz_master/domain/models/topic.dart';

String normalizeDuplicateKey(String value) =>
    value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

class DuplicateDetector {
  static List<Quiz> quizzesWithSameTitle(Quiz item, Iterable<Quiz> all) => all
      .where(
        (other) =>
            other.id != item.id &&
            normalizeDuplicateKey(other.title) ==
                normalizeDuplicateKey(item.title),
      )
      .toList();

  static List<Topic> topicsWithSameTitle(Topic item, Iterable<Topic> all) => all
      .where(
        (other) =>
            other.id != item.id &&
            normalizeDuplicateKey(other.title) ==
                normalizeDuplicateKey(item.title),
      )
      .toList();

  static List<Question> questionsWithSameText(
    Question item,
    Iterable<Question> all,
  ) => all
      .where(
        (other) =>
            other.id != item.id &&
            normalizeDuplicateKey(other.text) ==
                normalizeDuplicateKey(item.text),
      )
      .toList();
}
