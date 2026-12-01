import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';

/// Closes the projector process when the controlling application disconnects.
class ProjectorParentGuard extends StatefulWidget {
  const ProjectorParentGuard({
    super.key,
    required this.parentConnection,
    required this.child,
    this.onParentDisconnected,
    this.parentDisconnected,
  });

  final Socket? parentConnection;
  final Widget child;
  final VoidCallback? onParentDisconnected;
  final Stream<void>? parentDisconnected;

  @override
  State<ProjectorParentGuard> createState() => _ProjectorParentGuardState();
}

class _ProjectorParentGuardState extends State<ProjectorParentGuard> {
  StreamSubscription<List<int>>? _connectionSubscription;
  StreamSubscription<void>? _disconnectionSubscription;
  bool _hasDisconnected = false;

  @override
  void initState() {
    super.initState();
    final disconnectionSignal = widget.parentDisconnected;
    if (disconnectionSignal != null) {
      _disconnectionSubscription = disconnectionSignal.listen(
        (_) => _handleParentDisconnect(),
        onDone: _handleParentDisconnect,
        onError: (Object _) => _handleParentDisconnect(),
      );
    } else {
      final connection = widget.parentConnection;
      if (connection != null) {
        _connectionSubscription = connection.listen(
          (_) {},
          onDone: _handleParentDisconnect,
          onError: (Object _) => _handleParentDisconnect(),
        );
      }
    }
  }

  void _handleParentDisconnect() {
    if (_hasDisconnected) return;
    _hasDisconnected = true;
    final callback = widget.onParentDisconnected;
    if (callback != null) {
      callback();
    } else {
      exit(0);
    }
  }

  @override
  void dispose() {
    _connectionSubscription?.cancel();
    _disconnectionSubscription?.cancel();
    widget.parentConnection?.destroy();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
