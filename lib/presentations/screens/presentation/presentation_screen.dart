import 'dart:async';
import 'package:flutter/material.dart';
import 'package:quiz_master/data/repositories/isar_game_session_repository.dart';
import 'package:quiz_master/domain/models/game_session.dart';
import 'package:quiz_master/domain/models/question.dart';

class PresentationScreen extends StatefulWidget {
  final IsarGameSessionRepository repo;

  const PresentationScreen({super.key, required this.repo});

  @override
  State<PresentationScreen> createState() => _PresentationScreenState();
}

class _PresentationScreenState extends State<PresentationScreen> {
  Timer? _heartbeatTimer;
  GameSession? _session;
  bool _isLoading = true;

  // Переменные для отслеживания изменений (чтобы избежать лишних setState)
  int? _lastActiveTopicId;
  bool? _lastIsActiveQuestionEasy;
  String? _lastStatus;

  @override
  void initState() {
    super.initState();
    _startMultiProcessSync();
  }

  void _startMultiProcessSync() {
    // Запускаем периодический опрос диска Linux
    _heartbeatTimer = Timer.periodic(const Duration(milliseconds: 350), (timer) async {
      final result = await widget.repo.read(1);
      
      result.fold(
        (newSession) {
          // Вычисляем суммарный счет всех команд для быстрой детекции изменений в результатах
          final int newTotalScore = newSession.teams.fold(0, (sum, team) => sum + team.score);
          final int oldTotalScore = _session?.teams.fold<int>(0, (sum, team) => sum + team.score) ?? 0;
          final newIsActiveQuestionEasy = newSession.activeQuestionType == ActiveQuestionType.easy;
          // ПРОВЕРКА НА ИЗМЕНЕНИЕ СОСТОЯНИЯ (Добавлено сравнение общего счета)
          final bool hasChanged = newSession.activeTopic?.id != _lastActiveTopicId ||
              newIsActiveQuestionEasy != _lastIsActiveQuestionEasy ||
              newSession.status.name != _lastStatus ||
              newTotalScore != oldTotalScore || // <--- ДОБАВЛЕНА ЭТА СТРОКА
              _isLoading;

          if (hasChanged && mounted) {
            setState(() {
              _session = newSession;
              _isLoading = false;
              
              _lastActiveTopicId = newSession.activeTopic?.id;
              _lastIsActiveQuestionEasy = newIsActiveQuestionEasy;
              _lastStatus = newSession.status.name;
            });
          }
        },
        (error) {
          // Если сессия удалена (ведущий закрыл игру), сбрасываем состояние
          if (_session != null && mounted) {
            setState(() {
              _session = null;
              _isLoading = false;
              _lastActiveTopicId = null;
              _lastIsActiveQuestionEasy = null;
              _lastStatus = null;
            });
          }
        },
      );
    });
  }

  @override
  void dispose() {
    _heartbeatTimer?.cancel(); 
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final session = _session;
    if (session == null) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Text(
            "Ожидание запуска игры ведущим...",
            style: TextStyle(fontSize: 26, color: Colors.grey, fontStyle: FontStyle.italic),
          ),
        ),
      );
    }

    // ЛОГИКА ЭКРАНА СИНХРОННАЯ И ПЛАВНАЯ
    if (session.activeTopic == null) {
      return _buildTopicsGrid(context, session);
    } else {
      final isActiveQuestionEasy = session.activeQuestionType == ActiveQuestionType.easy;
      final Question currentQuestion = isActiveQuestionEasy
          ? session.activeTopic!.easyQuestion
          : session.activeTopic!.hardQuestion;

      return _buildQuestionView(context, currentQuestion, session);
    }
  }

  // Сетка топиков викторины (Остается без изменений, полностью плавная)
  // РЕЖИМ 1: Общая сетка топиков викторины + Живое табло счета команд внизу экрана
  Widget _buildTopicsGrid(BuildContext context, GameSession session) {
    final topics = session.quiz.topics.toList();
    final teams = session.teams;

    return Padding(
      padding: const EdgeInsets.only(top: 40.0, left: 40.0, right: 40.0, bottom: 24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Заголовок викторины
          Text(
            session.quiz.title,
            style: const TextStyle(fontSize: 42, fontWeight: FontWeight.bold, color: Colors.amber),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            session.quiz.description, 
            style: const TextStyle(fontSize: 18, color: Colors.white70),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          
          // 1. Сетка тем для выбора игроками
          Expanded(
            child: GridView.builder(
              itemCount: topics.length,
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 320,
                mainAxisExtent: 130, // Чуть уменьшили высоту карточек, чтобы дать место счету
                crossAxisSpacing: 24,
                mainAxisSpacing: 24,
              ),
              itemBuilder: (context, index) {
                final topic = topics[index];
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.blueGrey.shade900,
                    border: Border.all(color: Colors.amber.withValues(alpha: 0.4), width: 2),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [
                      BoxShadow(color: Colors.black38, blurRadius: 8, offset: Offset(0, 4)),
                    ],
                  ),
                  padding: const EdgeInsets.all(20),
                  child: Center(
                    child: Text(
                      topic.title,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                      textAlign: TextAlign.center,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                );
              },
            ),
          ),
          
          const SizedBox(height: 24),
          const Divider(color: Colors.white24, height: 1),
          const SizedBox(height: 20),

          // 2. ЖИВОЕ ТАБЛО СЧЕТА КОМАНД (Новый добавленный блок)
          if (teams.isNotEmpty) ...[
            const Text(
              "ТЕКУЩИЙ СЧЕТ КОМАНД",
              style: TextStyle(color: Colors.white38, fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 1.5),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 100, // Фиксированная высота для карусели счета
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: teams.map((team) {
                  return Container(
                    constraints: const BoxConstraints(minWidth: 200, maxWidth: 280),
                    margin: const EdgeInsets.symmetric(horizontal: 12.0),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade900.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.teal.withValues(alpha: 0.3), width: 1.5),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          team.name,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: Colors.white),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "${team.score}",
                              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.tealAccent),
                            ),
                            const SizedBox(width: 6),
                            const Text("🏆", style: TextStyle(fontSize: 22)),
                          ],
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }


  // Отображение активного вопроса во весь экран (Остается без изменений, полностью плавная)
  Widget _buildQuestionView(BuildContext context, Question? question, GameSession session) {
    if (question == null) {
      return const Center(
        child: Text("Выбранный вопрос отсутствует в базе", style: TextStyle(fontSize: 24, color: Colors.white)),
      );
    }
    final isActiveQuestionEasy = session.activeQuestionType == ActiveQuestionType.easy;
    return Padding(
      padding: const EdgeInsets.all(60.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(
              color: isActiveQuestionEasy ? Colors.green.withValues(alpha: 0.15) : Colors.red.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: isActiveQuestionEasy ? Colors.green : Colors.red, width: 1.5),
            ),
            child: Text(
              "${session.activeTopic!.title} • ${isActiveQuestionEasy ? 'Легкий вопрос' : 'Сложный вопрос'}",
              style: TextStyle(
                fontSize: 20, 
                fontWeight: FontWeight.bold, 
                color: isActiveQuestionEasy ? Colors.greenAccent : Colors.redAccent,
              ),
            ),
          ),
          const Spacer(),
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
