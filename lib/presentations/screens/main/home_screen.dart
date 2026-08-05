import 'package:flutter/material.dart';
import 'package:quiz_master/data/database/isar_database.dart';
import 'package:quiz_master/data/repositories/isar_quiz_repository.dart';
import 'package:quiz_master/domain/models/quiz.dart';
import 'package:quiz_master/presentations/components/card_list.dart';
import 'package:quiz_master/presentations/components/cards/quiz_card.dart';
import 'package:quiz_master/presentations/components/title_bar.dart';
import 'package:quiz_master/presentations/screens/main/lists/question_list_screen.dart';
import 'package:quiz_master/presentations/screens/main/lists/quiz_list_screen.dart';
import 'package:quiz_master/presentations/screens/main/lists/topic_list_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = IsarQuizRepository(db: IsarDatabase.instance);

    return Scaffold(
      appBar: titleBar(
        context: context,
        actions: [
          IconButton(
            onPressed: () {
              debugPrint("Go to quiz list screen");
              Navigator.push(
                context, 
                MaterialPageRoute(builder: (context) => const QuizListScreen())
              );
            },
            tooltip: "Quiz list",
            icon: const Icon(Icons.quiz)
          ),
          IconButton(
            onPressed: () {
              debugPrint("Go to topic list screen");
              Navigator.push(
                context, 
                MaterialPageRoute(builder: (context) => const TopicListScreen())
              );
            },
            tooltip: "Topic list",
            icon: const Icon(Icons.topic)
          ),
          IconButton(
            onPressed: () {
              debugPrint("Go to question list screen");
              Navigator.push(
                context, 
                MaterialPageRoute(builder: (context) => const QuestionListScreen())
              );
            },
            tooltip: "Question list",
            icon: const Icon(Icons.question_answer)
          ),
        ]
      ),
      body: ModelCardList<Quiz>(
        repo: repo,
        cardFabric: (quiz) {
          return QuizCard.play(
            key: ValueKey(quiz.id),
            model: quiz,
            onPlay: (selectedQuiz) {
              debugPrint("Start quiz: '${selectedQuiz.title}'");
            },
          );
        },
      ),
    );
  }
}