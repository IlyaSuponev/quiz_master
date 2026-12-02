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
  static final RegExp _whitespace = RegExp(r'\s');
  static final RegExp _strengthCharacter = RegExp(r'[1-9]');
  static final RegExp _tokenBoundary = RegExp(r'[\s.]');

  static MusicPattern parse(String source) {
    final lines = source.split('\n');
    final aliases = <String, String>{};
    final lanes = <List<String?>>[];
    final laneColumns = <List<int>>[];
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
      final sourceLine = lines[index];
      final leadingWhitespace =
          sourceLine.length - sourceLine.trimLeft().length;
      final (cells, columns) = _tokenizeLane(
        trimmed,
        aliases.keys,
        leadingWhitespace,
      );
      if (lanes.length >= maxLanes) {
        throw MusicPatternFormatException(
          'A pattern may contain at most $maxLanes lanes.',
          line: lineNumber,
        );
      }
      lanes.add(cells);
      laneColumns.add(columns);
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
            column: laneColumns[laneIndex][step],
          );
        }
        final alias = match.group(1)!;
        if (!aliases.containsKey(alias)) {
          throw MusicPatternFormatException(
            'Sample symbol "$alias" has not been declared.',
            line: sourceLine,
            column: laneColumns[laneIndex][step],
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

  static (List<String>, List<int>) _tokenizeLane(
    String source,
    Iterable<String> declaredAliases,
    int leadingWhitespace,
  ) {
    final aliases = declaredAliases.toList()
      ..sort((a, b) => b.length.compareTo(a.length));
    final cells = <String>[];
    final columns = <int>[];
    var offset = 0;

    while (offset < source.length) {
      if (_whitespace.hasMatch(source[offset])) {
        offset++;
        continue;
      }

      final start = offset;
      if (source[offset] == '.') {
        cells.add('.');
        columns.add(leadingWhitespace + start + 1);
        offset++;
        continue;
      }

      String? matchedCell;
      for (final alias in aliases) {
        if (!source.startsWith(alias, offset)) continue;
        final strengthIndex = offset + alias.length;
        if (strengthIndex < source.length &&
            _strengthCharacter.hasMatch(source[strengthIndex])) {
          matchedCell = source.substring(offset, strengthIndex + 1);
          offset = strengthIndex + 1;
          break;
        }
      }
      if (matchedCell == null) {
        while (offset < source.length &&
            !_tokenBoundary.hasMatch(source[offset])) {
          offset++;
        }
        if (offset == start) offset++;
        matchedCell = source.substring(start, offset);
      }
      cells.add(matchedCell);
      columns.add(leadingWhitespace + start + 1);
    }

    return (cells, columns);
  }
}
