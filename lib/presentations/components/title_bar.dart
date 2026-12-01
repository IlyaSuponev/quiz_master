import 'package:flutter/material.dart';

AppBar titleBar({
  required BuildContext context,
  Key? key,
  String? subtitle,
  List<Widget>? actions,
}) => AppBar(
  key: key,
  title: Text(subtitle == null ? "QuizMaster" : "QuizMaster - $subtitle"),
  actions: actions,
  backgroundColor: Theme.of(context).colorScheme.primaryContainer,
  foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
);
