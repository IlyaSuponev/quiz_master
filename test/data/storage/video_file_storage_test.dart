import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/data/storage/video_file_storage.dart';

void main() {
  test('imports, resolves, and deletes a managed video file', () async {
    final tempDirectory = await Directory.systemTemp.createTemp('quiz-media-');
    addTearDown(() => tempDirectory.delete(recursive: true));

    final source = File(
      '${tempDirectory.path}${Platform.pathSeparator}source.mp4',
    );
    final bytes = [0, 1, 2, 3, 255];
    await source.writeAsBytes(bytes);
    final storage = VideoFileStorage(
      supportDirectoryProvider: () async => tempDirectory,
    );

    final fileId = await storage.importVideo(
      sourcePath: source.path,
      fileName: 'original.mp4',
    );
    final storedPath = await storage.resolveVideo(fileId);

    expect(fileId, endsWith('.mp4'));
    expect(await File(storedPath).readAsBytes(), bytes);
    expect(storedPath, isNot(source.path));

    await storage.deleteVideo(fileId);
    expect(
      () => storage.resolveVideo(fileId),
      throwsA(isA<FileSystemException>()),
    );
  });

  test('rejects unsupported video file extensions', () async {
    final tempDirectory = await Directory.systemTemp.createTemp('quiz-media-');
    addTearDown(() => tempDirectory.delete(recursive: true));
    final source = File(
      '${tempDirectory.path}${Platform.pathSeparator}file.txt',
    );
    await source.writeAsString('not a video');
    final storage = VideoFileStorage(
      supportDirectoryProvider: () async => tempDirectory,
    );

    await expectLater(
      storage.importVideo(sourcePath: source.path, fileName: 'file.txt'),
      throwsFormatException,
    );
  });
}
