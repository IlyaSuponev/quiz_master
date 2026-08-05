import 'package:flutter/material.dart';
import 'package:quiz_master/data/database/isar_database.dart';
import 'package:quiz_master/data/repositories/isar_quiz_repository.dart';
import 'package:quiz_master/domain/models/quiz.dart';
import 'package:quiz_master/presentations/components/card_list.dart';
import 'package:quiz_master/presentations/components/cards/quiz_card.dart';
import 'package:quiz_master/presentations/components/title_bar.dart';

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    final quizRepository = IsarQuizRepository(db: IsarDatabase.instance);

    return MaterialApp(
      home: Scaffold(
        appBar: titleBar(
          context: context,
          actions: []
        ),
        body: ModelCardList<Quiz>(
          repo: quizRepository,
          cardFabric: (quiz) {
            return QuizCard.play(
              key: ValueKey(quiz.id),
              model: quiz,
              onPlay: (selectedQuiz) {
                debugPrint("Кликнули по запуску викторины: ${selectedQuiz.title}");
              },
            );
          },
        ),
      ),
    );
  }
}
