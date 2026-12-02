/// Parsed, validated representation of the QuizMaster music-pattern notation.
///
/// A bar contains 16 sixteenth-note steps. Each pattern row is one parallel
/// lane; a hit's [step] is shared across every lane.
class MusicPattern {
  const MusicPattern({
    required this.tempo,
    required this.bars,
    required this.sampleAliases,
    required this.lanes,
    required this.hits,
  });

  final int tempo;
  final int bars;
  final Map<String, String> sampleAliases;
  final List<List<String?>> lanes;
  final List<MusicPatternHit> hits;

  int get stepsPerBar => 16;
  int get stepCount => bars * stepsPerBar;
}

/// A single sample trigger in a parsed pattern.
class MusicPatternHit {
  const MusicPatternHit({
    required this.step,
    required this.lane,
    required this.sampleAlias,
    required this.strength,
  });

  /// Zero-based position in the complete pattern.
  final int step;

  /// Zero-based parallel lane (pattern row).
  final int lane;

  /// Sample alias resolved through [MusicPattern.sampleAliases].
  final String sampleAlias;

  /// User-facing strength in the inclusive range 1–9.
  final int strength;
}

/// A syntax or validation error, including its source location when available.
class MusicPatternFormatException implements Exception {
  const MusicPatternFormatException(this.message, {this.line, this.column});

  final String message;
  final int? line;
  final int? column;

  @override
  String toString() {
    final location = line == null
        ? ''
        : ' at line $line${column == null ? '' : ', column $column'}';
    return 'MusicPatternFormatException$location: $message';
  }
}

/// Parses the intentionally small, non-executable pattern language.
///
/// Example:
/// ```text
/// tempo 120
/// bars 1
/// K = kick
/// S = snare
/// ---
/// K9 . . . S6 . . . K7 . . . S4 . . .
/// ```
class MusicPatternParser {
  const MusicPatternParser._();

  static const int minTempo = 30;
  static const int maxTempo = 300;
  static const int minBars = 1;
  static const int maxBars = 8;
  static const int stepsPerBar = 16;
  static const int maxLanes = 8;

  static final RegExp _tempoCommand = RegExp(r'^tempo\s+(\d+)$');
  static final RegExp _barsCommand = RegExp(r'^bars\s+(\d+)$');
  static final RegExp _aliasDeclaration = RegExp(
    r'^([A-Z][A-Z0-9_]{0,7})\s*=\s*([A-Za-z][A-Za-z0-9_-]*)$',
  );
  static final RegExp _hit = RegExp(r'^([A-Z][A-Z0-9_]{0,7})([1-9])$');

  static MusicPattern parse(String source) {
    final lines = source.split('\n');
    final aliases = <String, String>{};
    final lanes = <List<String?>>[];
    int? tempo;
    int? bars;
    int? separatorLine;
    var inPattern = false;

    for (var index = 0; index < lines.length; index++) {
      final lineNumber = index + 1;
      final trimmed = lines[index].trim();
      if (trimmed.isEmpty || trimmed.startsWith('#')) continue;

      if (!inPattern) {
        if (trimmed == '---') {
          inPattern = true;
          separatorLine = lineNumber;
          continue;
        }

        final tempoMatch = _tempoCommand.firstMatch(trimmed);
        if (tempoMatch != null) {
          if (tempo != null) {
            throw MusicPatternFormatException(
              'Tempo is declared more than once.',
              line: lineNumber,
            );
          }
          tempo = int.parse(tempoMatch.group(1)!);
          if (tempo < minTempo || tempo > maxTempo) {
            throw MusicPatternFormatException(
              'Tempo must be between $minTempo and $maxTempo BPM.',
              line: lineNumber,
            );
          }
          continue;
        }

        final barsMatch = _barsCommand.firstMatch(trimmed);
        if (barsMatch != null) {
          if (bars != null) {
            throw MusicPatternFormatException(
              'Bar count is declared more than once.',
              line: lineNumber,
            );
          }
          bars = int.parse(barsMatch.group(1)!);
          if (bars < minBars || bars > maxBars) {
            throw MusicPatternFormatException(
              'Bars must be between $minBars and $maxBars.',
              line: lineNumber,
            );
          }
          continue;
        }

        final aliasMatch = _aliasDeclaration.firstMatch(trimmed);
        if (aliasMatch != null) {
          final alias = aliasMatch.group(1)!;
          if (aliases.containsKey(alias)) {
            throw MusicPatternFormatException(
              'Sample symbol "$alias" is declared more than once.',
              line: lineNumber,
            );
          }
          aliases[alias] = aliasMatch.group(2)!;
          continue;
        }

        throw MusicPatternFormatException(
          'Expected tempo, bars, a sample declaration, or --- .',
          line: lineNumber,
        );
      }

      if (trimmed == '---') {
        throw MusicPatternFormatException(
          'The --- separator may only appear once.',
          line: lineNumber,
        );
      }
      final cells = trimmed.split(RegExp(r'\s+'));
      if (lanes.length >= maxLanes) {
        throw MusicPatternFormatException(
          'A pattern may contain at most $maxLanes lanes.',
          line: lineNumber,
        );
      }
      lanes.add(cells);
    }

    if (!inPattern) {
      throw const MusicPatternFormatException(
        'Pattern is missing the --- separator.',
      );
    }
    if (aliases.isEmpty) {
      throw MusicPatternFormatException(
        'Declare at least one sample before the separator.',
        line: separatorLine,
      );
    }
    if (lanes.isEmpty) {
      throw MusicPatternFormatException(
        'Add at least one pattern lane after the separator.',
        line: separatorLine,
      );
    }

    final resolvedTempo = tempo ?? 120;
    final resolvedBars = bars ?? 1;
    final expectedSteps = resolvedBars * stepsPerBar;
    final hits = <MusicPatternHit>[];
    for (var laneIndex = 0; laneIndex < lanes.length; laneIndex++) {
      final lane = lanes[laneIndex];
      final sourceLine = _laneSourceLine(lines, separatorLine!, laneIndex);
      if (lane.length != expectedSteps) {
        throw MusicPatternFormatException(
          'Each lane must contain exactly $expectedSteps steps '
          '($resolvedBars bar${resolvedBars == 1 ? '' : 's'} × '
          '$stepsPerBar steps). This lane has ${lane.length}.',
          line: sourceLine,
        );
      }
      for (var step = 0; step < lane.length; step++) {
        final cell = lane[step]!;
        if (cell == '.') continue;
        final match = _hit.firstMatch(cell);
        if (match == null) {
          throw MusicPatternFormatException(
            'Expected . for silence or a sample symbol followed by a strength '
            'from 1 to 9 (for example K7).',
            line: sourceLine,
            column: _cellColumn(lines, sourceLine, step),
          );
        }
        final alias = match.group(1)!;
        if (!aliases.containsKey(alias)) {
          throw MusicPatternFormatException(
            'Sample symbol "$alias" has not been declared.',
            line: sourceLine,
            column: _cellColumn(lines, sourceLine, step),
          );
        }
        hits.add(
          MusicPatternHit(
            step: step,
            lane: laneIndex,
            sampleAlias: alias,
            strength: int.parse(match.group(2)!),
          ),
        );
      }
    }

    return MusicPattern(
      tempo: resolvedTempo,
      bars: resolvedBars,
      sampleAliases: Map.unmodifiable(aliases),
      lanes: List.unmodifiable(
        lanes.map((lane) => List<String?>.unmodifiable(lane)),
      ),
      hits: List.unmodifiable(hits),
    );
  }

  static int _laneSourceLine(List<String> lines, int separatorLine, int lane) {
    var found = 0;
    for (var index = separatorLine; index < lines.length; index++) {
      final trimmed = lines[index].trim();
      if (trimmed.isEmpty || trimmed.startsWith('#')) continue;
      if (found == lane) return index + 1;
      found++;
    }
    return lines.length;
  }

  static int _cellColumn(List<String> lines, int line, int cellIndex) {
    final source = lines[line - 1];
    final cells = RegExp(r'\S+').allMatches(source).toList();
    return cellIndex < cells.length ? cells[cellIndex].start + 1 : 1;
  }
}
