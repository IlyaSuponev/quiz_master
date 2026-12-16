class MusicSample {
  const MusicSample({
    required this.id,
    required this.name,
    required this.fileName,
    required this.fileId,
  });

  final int id;
  final String name;
  final String fileName;
  final String? fileId;
  bool get isAudioSample => fileId != null;
}
