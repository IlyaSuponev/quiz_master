class Question {
  const Question({
    this.id = 0,
    required this.text,
    required this.answer
  });

  final int id;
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
}
