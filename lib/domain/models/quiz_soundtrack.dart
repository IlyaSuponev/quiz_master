class QuizSoundtrack {
  const QuizSoundtrack({required this.fileName, this.fileId, this.sourcePath});

  final String fileName;
  final String? fileId;
  final String? sourcePath;

  QuizSoundtrack copy({String? fileId, String? sourcePath}) => QuizSoundtrack(
    fileName: fileName,
    fileId: fileId ?? this.fileId,
    sourcePath: sourcePath ?? this.sourcePath,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QuizSoundtrack &&
          runtimeType == other.runtimeType &&
          fileName == other.fileName &&
          fileId == other.fileId &&
          sourcePath == other.sourcePath;

  @override
  int get hashCode => Object.hash(fileName, fileId, sourcePath);
}
