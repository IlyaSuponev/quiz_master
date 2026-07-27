import 'package:isar_community/isar.dart';

class Question {
  const Question({
    this.id = 0,
    required this.text,
    required this.answer
  });

  final Id id;
  final String text;
  final String answer;
}
