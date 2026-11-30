import 'package:isar_community/isar.dart';
import 'package:quiz_master/data/dtos/topic_dto.dart';
import 'package:quiz_master/domain/models/quiz.dart';

part 'quiz_dto.g.dart';

@collection
class QuizDto {
  QuizDto();

  Id id = Isar.autoIncrement;
  late String title;
  late String description;
  final topics = IsarLinks<TopicDto>();

  factory QuizDto.fromDomain(Quiz q) {
    final dto = QuizDto();
    dto
      ..title = q.title
      ..description = q.description
      ..topics.addAll(q.topics.map((t) => TopicDto.fromDomain(t)));

    if (q.id != 0) {
      dto.id = q.id;
    }
    return dto;
  }

  @ignore
  Quiz get domain {
    if (!topics.isLoaded) {
      throw StateError("Trying to get quiz domain before loading its topics");
    }

    return Quiz(
      id: id,
      title: title, 
      topics: topics.map((dto) => dto.domain).toSet(),
      description: description
    );
  }
}
