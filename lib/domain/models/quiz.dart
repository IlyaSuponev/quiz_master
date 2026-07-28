import 'package:collection/collection.dart';
import 'package:quiz_master/domain/models/model.dart';
import 'package:quiz_master/domain/models/topic.dart';

class Quiz extends Model {
  const Quiz({
    super.id = 0,
    required this.title,
    required this.topics,
    this.description = "",
  });

  Quiz.empty({
    super.id = 0,
    required this.title,
    this.description = "",
  }) : topics = const <Topic>{};

  final String title;
  final String description;
  final Set<Topic> topics;

  Quiz copy({
    int? id,
    String? title,
    String? description,
    Set<Topic>? topics
  }) => Quiz(
    id: id ?? this.id,
    title: title ?? this.title,
    description: description ?? this.description,
    topics: topics ?? this.topics
  );

  @override
  bool operator ==(Object other)  =>
      identical(this, other) ||
      other is Quiz &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          description == other.description &&
          const SetEquality().equals(topics, other.topics);

  @override
  int get hashCode => Object.hash(
    id,
    title,
    description,
    SetEquality().hash(topics)
  );

  @override
  String toString() => "Quiz(id: $id, title: $title, description: $description)";
}
