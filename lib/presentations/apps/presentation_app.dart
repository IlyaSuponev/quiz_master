import 'package:flutter/material.dart';
import 'package:quiz_master/data/database/isar_database.dart';
import 'package:quiz_master/data/repositories/isar_game_session_repository.dart';
import 'package:quiz_master/presentations/screens/presentation/presentation_screen.dart';

class PresentationApp extends StatelessWidget {
  const PresentationApp({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = IsarGameSessionRepository(db: IsarDatabase.instance);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: PresentationScreen(repo: repo),
    );
  }
}
