import 'package:isar_community/isar.dart';
import 'package:quiz_master/domain/models/question.dart';

part 'question_dto.g.dart';

@collection
class QuestionDto {
  QuestionDto();

  Id id = Isar.autoIncrement;
  
  late String text;
  late String answer;

  factory QuestionDto.fromDomain(final Question q) {
    final dto = QuestionDto();
    dto
      ..text = q.text
      ..answer = q.answer;

    if (q.id != 0) {
      dto.id = q.id;
    }
    return dto;
  }

  @ignore
  Question get domain => Question(id: id, text: text, answer: answer);
}
