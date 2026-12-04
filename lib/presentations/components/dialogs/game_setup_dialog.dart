import 'package:flutter/material.dart';
import 'package:quiz_master/domain/models/game_session.dart';
import 'package:quiz_master/domain/models/quiz.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';

class GameSetupDialog extends StatefulWidget {
  final Quiz quiz;

  const GameSetupDialog({super.key, required this.quiz});

  @override
  State<GameSetupDialog> createState() => _GameSetupDialogState();
}

class _GameSetupDialogState extends State<GameSetupDialog> {
  final _formKey = GlobalKey<FormState>();

  // Контроллеры для стоимости вопросов
  final _easyPointsController = TextEditingController(text: "1");
  final _hardPointsController = TextEditingController(text: "2");

  late final List<TextEditingController> _teamControllers;
  bool _teamControllersInitialized = false;
  int _questionTimerDurationSeconds =
      GameSession.defaultQuestionTimerDurationSeconds;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_teamControllersInitialized) return;

    final l10n = AppLocalizations.of(context)!;
    _teamControllers = [
      TextEditingController(text: l10n.teamName(1)),
      TextEditingController(text: l10n.teamName(2)),
    ];
    _teamControllersInitialized = true;
  }

  @override
  void dispose() {
    _easyPointsController.dispose();
    _hardPointsController.dispose();
    for (var c in _teamControllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    return AlertDialog(
      title: Text(
        l10n.setupGameSession(widget.quiz.title),
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 450, maxHeight: 500),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Блок настройки очков
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _easyPointsController,
                        decoration: InputDecoration(
                          labelText: l10n.easyQuestionPoints,
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          final value = int.tryParse(v ?? '');
                          return value == null || value <= 0
                              ? l10n.enterPositiveNumber
                              : null;
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        controller: _hardPointsController,
                        decoration: InputDecoration(
                          labelText: l10n.hardQuestionPoints,
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          final value = int.tryParse(v ?? '');
                          return value == null || value <= 0
                              ? l10n.enterPositiveNumber
                              : null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<int>(
                  key: const ValueKey('questionTimerDurationDropdown'),
                  initialValue: _questionTimerDurationSeconds,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l10n.questionTimerDuration,
                    border: const OutlineInputBorder(),
                  ),
                  items: const [15, 30, 45, 60, 90, 120]
                      .map(
                        (seconds) => DropdownMenuItem(
                          value: seconds,
                          child: Text(
                            l10n.questionTimerDurationOption(seconds),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (seconds) {
                    if (seconds != null) {
                      setState(() => _questionTimerDurationSeconds = seconds);
                    }
                  },
                ),
                const SizedBox(height: 24),

                // Блок управления списком команд
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.teams,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          _teamControllers.add(
                            TextEditingController(
                              text: l10n.teamName(_teamControllers.length + 1),
                            ),
                          );
                        });
                      },
                      icon: const Icon(Icons.add),
                      label: Text(l10n.addTeam),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Динамический список полей ввода для команд
                ..._teamControllers.asMap().entries.map((entry) {
                  final index = entry.key;
                  final controller = entry.value;

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: controller,
                            decoration: InputDecoration(
                              labelText: l10n.teamNameLabel(index + 1),
                              border: const OutlineInputBorder(),
                            ),
                            validator: (v) => v == null || v.trim().isEmpty
                                ? l10n.teamNameRequired
                                : null,
                          ),
                        ),
                        // Разрешаем удалять команды, только если их больше двух
                        if (_teamControllers.length > 2)
                          IconButton(
                            icon: Icon(Icons.delete, color: colorScheme.error),
                            onPressed: () {
                              setState(() {
                                _teamControllers.removeAt(index);
                                controller.dispose();
                              });
                            },
                          ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        ElevatedButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;

            // Используем ваш новый нативный конструктор .start
            final session = GameSession.start(
              quiz: widget.quiz,
              scorePointsForEasy: int.parse(_easyPointsController.text),
              scorePointsForHard: int.parse(_hardPointsController.text),
              teamNames: _teamControllers.map((c) => c.text.trim()).toList(),
              questionTimerDurationSeconds: _questionTimerDurationSeconds,
            );

            // Закрываем диалог и возвращаем собранную сессию наHomeScreen
            Navigator.pop(context, session);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: colorScheme.primary,
            foregroundColor: colorScheme.onPrimary,
          ),
          child: Text(l10n.start),
        ),
      ],
    );
  }
}
