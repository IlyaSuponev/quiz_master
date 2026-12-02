import 'package:quiz_master/domain/music/music_pattern_soundtrack.dart';

class QuizSoundtrack {
  const QuizSoundtrack({
    required this.fileName,
    this.fileId,
    this.sourcePath,
    this.pattern,
  });

  final String fileName;
  final String? fileId;
  final String? sourcePath;
  final MusicPatternSoundtrack? pattern;

  bool get isPattern => pattern != null;

  QuizSoundtrack copy({
    String? fileId,
    String? sourcePath,
    MusicPatternSoundtrack? pattern,
    bool clearPattern = false,
  }) => QuizSoundtrack(
    fileName: fileName,
    fileId: fileId ?? this.fileId,
    sourcePath: sourcePath ?? this.sourcePath,
    pattern: clearPattern ? null : pattern ?? this.pattern,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QuizSoundtrack &&
          runtimeType == other.runtimeType &&
          fileName == other.fileName &&
          fileId == other.fileId &&
          sourcePath == other.sourcePath &&
          pattern == other.pattern;

  @override
  int get hashCode => Object.hash(fileName, fileId, sourcePath, pattern);
}
