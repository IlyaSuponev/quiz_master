import 'package:isar_community/isar.dart';
import 'package:quiz_master/domain/models/game_session.dart';

part 'topic_metadata_dto.g.dart';

@embedded
class TopicMetadataDto {
  TopicMetadataDto();

  late String easyQuestionMetadata;
  late String hardQuestionMetadata;
  
  factory TopicMetadataDto.fromDomain(TopicMetadata m) {
    final dto = TopicMetadataDto();
    dto
      ..easyQuestionMetadata = m.easyQuestionMetadata.name
      ..hardQuestionMetadata = m.hardQuestionMetadata.name;
    
    return dto;
  }

  @ignore
  TopicMetadata get domain => TopicMetadata(
    easyQuestionMetadata: QuestionMetadata.values.byName(easyQuestionMetadata), 
    hardQuestionMetadata: QuestionMetadata.values.byName(hardQuestionMetadata)
  );
}