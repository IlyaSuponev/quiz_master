import 'dart:io';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:quiz_master/data/repositories/isar_game_session_repository.dart';
import 'package:quiz_master/domain/models/game_session.dart';
import 'package:quiz_master/domain/models/topic.dart';
import 'package:quiz_master/presentations/components/cards/topic_card.dart';
import 'package:quiz_master/presentations/components/title_bar.dart';

class GameControlScreen extends StatefulWidget {
  final IsarGameSessionRepository repo;

  const GameControlScreen({super.key, required this.repo});

  @override
  State<GameControlScreen> createState() => _GameControlScreenState();
}

class _GameControlScreenState extends State<GameControlScreen> {
  void _modifyTeamScore(final GameSession session, final Team team, final int idx, final int modifier) async {
    final newTeam = team.copy(score: team.score + modifier);
    final updatedTeams = List<Team>.from(session.teams);
    updatedTeams[idx] = newTeam;
    await widget.repo.update(session.copy(teams: updatedTeams));
  }

  void _activateQuestion(GameSession session, Topic topic, bool isEasy) async {
    debugPrint("Activate ${isEasy ? 'easy' : 'hard'} question form topic '${topic.title}'");
    
    final updatedSession = session.copy(
      activeTopicGenerator: () => topic,
    );
    final activeTopicMetadata = updatedSession.topicsMetadata[topic] ?? TopicMetadata.init();
    await widget.repo.update(
      updatedSession.switchTopicMetadata(
        topic: topic, 
        meta: activeTopicMetadata.switchQuestionMetadataByType(isEasy, QuestionMetadata.active)
      )
    );
  }

  Process? _projectorProcess;
  bool get isProjectorLive => _projectorProcess != null;

  void _toggleProjector() async {
    final projectorProcess = _projectorProcess;
    if (projectorProcess != null) {
      projectorProcess.kill(ProcessSignal.sigkill);
      setState(() {
        _projectorProcess = null;
      });
      debugPrint("Deactivate projector process");
      return;
    }
    // projectorProcess == null
    try {
      final String executablePath = Platform.resolvedExecutable;
      final process = await Process.start(
        executablePath,
        ['--second-window'],
      );

      setState(() {
        _projectorProcess = process;
      });

      debugPrint("Activate projector process");
      process.exitCode.then((code) {
        if (mounted) {
          setState(() {
            _projectorProcess = null;
          });
          debugPrint("Projector process was closed by user");
        }
      });

    } catch (e) {
      debugPrint("Error on activate projector process");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Can't activate projector: $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  void dispose() {
    _projectorProcess?.kill(ProcessSignal.sigkill);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: widget.repo.watch(), 
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _onLoading(context);
        } 
        final data = snapshot.data;
        if (!snapshot.hasData || snapshot.hasError || data == null) {
          return _onErrorOnLoading(context);
        }
        return data.fold(
          (sessions) {
            if (sessions.isEmpty) return _onErrorOnLoading(context);
            return _onSuccess(context, sessions.first);
          },
          (ex) => _onErrorOnLoading(context)
        );
      }
    );
  }

  Widget _onSuccess(BuildContext context, final GameSession session) {
    return Scaffold(
      appBar: titleBar(
        context: context, 
        subtitle: "Game '${session.quiz.title}'",
        actions: [
          OutlinedButton.icon(
            onPressed: _toggleProjector,
            style: OutlinedButton.styleFrom(
              foregroundColor: isProjectorLive ? Colors.green.shade700 : Colors.black87,
              side: BorderSide(color: isProjectorLive ? Colors.green.shade600 : Colors.grey.shade400),
              backgroundColor: isProjectorLive ? Colors.green.shade50 : null,
            ),
            icon: Icon(isProjectorLive ? Icons.videocam : Icons.videocam_off, size: 18),
            label: Text("Projector ${isProjectorLive ? 'ON' : 'OFF'}", style: const TextStyle(fontSize: 13)),
          )
        ]
      ),
      body: Column(
        children: [
          _gameControler(context, session),
          const Divider(),
          _scoreControler(context, session),
        ],
      ),
    );
  }

  Widget _scoreControler(
    BuildContext context, 
    final GameSession session, 
  ) => SizedBox(
    height: 150,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: session.teams.mapIndexed(
        (idx, team) => Expanded(child: _teamScoreController(context, session, team, idx))
      ).toList(),
    )
  );

  Widget _teamScoreController(
    BuildContext context,
    final GameSession session,
    final Team team,
    final int idx
  ) => Card(
    elevation: 2,
    margin: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 6.0),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            team.name, 
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black87),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          
          Text(
            "${team.score} 🏆", 
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.teal),
          ),
          const SizedBox(height: 6),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              OutlinedButton(
                onPressed: () => _modifyTeamScore(session, team, idx, session.scorePointsForEasy),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  minimumSize: const Size(44, 28), // Компактный размер кнопки
                  textStyle: const TextStyle(fontSize: 12),
                ),
                child: Text("+${session.scorePointsForEasy}"),
              ),
              const SizedBox(width: 6),
              OutlinedButton(
                onPressed: () => _modifyTeamScore(session, team, idx, session.scorePointsForHard),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  minimumSize: const Size(44, 28),
                  textStyle: const TextStyle(fontSize: 12),
                ),
                child: Text("+${session.scorePointsForHard}"),
              ),
              const SizedBox(width: 2),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                icon: const Icon(Icons.remove_circle_outline, color: Colors.redAccent, size: 18),
                onPressed: () => _modifyTeamScore(session, team, idx, -5),
              ),
            ],
          )
        ],
      ),
    ),
  );

  Widget _gameControler(
    BuildContext context, 
    final GameSession session,
  ) => Expanded(
    flex: 1,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      child: session.activeTopic == null 
        ? _onNotHaveActiveTopic(context, session) // Добавили context
        : _onHaveActiveTopic(context, session),
    ),
  );

  Widget _onNotHaveActiveTopic(
    BuildContext context,
    final GameSession session,
  ) {
    final topicSet = session.quiz.topics;
    
    if (topicSet.isEmpty) {
      return const Center(
        child: Text(
          "Not have topics in quiz",
          style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
        ),
      );
    }

    return _topicList(
      context: context,
      session: session,
      topics: topicSet,
      isChoosable: true,
    );
  }

  Widget _topicList({
    required BuildContext context,
    required final GameSession session,
    required final Set<Topic> topics,
    required final bool isChoosable,
  }) {
    return ListView.builder(
      scrollDirection: Axis.vertical,
      itemCount: topics.length,
      itemBuilder: (context, idx) {
        final currentTopic = topics.elementAt(idx);
        return TopicCard.game(
          model: currentTopic,
          onChooseEasy: isChoosable ? (question) => _activateQuestion(session, currentTopic, true) : null,
          onChooseHard: isChoosable ? (question) => _activateQuestion(session, currentTopic, false) : null,
        );
      },
    );
  }

  Widget _onHaveActiveTopic(
    BuildContext context,
    final GameSession session,
  ) {
    final isActiveQuestionEasy = session.activeQuestionType == ActiveQuestionType.easy;
    final liveQuestion = isActiveQuestionEasy
        ? session.activeTopic!.easyQuestion
        : session.activeTopic!.hardQuestion;

    final int currentPoints = isActiveQuestionEasy
        ? session.scorePointsForEasy 
        : session.scorePointsForHard;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ЧАСТЬ 1: Левая половина экрана — список всех тем викторины для наглядности ведущему
        Expanded(
          flex: 1,
          child: Padding(
            padding: const EdgeInsets.only(right: 8.0),
            // Выводим список тем, но передаем флаг isChoosable: false, 
            // чтобы кнопки других вопросов заблокировались, пока идет ответ на текущий
            child: _topicList(
              context: context,
              session: session,
              topics: session.quiz.topics,
              isChoosable: false, 
            ),
          ),
        ),

        // Вертикальный аккуратный разделитель между половинами экрана
        const VerticalDivider(width: 1, thickness: 1),

        // ЧАСТЬ 2: Правая половина экрана — детальная карточка выбранного вопроса и ответа
        Expanded(
          flex: 1,
          child: Padding(
            padding: const EdgeInsets.only(left: 8.0),
            child: Card(
              elevation: 3,
              color: Colors.orange.shade50, // Мягкий цвет активного вопроса
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Плашка-индикатор сложности и очков
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: isActiveQuestionEasy ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: isActiveQuestionEasy ? Colors.green : Colors.red),
                      ),
                      child: Text(
                        "${isActiveQuestionEasy ? 'Easy' : 'Hard'} question ($currentPoints🏆)",
                        style: TextStyle(
                          fontSize: 13, 
                          fontWeight: FontWeight.bold, 
                        color: isActiveQuestionEasy ? Colors.green.shade900 : Colors.red.shade900
                        ),
                      ),
                    ),
                    const Spacer(),
                    
                    // Вывод текста вопроса
                    const Text(
                      "Question: ",
                      style: TextStyle(color: Colors.black54, fontSize: 12, fontStyle: FontStyle.italic),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      liveQuestion.text,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.black87, height: 1.3),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    
                    // Вывод правильного ответа для ведущего
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.green.shade100.withOpacity(0.4),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          style: const TextStyle(fontSize: 15, color: Colors.black87),
                          children: [
                            const TextSpan(text: "Answer:\n", style: TextStyle(color: Colors.black54, fontSize: 12, height: 1.5)),
                            TextSpan(
                              text: liveQuestion.answer, 
                              style: TextStyle(color: Colors.green.shade900, fontWeight: FontWeight.bold, fontSize: 16)
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Spacer(),
                    const Divider(),
                    const SizedBox(height: 6),
                    
                    // Кнопка закрытия вопроса и возврата к сетке тем
                    SizedBox(
                      width: double.infinity,
                      height: 40,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          debugPrint("Close question");
                          await widget.repo.update(
                            session.copy(
                              activeTopicGenerator: () => null
                            )
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueGrey.shade700,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        icon: const Icon(Icons.grid_view, size: 16),
                        label: const Text("Close question", style: TextStyle(fontSize: 13)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
 
  Widget _onLoading(BuildContext context) => Scaffold(
    appBar: titleBar(context: context, subtitle: "Game loading"),
    body: Center(child: CircularProgressIndicator())
  );

  Widget _onErrorOnLoading(BuildContext context) => Scaffold(
    appBar: titleBar(context: context, subtitle: "Game loading error"),
    body: Center(child: Text("Not found game to start"))
  );
}
