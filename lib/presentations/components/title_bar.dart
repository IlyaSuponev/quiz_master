import 'package:flutter/material.dart';

AppBar titleBar({
  required BuildContext context,
  Key? key,
  List<Widget>? actions
}) => AppBar(
  key: key,
  title: const Text("QuizMaster"),
  actions: actions,
  backgroundColor: Theme.of(context).secondaryHeaderColor,
);