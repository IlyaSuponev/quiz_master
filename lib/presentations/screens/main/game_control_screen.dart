import 'package:flutter/material.dart';
import 'package:quiz_master/data/repositories/isar_game_session_repository.dart';
import 'package:quiz_master/domain/models/game_session.dart';
import 'package:quiz_master/domain/models/topic.dart';
import 'package:result_dart/result_dart.dart';

class GameControlScreen extends StatefulWidget {
  final IsarGameSessionRepository repo;

  const GameControlScreen({super.key, required this.repo});

  @override
  State<GameControlScreen> createState() => _GameControlScreenState();
}

class _GameControlScreenState extends State<GameControlScreen> {
  bool _isProjectorEnabled = false;

  void _toggleProjector() {
    setState(() {
      _isProjectorEnabled = !_isProjectorEnabled;
    });
    // debugPrint(_isProjectorEnabled 
    //   ? "🕹️ СИСТЕМА: Запрос на запуск Второго Окна ОС (--second-window)"
    //   : "🕹️ СИСТЕМА: Запрос на принудительное закрытие Второго Окна"
    // );
  }

  void _modifyTeamScore(GameSession session, int teamIndex, int points) async {
    final updatedTeams = List<Team>.from(session.teams);
    updatedTeams[teamIndex] = updatedTeams[teamIndex].copy(score: updatedTeams[teamIndex].score + points);
    await widget.repo.update(session.copy(teams: updatedTeams));
  }

  void _selectActiveQuestion(GameSession session, Topic topic, bool isEasy) async {
    await widget.repo.update(session.copy(activeTopic: topic, isActiveQuestionEasy: isEasy));
  }

  void _resetToTopicsGrid(GameSession session) async {
    await widget.repo.update(session.copy(activeTopic: null));
  }

  void _closeGameSession() async {
    await widget.repo.deleteById(1);
    if (mounted) Navigator.pop(context);
  }
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Result<List<GameSession>>>(
      stream: widget.repo.watch(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (!snapshot.hasData) {
          return const Scaffold(body: Center(child: Text("Not found game")));
        }

        return snapshot.data!.fold(
          (sessions) {
            if (sessions.isEmpty) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) Navigator.pop(context);
              });
              return const Scaffold(body: SizedBox.shrink());
            }

            final session = sessions.first;

            return Scaffold(
              appBar: AppBar(
                title: Text("🕹️ Game controler: ${session.quiz.title}"),
                backgroundColor: Colors.blueGrey.shade900,
                foregroundColor: Colors.white,
                leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: _closeGameSession),
                actions: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: OutlinedButton.icon(
                      onPressed: _toggleProjector,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _isProjectorEnabled ? Colors.greenAccent : Colors.white70,
                        side: BorderSide(color: _isProjectorEnabled ? Colors.greenAccent : Colors.white30),
                      ),
                      icon: Icon(_isProjectorEnabled ? Icons.videocam : Icons.videocam_off),
                      label: Text(_isProjectorEnabled ? "Proector: ON" : "Proector OFF"),
                    ),
                  ),
                  IconButton(icon: const Icon(Icons.disabled_by_default, color: Colors.redAccent), onPressed: _closeGameSession),
                ],
              ),
              body: Row(
                children: [
                  // ЛЕВАЯ ПАНЕЛЬ: ТЕМЫ И ВОПРОСЫ
                  Expanded(
                    flex: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text("Round:", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              ElevatedButton.icon(
                                onPressed: session.activeTopic == null ? null : () => _resetToTopicsGrid(session),
                                icon: const Icon(Icons.grid_view),
                                label: const Text("Topics"),
                              ),
                            ],
                          ),
                          const Divider(height: 20),
                          Expanded(
                            child: ListView.builder(
                              itemCount: session.quiz.topics.length,
                              itemBuilder: (context, idx) {
                                final topic = session.quiz.topics!.elementAt(idx);
                                final isCurrentTopic = session.activeTopic?.id == topic.id;

                                return ExpansionTile(
                                  initiallyExpanded: isCurrentTopic,
                                  title: Text(topic.title, style: TextStyle(fontWeight: FontWeight.bold, color: isCurrentTopic ? Colors.teal.shade700 : Colors.black87)),
                                  children: [
                                    ListTile(
                                      title: Text(topic.easyQuestion.text),
                                      subtitle: Text("Cost: ${session.scorePointsForEasy} points"),
                                      trailing: ElevatedButton(
                                        style: ElevatedButton.styleFrom(backgroundColor: (isCurrentTopic && session.isActiveQuestionEasy) ? Colors.green : null),
                                        onPressed: () => _selectActiveQuestion(session, topic, true),
                                        child: const Text("Print"),
                                      ),
                                    ),
                                    ListTile(
                                      title: Text(topic.hardQuestion.text),
                                      subtitle: Text("Cost: ${session.scorePointsForHard} points"),
                                      trailing: ElevatedButton(
                                        style: ElevatedButton.styleFrom(backgroundColor: (isCurrentTopic && !session.isActiveQuestionEasy) ? Colors.green : null),
                                        onPressed: () => _selectActiveQuestion(session, topic, false),
                                        child: const Text("Print"),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // ВЕРТИКАЛЬНЫЙ РАЗДЕЛИТЕЛЬ СЕТКИ И КОМАНД
                  const VerticalDivider(width: 1),

                  // ПРАВАЯ ЧАСТЬ: Живое табло управления очками команд
                  Expanded(
                    flex: 1,
                    child: Container(
                      color: Colors.grey.shade50,
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Score:", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 12),
                          Expanded(
                            child: ListView.builder(
                              itemCount: session.teams.length,
                              itemBuilder: (context, index) {
                                final team = session.teams[index];
                                return Card(
                                  margin: const EdgeInsets.symmetric(vertical: 6.0),
                                  child: Padding(
                                    padding: const EdgeInsets.all(12.0),
                                    child: Column(
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(team.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                            Text("${team.score} 🏆", style: const TextStyle(fontSize: 16, color: Colors.amber, fontWeight: FontWeight.bold)),
                                          ],
                                        ),
                                        const SizedBox(height: 12),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                          children: [
                                            OutlinedButton(
                                              onPressed: () => _modifyTeamScore(session, index, session.scorePointsForEasy), 
                                              child: Text("+${session.scorePointsForEasy}")
                                            ),
                                            OutlinedButton(
                                              onPressed: () => _modifyTeamScore(session, index, session.scorePointsForHard), 
                                              child: Text("+${session.scorePointsForHard}")
                                            ),
                                            IconButton(
                                              icon: const Icon(Icons.remove_circle_outline, color: Colors.redAccent), 
                                              onPressed: () => _modifyTeamScore(session, index, -5)
                                            ),
                                          ],
                                        )
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                ],
              ),
            );
          },
          (error) => Scaffold(body: Center(child: Text("Ошибка Isar: $error", style: const TextStyle(color: Colors.red)))),
        );
      },
    );
  }
}
