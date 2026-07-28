import 'package:quiz_master/domain/models/question.dart';

class Topic {
  const Topic({
    this.id = 0,
    required this.title,
    required this.easyQuestion,
    required this.hardQuestion,
    this.description = "",
  });

  final int id;
  final String title;
  final String description;
  final Question easyQuestion;
  final Question hardQuestion;

  Topic copy({
    int? id,
    String? title,
    String? description,
    Question? easyQuestion,
    Question? hardQuestion
  }) => Topic(
    id: id ?? this.id,
    title: title ?? this.title, 
    easyQuestion: easyQuestion ?? this.easyQuestion, 
    hardQuestion: hardQuestion ?? this.hardQuestion,
    description: description ?? this.description
  );
}
