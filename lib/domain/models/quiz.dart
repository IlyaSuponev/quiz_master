import 'package:isar_community/isar.dart';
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

  final Id id;
  final String title;
  final String description;
  final Set<Topic> topics;
}
