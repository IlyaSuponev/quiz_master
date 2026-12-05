import 'package:collection/collection.dart';
import 'package:quiz_master/domain/models/model.dart';
import 'package:quiz_master/domain/models/topic.dart';
import 'package:quiz_master/domain/models/quiz_soundtrack.dart';

class Quiz extends Model {
  const Quiz({
    super.id = 0,
    required this.title,
    required this.topics,
    this.description = "",
    this.startSoundtrack,
    this.questionSoundtrack,
    this.winnerSoundtrack,
    this.drawSoundtrack,
    this.backgroundSoundtrack,
    this.backgroundMusicVolumePercent = defaultBackgroundMusicVolumePercent,
  });

  Quiz.empty({
    super.id = 0,
    required this.title,
    this.description = "",
    this.startSoundtrack,
    this.questionSoundtrack,
    this.winnerSoundtrack,
    this.drawSoundtrack,
    this.backgroundSoundtrack,
    this.backgroundMusicVolumePercent = defaultBackgroundMusicVolumePercent,
  }) : topics = const <Topic>{};

  final String title;
  final String description;
  final Set<Topic> topics;
  final QuizSoundtrack? startSoundtrack;
  final QuizSoundtrack? questionSoundtrack;
  final QuizSoundtrack? winnerSoundtrack;
  final QuizSoundtrack? drawSoundtrack;
  final QuizSoundtrack? backgroundSoundtrack;
  static const defaultBackgroundMusicVolumePercent = 10;
  final int backgroundMusicVolumePercent;

  Quiz copy({
    int? id,
    String? title,
    String? description,
    Set<Topic>? topics,
    QuizSoundtrack? startSoundtrack,
    QuizSoundtrack? questionSoundtrack,
    bool clearStartSoundtrack = false,
    bool clearQuestionSoundtrack = false,
    QuizSoundtrack? winnerSoundtrack,
    QuizSoundtrack? drawSoundtrack,
    bool clearWinnerSoundtrack = false,
    bool clearDrawSoundtrack = false,
    QuizSoundtrack? backgroundSoundtrack,
    bool clearBackgroundSoundtrack = false,
    int? backgroundMusicVolumePercent,
  }) => Quiz(
    id: id ?? this.id,
    title: title ?? this.title,
    description: description ?? this.description,
    topics: topics ?? this.topics,
    startSoundtrack: clearStartSoundtrack
        ? null
        : startSoundtrack ?? this.startSoundtrack,
    questionSoundtrack: clearQuestionSoundtrack
        ? null
        : questionSoundtrack ?? this.questionSoundtrack,
    winnerSoundtrack: clearWinnerSoundtrack
        ? null
        : winnerSoundtrack ?? this.winnerSoundtrack,
    drawSoundtrack: clearDrawSoundtrack
        ? null
        : drawSoundtrack ?? this.drawSoundtrack,
    backgroundSoundtrack: clearBackgroundSoundtrack
        ? null
        : backgroundSoundtrack ?? this.backgroundSoundtrack,
    backgroundMusicVolumePercent:
        backgroundMusicVolumePercent ?? this.backgroundMusicVolumePercent,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Quiz &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          description == other.description &&
          const SetEquality().equals(topics, other.topics) &&
          startSoundtrack == other.startSoundtrack &&
          questionSoundtrack == other.questionSoundtrack &&
          winnerSoundtrack == other.winnerSoundtrack &&
          drawSoundtrack == other.drawSoundtrack &&
          backgroundSoundtrack == other.backgroundSoundtrack &&
          backgroundMusicVolumePercent == other.backgroundMusicVolumePercent;

  @override
  int get hashCode => Object.hash(
    id,
    title,
    description,
    SetEquality().hash(topics),
    startSoundtrack,
    questionSoundtrack,
    winnerSoundtrack,
    drawSoundtrack,
    backgroundSoundtrack,
    backgroundMusicVolumePercent,
  );

  @override
  String toString() =>
      "Quiz(id: $id, title: $title, description: $description)";
}
