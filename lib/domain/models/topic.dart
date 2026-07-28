import 'package:quiz_master/domain/models/model.dart';
import 'package:quiz_master/domain/models/question.dart';

class Topic extends Model {
  const Topic({
    super.id = 0,
    required this.title,
    required this.easyQuestion,
    required this.hardQuestion,
    this.description = "",
  });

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

  @override
  bool operator ==(Object other) =>
    identical(this, other) ||
      other is Topic &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          description == other.description &&
          easyQuestion == other.easyQuestion &&
          hardQuestion == other.hardQuestion;

  @override
  int get hashCode => Object.hash(
    id,
    title,
    description,
    easyQuestion,
    hardQuestion
  );

  @override
  String toString() => "Topic(id: $id, title: $title, description: $description)";
}
