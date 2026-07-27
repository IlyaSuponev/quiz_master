import 'package:isar_community/isar.dart';
import 'package:quiz_master/domain/models/question.dart';

class Topic {
  const Topic({
    this.id = 0,
    required this.title,
    required this.easyQuestion,
    required this.hardQuestion,
    this.description = "",
  });

  final Id id;
  final String title;
  final String description;
  final Question easyQuestion;
  final Question hardQuestion;
}
