import 'package:quiz_master/domain/music/music_pattern.dart';

/// A sample audio asset used by one custom pattern.
class MusicPatternSample {
  const MusicPatternSample({
    required this.fileName,
    this.fileId,
    this.sourcePath,
  });

  final String fileName;
  final String? fileId;
  final String? sourcePath;

  MusicPatternSample copy({String? fileId, String? sourcePath}) =>
      MusicPatternSample(
        fileName: fileName,
        fileId: fileId ?? this.fileId,
        sourcePath: sourcePath ?? this.sourcePath,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MusicPatternSample &&
          fileName == other.fileName &&
          fileId == other.fileId &&
          sourcePath == other.sourcePath;

  @override
  int get hashCode => Object.hash(fileName, fileId, sourcePath);
}

/// Pattern source together with local/imported audio for declared samples.
class MusicPatternSoundtrack {
  MusicPatternSoundtrack({
    required this.source,
    required Map<String, MusicPatternSample> samples,
  }) : samples = Map.unmodifiable(samples);

  final String source;
  final Map<String, MusicPatternSample> samples;

  /// Parses the pattern and ensures every referenced sample has an asset.
  MusicPattern get validatedPattern {
    final pattern = MusicPatternParser.parse(source);
    for (final sampleName in pattern.sampleAliases.values.toSet()) {
      final sample = samples[sampleName];
      if (sample == null) {
        throw MusicPatternFormatException(
          'No audio sample is selected for "$sampleName".',
        );
      }
      if (sample.fileId == null && sample.sourcePath == null) {
        throw MusicPatternFormatException(
          'The audio sample "${sample.fileName}" has no file.',
        );
      }
    }
    return pattern;
  }

  MusicPatternSoundtrack copy({
    String? source,
    Map<String, MusicPatternSample>? samples,
  }) => MusicPatternSoundtrack(
    source: source ?? this.source,
    samples: samples ?? this.samples,
  );

  Map<String, Object?> toJson() => {
    'source': source,
    'samples': {
      for (final entry in samples.entries)
        entry.key: {
          'fileName': entry.value.fileName,
          'fileId': entry.value.fileId,
        },
    },
  };

  factory MusicPatternSoundtrack.fromJson(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Pattern soundtrack must be an object.');
    }
    final source = value['source'];
    final rawSamples = value['samples'];
    if (source is! String || rawSamples is! Map<String, dynamic>) {
      throw const FormatException('Pattern soundtrack data is invalid.');
    }
    final samples = <String, MusicPatternSample>{};
    for (final entry in rawSamples.entries) {
      final sample = entry.value;
      if (sample is! Map<String, dynamic> || sample['fileName'] is! String) {
        throw const FormatException('Pattern sample data is invalid.');
      }
      final fileId = sample['fileId'];
      if (fileId != null && fileId is! String) {
        throw const FormatException('Pattern sample file ID is invalid.');
      }
      samples[entry.key] = MusicPatternSample(
        fileName: sample['fileName'] as String,
        fileId: fileId as String?,
      );
    }
    return MusicPatternSoundtrack(source: source, samples: samples);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MusicPatternSoundtrack &&
          source == other.source &&
          _mapEquals(samples, other.samples);

  @override
  int get hashCode =>
      Object.hash(source, Object.hashAllUnordered(samples.entries));

  static bool _mapEquals<K, V>(Map<K, V> a, Map<K, V> b) {
    if (a.length != b.length) return false;
    for (final entry in a.entries) {
      if (b[entry.key] != entry.value) return false;
    }
    return true;
  }
}
