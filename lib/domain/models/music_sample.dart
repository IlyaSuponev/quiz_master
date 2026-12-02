import 'package:quiz_master/domain/music/music_pattern_soundtrack.dart';

class MusicSample {
  const MusicSample({
    required this.id,
    required this.name,
    required this.fileName,
    required this.fileId,
    this.pattern,
    this.builtInKey,
  });

  final int id;
  final String name;
  final String fileName;
  final String? fileId;
  final MusicPatternSoundtrack? pattern;
  final String? builtInKey;

  bool get isBuiltIn => builtInKey != null;
  bool get isPattern => pattern != null;
  bool get isAudioSample => pattern == null && fileId != null;
}
