class MusicSample {
  const MusicSample({
    required this.id,
    required this.name,
    required this.fileName,
    required this.fileId,
    this.builtInKey,
  });

  final int id;
  final String name;
  final String fileName;
  final String fileId;
  final String? builtInKey;

  bool get isBuiltIn => builtInKey != null;
}
