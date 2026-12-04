class MusicPatternTemplatePreset {
  const MusicPatternTemplatePreset({
    required this.localizationKey,
    required this.source,
    required this.sampleBuiltInKeys,
  });

  final String localizationKey;
  final String source;
  final Map<String, String> sampleBuiltInKeys;

  static final presets = <MusicPatternTemplatePreset>[
    MusicPatternTemplatePreset(
      localizationKey: 'jazz',
      source: _pattern(
        tempo: 112,
        declarations: const [
          'K = kick',
          'S = snare',
          'H = closed_hat',
          'P = piano-c4',
        ],
        lanes: const [
          {0: 'K9', 6: 'K6', 8: 'K9', 14: 'K6'},
          {4: 'S7', 12: 'S8'},
          {
            0: 'H4',
            2: 'H4',
            4: 'H4',
            6: 'H4',
            8: 'H4',
            10: 'H4',
            12: 'H4',
            14: 'H4',
          },
          {0: 'P5', 7: 'P5', 10: 'P6', 14: 'P5'},
        ],
      ),
      sampleBuiltInKeys: const {
        'kick': 'kick',
        'snare': 'snare',
        'closed_hat': 'closed_hat',
        'piano-c4': 'piano_c4',
      },
    ),
    MusicPatternTemplatePreset(
      localizationKey: 'retro',
      source: _pattern(
        tempo: 118,
        declarations: const [
          'K = kick',
          'S = snare',
          'H = closed_hat',
          'B = synth-bass-c2',
        ],
        lanes: const [
          {0: 'K9', 4: 'K7', 8: 'K9', 12: 'K7'},
          {4: 'S8', 12: 'S8'},
          {
            0: 'H5',
            2: 'H5',
            4: 'H5',
            6: 'H5',
            8: 'H5',
            10: 'H5',
            12: 'H5',
            14: 'H5',
          },
          {0: 'B8', 3: 'B5', 6: 'B7', 8: 'B8', 11: 'B5', 14: 'B7'},
        ],
      ),
      sampleBuiltInKeys: const {
        'kick': 'kick',
        'snare': 'snare',
        'closed_hat': 'closed_hat',
        'synth-bass-c2': 'synth_bass_c2',
      },
    ),
    MusicPatternTemplatePreset(
      localizationKey: 'detective',
      source: _pattern(
        tempo: 82,
        declarations: const [
          'K = low-kick',
          'P = piano-c4',
          'T = trombone-g3',
          'M = marimba-c5',
        ],
        lanes: const [
          {0: 'K8', 8: 'K6'},
          {0: 'P6', 6: 'P4', 10: 'P5', 14: 'P3'},
          {4: 'T5', 12: 'T4'},
          {3: 'M5', 11: 'M4'},
        ],
      ),
      sampleBuiltInKeys: const {
        'low-kick': 'low_kick',
        'piano-c4': 'piano_c4',
        'trombone-g3': 'trombone_g3',
        'marimba-c5': 'marimba_c5',
      },
    ),
  ];

  static String _pattern({
    required int tempo,
    required List<String> declarations,
    required List<Map<int, String>> lanes,
  }) {
    final rows = [
      'tempo $tempo',
      'bars 1',
      ...declarations,
      '---',
      for (final hits in lanes)
        List.generate(16, (step) => hits[step] ?? '.').join(' '),
    ];
    return rows.join('\n');
  }
}
