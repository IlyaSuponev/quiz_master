import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/domain/music/music_pattern.dart';
import 'package:quiz_master/domain/music/music_pattern_template.dart';

void main() {
  test(
    'all built-in presets are valid one-bar patterns with resolved samples',
    () {
      for (final preset in MusicPatternTemplatePreset.presets) {
        final pattern = MusicPatternParser.parse(preset.source);
        expect(pattern.bars, 1, reason: preset.localizationKey);
        expect(pattern.stepCount, 16, reason: preset.localizationKey);
        expect(
          pattern.sampleAliases.values.toSet(),
          preset.sampleBuiltInKeys.keys.toSet(),
          reason: preset.localizationKey,
        );
        expect(pattern.hits, isNotEmpty, reason: preset.localizationKey);
      }
    },
  );
}
