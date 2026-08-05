import 'package:flutter/material.dart';
import 'package:quiz_master/data/database/isar_database.dart';
import 'package:quiz_master/presentations/apps/main_app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Widget app = MainApp();
  try {
    await IsarDatabase.instance.init();
  } catch (ex) {
    // TODO: Switch to other error widget
    app = ErrorWidget(ex);
  }
  runApp(app);
}

