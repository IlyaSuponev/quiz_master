import 'package:isar_community/isar.dart';
import 'package:quiz_master/domain/models/game_session.dart';

part 'team_dto.g.dart';

@embedded
class TeamDto {
  TeamDto();
  late String name;
  late int score;

  factory TeamDto.fromDomain(final Team team) {
    final dto = TeamDto();
    dto
      ..name = team.name
      ..score = team.score;
    
    return dto;
  }

  @ignore
  Team get domain => Team(name: name, score: score);
}
