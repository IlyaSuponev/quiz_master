import 'package:quiz_master/domain/models/model.dart';

class Question extends Model {
  const Question({
    super.id = 0,
    required this.text,
    required this.answer
  });

  final String text;
  final String answer;

  Question copy({
    int? id,
    String? text,
    String? answer
  }) => Question(
    id: id ?? this.id,
    text: text ?? this.text, 
    answer: answer ?? this.answer
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Question &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          text == other.text &&
          answer == other.answer;

  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    text,
    answer
  );

  @override
  String toString() => "Question(id: $id, text: $text, answer: $answer)";
}
