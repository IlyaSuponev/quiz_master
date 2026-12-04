import 'dart:async';

import 'package:flutter/material.dart';

class QuestionCountdownDisplay extends StatefulWidget {
  const QuestionCountdownDisplay({
    super.key,
    required this.remainingMilliseconds,
    required this.deadlineEpochMilliseconds,
    required this.isRunning,
    this.style,
  });

  final int remainingMilliseconds;
  final int? deadlineEpochMilliseconds;
  final bool isRunning;
  final TextStyle? style;

  @override
  State<QuestionCountdownDisplay> createState() =>
      _QuestionCountdownDisplayState();
}

class _QuestionCountdownDisplayState extends State<QuestionCountdownDisplay> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _updateTicker();
  }

  @override
  void didUpdateWidget(covariant QuestionCountdownDisplay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isRunning != widget.isRunning ||
        oldWidget.deadlineEpochMilliseconds !=
            widget.deadlineEpochMilliseconds) {
      _updateTicker();
    }
  }

  void _updateTicker() {
    _ticker?.cancel();
    final deadline = widget.deadlineEpochMilliseconds;
    if (!widget.isRunning || deadline == null) return;
    _ticker = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (DateTime.now().millisecondsSinceEpoch >= deadline) {
        timer.cancel();
        _ticker = null;
      }
      setState(() {});
    });
  }

  int get _remainingMilliseconds {
    final deadline = widget.deadlineEpochMilliseconds;
    if (!widget.isRunning || deadline == null) {
      return widget.remainingMilliseconds.clamp(0, 1 << 31).toInt();
    }
    return (deadline - DateTime.now().millisecondsSinceEpoch)
        .clamp(0, 1 << 31)
        .toInt();
  }

  String get _formattedTime {
    final totalSeconds = (_remainingMilliseconds / 1000).ceil();
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      Text(_formattedTime, style: widget.style);
}
