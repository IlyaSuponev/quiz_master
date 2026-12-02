import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/domain/music/music_pattern.dart';

void main() {
  group('MusicPatternParser', () {
    test('parses parallel lanes, aliases, tempo, bars, and strengths', () {
      final pattern = MusicPatternParser.parse('''
# One-bar drum loop
tempo 120
bars 1
K = kick
S = snare
H = closed_hat
---
K9 . . . S6 . . . K7 . . . S4 . . .
. . . . S8 . . . . . . . S5 . . .
H3 . H5 . H3 . H5 . H3 . H5 . H3 . H5 .
''');

      expect(pattern.tempo, 120);
      expect(pattern.bars, 1);
      expect(pattern.stepCount, 16);
      expect(pattern.sampleAliases, {
        'K': 'kick',
        'S': 'snare',
        'H': 'closed_hat',
      });
      expect(pattern.lanes, hasLength(3));
      expect(pattern.hits, hasLength(14));
      expect(
        pattern.hits
            .where((hit) => hit.lane == 0)
            .map((hit) => (hit.step, hit.sampleAlias, hit.strength))
            .toList(),
        [(0, 'K', 9), (4, 'S', 6), (8, 'K', 7), (12, 'S', 4)],
      );
      expect(
        pattern.hits
            .where((hit) => hit.step == 4)
            .map((hit) => hit.lane)
            .toList(),
        [0, 1, 2],
      );
    });

    test('rejects declarations without a separator and pattern rows', () {
      expect(
        () => MusicPatternParser.parse('''K = kick
KZ = low-kick'''),
        throwsA(isA<MusicPatternFormatException>()),
      );
    });

    test('accepts multi-character sample aliases', () {
      final pattern = MusicPatternParser.parse('''
tempo 120
bars 1
K = kick
KZ = low-kick
---
K9 . . . KZ7 . . . K9 . . . KZ1 . . .
''');

      expect(pattern.sampleAliases, {'K': 'kick', 'KZ': 'low-kick'});
      expect(
        pattern.hits.map((hit) => (hit.sampleAlias, hit.strength)).toList(),
        [('K', 9), ('KZ', 7), ('K', 9), ('KZ', 1)],
      );
    });

    test('parses a longer alias at lane end and supports compact lanes', () {
      final spaced = MusicPatternParser.parse('''
K=kick
KZ=kick-z
---
K8 . . . . . . . . . . . . . . KZ7
''');
      final compactCells = ['K8', ...List<String>.filled(14, '.'), 'KZ7'];
      final compact = MusicPatternParser.parse('''
K=kick
KZ=kick-z
---
${compactCells.join()}
''');

      expect(spaced.hits.map((hit) => (hit.step, hit.sampleAlias)), [
        (0, 'K'),
        (15, 'KZ'),
      ]);
      expect(compact.hits.map((hit) => (hit.step, hit.sampleAlias)), [
        (0, 'K'),
        (15, 'KZ'),
      ]);
      expect(compact.lanes.single, compactCells);
    });

    test('defaults tempo and bar count and accepts the strength range', () {
      final pattern = MusicPatternParser.parse('''
K = kick
---
K1 . . . . . . . . . . . . . . K9
''');

      expect(pattern.tempo, 120);
      expect(pattern.bars, 1);
      expect(pattern.hits.map((hit) => hit.strength), [1, 9]);
    });

    test('parses multiple bars and ignores blank lines and comments', () {
      final pattern = MusicPatternParser.parse('''
bars 2
K = kick
---
# two bars in one lane
${List.filled(31, '.').join(' ')} K1
''');

      expect(pattern.stepCount, 32);
      expect(pattern.hits.single.step, 31);
    });

    test('reports the lane line when step count does not match', () {
      expect(
        () => MusicPatternParser.parse('''
K = kick
---
K9 .
'''),
        throwsA(
          isA<MusicPatternFormatException>()
              .having((error) => error.line, 'line', 3)
              .having(
                (error) => error.message,
                'message',
                contains('exactly 16'),
              ),
        ),
      );
    });

    test('rejects unknown samples and malformed strengths with locations', () {
      expect(
        () => MusicPatternParser.parse('''
K = kick
---
X5 . . . . . . . . . . . . . . .
'''),
        throwsA(
          isA<MusicPatternFormatException>()
              .having((error) => error.line, 'line', 3)
              .having((error) => error.column, 'column', 1)
              .having(
                (error) => error.message,
                'message',
                contains('not been declared'),
              ),
        ),
      );
      expect(
        () => MusicPatternParser.parse('''
K = kick
---
K0 . . . . . . . . . . . . . . .
'''),
        throwsA(
          isA<MusicPatternFormatException>()
              .having((error) => error.line, 'line', 3)
              .having((error) => error.column, 'column', 1)
              .having(
                (error) => error.message,
                'message',
                contains('from 1 to 9'),
              ),
        ),
      );
    });

    test(
      'rejects duplicate declarations, invalid bounds, and excess lanes',
      () {
        expect(
          () => MusicPatternParser.parse('''
K = kick
K = snare
---
${List.filled(16, '.').join(' ')}
'''),
          throwsA(
            isA<MusicPatternFormatException>().having(
              (error) => error.message,
              'message',
              contains('more than once'),
            ),
          ),
        );
        expect(
          () => MusicPatternParser.parse('''
tempo 301
K = kick
---
${List.filled(16, '.').join(' ')}
'''),
          throwsA(
            isA<MusicPatternFormatException>().having(
              (error) => error.message,
              'message',
              contains('between 30 and 300'),
            ),
          ),
        );
        expect(
          () => MusicPatternParser.parse('''
K = kick
---
${List.filled(16, '.').join(' ')}
${List.filled(16, '.').join(' ')}
${List.filled(16, '.').join(' ')}
${List.filled(16, '.').join(' ')}
${List.filled(16, '.').join(' ')}
${List.filled(16, '.').join(' ')}
${List.filled(16, '.').join(' ')}
${List.filled(16, '.').join(' ')}
${List.filled(16, '.').join(' ')}
'''),
          throwsA(
            isA<MusicPatternFormatException>().having(
              (error) => error.message,
              'message',
              contains('at most 8 lanes'),
            ),
          ),
        );
      },
    );
  });
}
