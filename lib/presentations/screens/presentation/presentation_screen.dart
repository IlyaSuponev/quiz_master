import 'package:flutter/material.dart';
import 'package:quiz_master/data/repositories/isar_game_session_repository.dart';
import 'package:quiz_master/domain/models/game_session.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:result_dart/result_dart.dart';

class PresentationScreen extends StatelessWidget {
  final IsarGameSessionRepository repo;

  const PresentationScreen({super.key, required this.repo});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Чистый черный фон идеально подходит для проекторов и ТВ
      body: StreamBuilder<Result<List<GameSession>>>(
        stream: repo.watch(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.hasError) {
            return const Center(
              child: Text("Ошибка подключения к игровой сессии", style: TextStyle(color: Colors.white54)),
            );
          }

          return snapshot.data!.fold(
            (sessions) {
              // Если игра еще не запущена на пульте управления
              if (sessions.isEmpty) {
                return const Center(
                  child: Text(
                    "Ожидание запуска игры ведущим...",
                    style: TextStyle(fontSize: 28, color: Colors.grey, fontStyle: FontStyle.italic),
                  ),
                );
              }

              final session = sessions.first;

              // ЛОГИКА ОПРЕДЕЛЕНИЯ ЭКРАНА НА ОСНОВЕ ВАШЕЙ МОДЕЛИ
              if (session.activeTopic == null) {
                // Если активного топика нет — выводим сетку выбора тем для игроков
                return _buildTopicsGrid(context, session);
              } else {
                // Если топик выбран — извлекаем вопрос на основе сложности
                final Question currentQuestion = session.isActiveQuestionEasy
                    ? session.activeTopic!.easyQuestion
                    : session.activeTopic!.hardQuestion;

                return _buildQuestionView(context, currentQuestion, session);
              }
            },
            (error) => Center(child: Text("Ошибка БД: $error", style: const TextStyle(color: Colors.red))),
          );
        },
      ),
    );
  }

  // ЭКРАН ЗРИТЕЛЕЙ 1: Сетка топиков викторины («Своя Игра» стиль)
  Widget _buildTopicsGrid(BuildContext context, GameSession session) {
    final topics = session.quiz.topics.toList();

    return Padding(
      padding: const EdgeInsets.all(48.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            session.quiz.title,
            style: const TextStyle(fontSize: 42, fontWeight: FontWeight.bold, color: Colors.amber),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            session.quiz.description, 
            style: const TextStyle(fontSize: 20, color: Colors.white70),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 50),
          
          // Сетка тем для выбора игроками
          Expanded(
            child: GridView.builder(
              itemCount: topics.length,
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 320,
                mainAxisExtent: 150,
                crossAxisSpacing: 24,
                mainAxisSpacing: 24,
              ),
              itemBuilder: (context, index) {
                final topic = topics[index];
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.blueGrey.shade900,
                    border: Border.all(color: Colors.amber.withOpacity(0.4), width: 2),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(color: Colors.black38, blurRadius: 8, offset: const Offset(0, 4)),
                    ]
                  ),
                  padding: const EdgeInsets.all(20),
                  child: Center(
                    child: Text(
                      topic.title,
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                      textAlign: TextAlign.center,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ЭКРАН ЗРИТЕЛЕЙ 2: Отображение активного вопроса во весь экран
  Widget _buildQuestionView(BuildContext context, Question? question, GameSession session) {
    if (question == null) {
      return const Center(
        child: Text("Выбранный вопрос отсутствует в базе", style: TextStyle(fontSize: 24, color: Colors.white)),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(60.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Аккуратный индикатор текущей категории сверху экрана
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(
              color: session.isActiveQuestionEasy ? Colors.green.withOpacity(0.15) : Colors.red.withOpacity(0.15),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: session.isActiveQuestionEasy ? Colors.green : Colors.red, width: 1.5),
            ),
            child: Text(
              "${session.activeTopic!.title} • ${session.isActiveQuestionEasy ? 'Легкий вопрос' : 'Сложный вопрос'}",
              style: TextStyle(
                fontSize: 20, 
                fontWeight: FontWeight.bold, 
                color: session.isActiveQuestionEasy ? Colors.greenAccent : Colors.redAccent
              ),
            ),
          ),
          const Spacer(),
          
          // Огромный, легко читаемый текст вопроса для команд
          Text(
            question.text,
            style: const TextStyle(fontSize: 46, fontWeight: FontWeight.w600, color: Colors.white, height: 1.4),
            textAlign: TextAlign.center,
          ),
          
          const Spacer(),
        ],
      ),
    );
  }
}
