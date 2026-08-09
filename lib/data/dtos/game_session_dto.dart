import 'package:isar_community/isar.dart';
import 'package:quiz_master/data/dtos/quiz_dto.dart';
import 'package:quiz_master/data/dtos/team_dto.dart';
import 'package:quiz_master/data/dtos/topic_dto.dart';
import 'package:quiz_master/domain/models/game_session.dart';
import 'package:quiz_master/domain/models/topic.dart';

part 'game_session_dto.g.dart';

@collection
class GameSessionDto {
  GameSessionDto();

  Id id = 1;
  final quiz = IsarLink<QuizDto>();
  late int activeTopicId;
  late bool isActiveQuestionEasy;
  late int scorePointsForEasy;
  late int scorePointsForHard;
  late List<TeamDto> teams;
  late String status;

  factory GameSessionDto.fromDomain(final GameSession session) {
    final dto = GameSessionDto();
    print("To domain with topic ${session.activeTopic}");
    dto
      ..isActiveQuestionEasy = session.isActiveQuestionEasy
      ..scorePointsForEasy = session.scorePointsForEasy
      ..scorePointsForHard = session.scorePointsForHard
      ..teams = session.teams.map((t) => TeamDto.fromDomain(t)).toList()
      ..activeTopicId = session.activeTopic?.id ?? 0 
      ..status = session.status.name;
    
    dto.quiz.value = QuizDto.fromDomain(session.quiz);
    return dto;
  }

  @ignore
  GameSession get domain {
    final quiz = this.quiz.value;
    if (quiz == null) {
      throw StateError("Game not started because not have choosen quiz");
    }
    Topic? activeTopic;
    if (activeTopicId != 0 && quiz.topics.isNotEmpty) {
      final matchedTopicDto = quiz.topics.where((t) => t.id == activeTopicId).firstOrNull;
      activeTopic = matchedTopicDto?.domain;
    }
    print("Id: $activeTopicId, choosen topic: $activeTopic");
    return GameSession(
      quiz: quiz.domain, 
      activeTopic: activeTopic, 
      isActiveQuestionEasy: isActiveQuestionEasy, 
      scorePointsForEasy: scorePointsForEasy, 
      scorePointsForHard: scorePointsForHard, 
      teams: teams.map((t) => t.domain).toList(), 
      status: GameStatus.values.byName(status)
    );
  }
}