import 'package:isar_community/isar.dart';
import 'package:quiz_master/data/dtos/question_dto.dart';
import 'package:quiz_master/domain/models/topic.dart';

part 'topic_dto.g.dart';

@collection
class TopicDto {
  TopicDto();

  Id id = Isar.autoIncrement;

  late String title;
  late String description;
  final easyQuestion = IsarLink<QuestionDto>(); 
  final hardQuestion = IsarLink<QuestionDto>();

  factory TopicDto.fromDomain(final Topic t) {
    final dto = TopicDto();
    dto
      ..title = t.title
      ..description = t.description
      ..easyQuestion.value = QuestionDto.fromDomain(t.easyQuestion)
      ..hardQuestion.value = QuestionDto.fromDomain(t.hardQuestion);

    if (t.id != 0) {
      dto.id = t.id;
    }
    return dto;
  }

  @ignore
  Topic get domain {
    final easy = easyQuestion.value;
    if (easy == null) throw StateError("Trying to get topic domain before loading its easy question");
    final hard = hardQuestion.value;
    if (hard == null) throw StateError("Trying to get topic domain before loading its hard question");
    
    return Topic(
      id: id, 
      title: title, 
      description: description,
      easyQuestion: easy.domain,
      hardQuestion: hard.domain
    );
  }
}
