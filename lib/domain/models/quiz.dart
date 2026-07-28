import 'package:quiz_master/domain/models/topic.dart';

class Quiz {
  const Quiz({
    this.id = 0,
    required this.title,
    required this.topics,
    this.description = "",
  });

  Quiz.empty({
    this.id = 0,
    required this.title,
    this.description = "",
  }) : topics = const <Topic>{};

  final int id;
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
}
