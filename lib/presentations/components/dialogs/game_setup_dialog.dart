import 'package:flutter/material.dart';
import 'package:quiz_master/domain/models/game_session.dart';
import 'package:quiz_master/domain/models/quiz.dart';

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
  
  // Список контроллеров для имен команд (изначально 2 команды)
  final List<TextEditingController> _teamControllers = [
    TextEditingController(text: _teamName(1)),
    TextEditingController(text: _teamName(2)),
  ];

  static String _teamName(int idx) => "Team $idx";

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
    return AlertDialog(
      title: Text(
        "Setup game session: ${widget.quiz.title}",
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
                        decoration: const InputDecoration(
                          labelText: "Easy question score points",
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (v) => v == null || int.tryParse(v) == null ? "Enter number more than zero" : null,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        controller: _hardPointsController,
                        decoration: const InputDecoration(
                          labelText: "Hard question score points",
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (v) => v == null || int.tryParse(v) == null ? "Enter number more than zero" : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                
                // Блок управления списком команд
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Teams:", 
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          _teamControllers.add(
                            TextEditingController(text: _teamName(_teamControllers.length + 1)),
                          );
                        });
                      },
                      icon: const Icon(Icons.add),
                      label: const Text("Add team"),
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
                              labelText: "Name of team ${index + 1}",
                              border: const OutlineInputBorder(),
                            ),
                            validator: (v) => v == null || v.trim().isEmpty ? "Name can't be empty" : null,
                          ),
                        ),
                        // Разрешаем удалять команды, только если их больше двух
                        if (_teamControllers.length > 2)
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.redAccent),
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
          child: const Text("Cancel"),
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
            );

            // Закрываем диалог и возвращаем собранную сессию наHomeScreen
            Navigator.pop(context, session);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.teal,
            foregroundColor: Colors.white,
          ),
          child: const Text("Start"),
        ),
      ],
    );
  }
}
