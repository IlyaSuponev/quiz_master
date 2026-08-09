import 'package:flutter/material.dart';
import 'package:quiz_master/data/database/isar_database.dart';
import 'package:quiz_master/presentations/apps/main_app.dart';
import 'package:quiz_master/presentations/apps/presentation_app.dart';

void main(List<String> args) async {
  // Гарантируем инициализацию нативного слоя перед стартом Isar
  WidgetsFlutterBinding.ensureInitialized();
  
  // Инициализируем синглтон Isar БД
  await IsarDatabase.instance.init();
  
  final bool isPresentationMode = args.contains('--second-window');

  runApp(
    isPresentationMode 
        ? PresentationApp() 
        : MainApp(),
  );
}

