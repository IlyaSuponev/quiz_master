import 'package:flutter/material.dart';
import 'package:quiz_master/data/database/isar_database.dart';
import 'package:quiz_master/data/repositories/isar_game_session_repository.dart';
import 'package:quiz_master/data/services/quiz_preflight_checker.dart';
import 'package:quiz_master/data/repositories/isar_quiz_repository.dart';
import 'package:quiz_master/domain/models/game_session.dart';
import 'package:quiz_master/domain/models/quiz.dart';
import 'package:quiz_master/domain/services/duplicate_detector.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';
import 'package:quiz_master/presentations/components/about_app_button.dart';
import 'package:quiz_master/presentations/components/card_list.dart';
import 'package:quiz_master/presentations/components/cards/quiz_card.dart';
import 'package:quiz_master/presentations/components/dialogs/game_setup_dialog.dart';
import 'package:quiz_master/presentations/components/dialogs/quiz_preflight_dialog.dart';
import 'package:quiz_master/presentations/components/title_bar.dart';
import 'package:quiz_master/presentations/screens/main/game_control_screen.dart';
import 'package:quiz_master/presentations/screens/main/lists/question_list_screen.dart';
import 'package:quiz_master/presentations/screens/main/lists/quiz_list_screen.dart';
import 'package:quiz_master/presentations/screens/main/lists/music_sample_list_screen.dart';
import 'package:quiz_master/presentations/screens/main/lists/topic_list_screen.dart';
import 'package:quiz_master/presentations/controllers/settings_controller.dart';
import 'package:quiz_master/presentations/screens/main/settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.settingsController});

  final SettingsController settingsController;

  Future<void> _startQuiz(
    BuildContext context,
    Quiz quiz,
    IsarGameSessionRepository sessionRepo,
    SettingsController settingsController,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final report = await QuizPreflightChecker().check(quiz);
    if (!context.mounted) return;
    if (report.hasWarnings) {
      final shouldContinue = await showDialog<bool>(
        context: context,
        builder: (_) => QuizPreflightDialog(report: report),
      );
      if (shouldContinue != true || !context.mounted) return;
    }

    final preparedSession = await showDialog<GameSession>(
      context: context,
      builder: (context) => GameSetupDialog(quiz: quiz),
    );
    if (preparedSession == null || !context.mounted) return;

    await sessionRepo.clear();
    final result = await sessionRepo.create(preparedSession);
    result.fold(
      (_) {
        if (!context.mounted) return;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => GameControlScreen(
              repo: sessionRepo,
              autoStartProjector:
                  settingsController.settings.autoStartProjector,
              startSoundtrackMaxDurationSeconds:
                  settingsController.settings.startSoundtrackMaxDurationSeconds,
              questionSoundtrackMaxDurationSeconds: settingsController
                  .settings
                  .questionSoundtrackMaxDurationSeconds,
              endSoundtrackMaxDurationSeconds:
                  settingsController.settings.endSoundtrackMaxDurationSeconds,
              soundtrackFadeOutDurationSeconds:
                  settingsController.settings.soundtrackFadeOutDurationSeconds,
              presenterShortcutsJson:
                  settingsController.settings.presenterShortcutsJson,
              presentationMode: settingsController.settings.presentationMode,
            ),
          ),
        );
      },
      (error) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.gameStartError(error.toString())),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final repo = IsarQuizRepository(db: IsarDatabase.instance);
    final sessionRepo = IsarGameSessionRepository(db: IsarDatabase.instance);

    return Scaffold(
      appBar: titleBar(
        context: context,
        actions: [
          IconButton(
            onPressed: () {
              debugPrint("Go to quiz list screen");
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const QuizListScreen()),
              );
            },
            tooltip: l10n.quizList,
            icon: const Icon(Icons.quiz),
          ),
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const MusicSampleListScreen(),
                ),
              );
            },
            tooltip: l10n.musicSampleLibrary,
            icon: const Icon(Icons.graphic_eq),
          ),
          IconButton(
            onPressed: () {
              debugPrint("Go to topic list screen");
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const TopicListScreen(),
                ),
              );
            },
            tooltip: l10n.topicList,
            icon: const Icon(Icons.topic),
          ),
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      SettingsScreen(controller: settingsController),
                ),
              );
            },
            tooltip: l10n.settings,
            icon: const Icon(Icons.settings),
          ),
          const AboutAppButton(),
          IconButton(
            onPressed: () {
              debugPrint("Go to question list screen");
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const QuestionListScreen(),
                ),
              );
            },
            tooltip: l10n.questionList,
            icon: const Icon(Icons.question_answer),
          ),
        ],
      ),
      body: ModelCardList<Quiz>(
        repo: repo,
        searchText: (quiz) => '${quiz.title} ${quiz.description}',
        filters: [
          ModelCardListFilter(label: l10n.allItems, matches: (quiz, _) => true),
          ModelCardListFilter(
            label: l10n.possibleCopiesFilter,
            matches: (quiz, all) =>
                DuplicateDetector.quizzesWithSameTitle(quiz, all).isNotEmpty,
          ),
        ],
        cardFabric: (quiz) {
          return QuizCard.play(
            key: ValueKey(quiz.id),
            model: quiz,
            onPlay: (selectedQuiz) => _startQuiz(
              context,
              selectedQuiz,
              sessionRepo,
              settingsController,
            ),
          );
        },
      ),
    );
  }
}
