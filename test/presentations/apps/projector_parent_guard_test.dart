import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/presentations/apps/projector_parent_guard.dart';

void main() {
  testWidgets('closes the projector when the parent connection ends', (
    tester,
  ) async {
    final parentDisconnected = StreamController<void>();
    addTearDown(parentDisconnected.close);
    var disconnected = false;

    await tester.pumpWidget(
      MaterialApp(
        home: ProjectorParentGuard(
          parentConnection: null,
          parentDisconnected: parentDisconnected.stream,
          onParentDisconnected: () => disconnected = true,
          child: const Text('Projector'),
        ),
      ),
    );

    parentDisconnected.add(null);
    await tester.pump();

    expect(disconnected, isTrue);
    expect(find.text('Projector'), findsOneWidget);
  });
}
