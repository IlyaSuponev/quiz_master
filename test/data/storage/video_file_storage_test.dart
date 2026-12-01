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

  test('imports, resolves, and deletes a managed audio file', () async {
    final tempDirectory = await Directory.systemTemp.createTemp('quiz-audio-');
    addTearDown(() => tempDirectory.delete(recursive: true));

    final source = File(
      '${tempDirectory.path}${Platform.pathSeparator}song.mp3',
    );
    final bytes = [7, 8, 9, 10, 255];
    await source.writeAsBytes(bytes);
    final storage = VideoFileStorage(
      supportDirectoryProvider: () async => tempDirectory,
    );

    final fileId = await storage.importAudio(
      sourcePath: source.path,
      fileName: 'song.mp3',
    );
    final storedPath = await storage.resolveAudio(fileId);

    expect(fileId, endsWith('.mp3'));
    expect(await File(storedPath).readAsBytes(), bytes);
    expect(storedPath, isNot(source.path));

    await storage.deleteAudio(fileId);
    expect(
      () => storage.resolveAudio(fileId),
      throwsA(isA<FileSystemException>()),
    );
  });

  test('rejects unsupported audio file extensions', () async {
    final tempDirectory = await Directory.systemTemp.createTemp('quiz-audio-');
    addTearDown(() => tempDirectory.delete(recursive: true));
    final source = File(
      '${tempDirectory.path}${Platform.pathSeparator}file.txt',
    );
    await source.writeAsString('not audio');
    final storage = VideoFileStorage(
      supportDirectoryProvider: () async => tempDirectory,
    );

    await expectLater(
      storage.importAudio(sourcePath: source.path, fileName: 'file.txt'),
      throwsFormatException,
    );
  });

  test('migrates videos from the previous Linux application data directory', () async {
    final root = await Directory.systemTemp.createTemp('quiz-media-migration-');
    addTearDown(() => root.delete(recursive: true));
    final legacyMediaDirectory = Directory(
      '${root.path}/com.example.quiz_master/quiz_master/media',
    );
    await legacyMediaDirectory.create(recursive: true);
    const fileId = 'b1f2a908-f3d4-47e8-ae8c-e6f2b9629d45.mp4';
    final bytes = [4, 5, 6, 7];
    final legacyFile = File('${legacyMediaDirectory.path}/$fileId');
    await legacyFile.writeAsBytes(bytes);

    final storage = VideoFileStorage(
      supportDirectoryProvider: () async => Directory('${root.path}/current'),
      legacyMediaDirectoryProvider: () async => legacyMediaDirectory.path,
    );

    final migratedPath = await storage.resolveVideo(fileId);
    expect(await File(migratedPath).readAsBytes(), bytes);
    expect(await legacyFile.exists(), isFalse);

    // Resolving an already migrated ID also cleans up any leftover legacy copy.
    await legacyFile.writeAsBytes(bytes);
    expect(await storage.resolveVideo(fileId), migratedPath);
    expect(await legacyFile.exists(), isFalse);

    await storage.deleteVideo(fileId);
    expect(await File(migratedPath).exists(), isFalse);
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
