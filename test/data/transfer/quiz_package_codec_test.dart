import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/data/storage/video_file_storage.dart';
import 'package:quiz_master/data/transfer/quiz_package_codec.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/domain/models/quiz.dart';
import 'package:quiz_master/domain/models/quiz_soundtrack.dart';
import 'package:quiz_master/domain/models/topic.dart';
import 'package:quiz_master/domain/music/music_pattern_soundtrack.dart';

void main() {
  late Directory testDirectory;
  late File videoFile;
  late File audioFile;
  late QuizPackageCodec codec;

  setUp(() async {
    testDirectory = await Directory.systemTemp.createTemp(
      'quizmaster-codec-test-',
    );
    videoFile = File('${testDirectory.path}/clip.mp4');
    await videoFile.writeAsBytes([1, 2, 3, 4, 5]);
    audioFile = File('${testDirectory.path}/song.mp3');
    await audioFile.writeAsBytes([9, 8, 7, 6, 5]);
    final storage = VideoFileStorage(
      supportDirectoryProvider: () async => testDirectory,
    );
    codec = QuizPackageCodec(videoStorage: storage);
  });

  tearDown(() async {
    if (await testDirectory.exists()) {
      await testDirectory.delete(recursive: true);
    }
  });

  test(
    'round-trips multiple quizzes including image, video, and audio media',
    () async {
      final quizzes = [
        Quiz(
          id: 10,
          title: 'Science',
          description: 'Quiz description',
          startSoundtrack: QuizSoundtrack(
            fileName: 'song.mp3',
            sourcePath: audioFile.path,
          ),
          questionSoundtrack: QuizSoundtrack(
            fileName: 'song.mp3',
            sourcePath: audioFile.path,
          ),
          winnerSoundtrack: QuizSoundtrack(
            fileName: 'song.mp3',
            sourcePath: audioFile.path,
          ),
          drawSoundtrack: QuizSoundtrack(
            fileName: 'song.mp3',
            sourcePath: audioFile.path,
          ),
          backgroundSoundtrack: QuizSoundtrack(
            fileName: 'song.mp3',
            sourcePath: audioFile.path,
          ),
          backgroundMusicVolumePercent: 37,
          topics: {
            Topic(
              id: 20,
              title: 'Space',
              description: 'Planets',
              easyQuestion: Question(
                id: 30,
                text: 'Image question',
                answer: 'Answer 1',
                media: QuestionMedia.image(
                  fileName: 'diagram.png',
                  bytes: Uint8List.fromList([0, 10, 20, 255]),
                ),
              ),
              hardQuestion: Question(
                id: 31,
                text: 'Video question',
                answer: 'Answer 2',
                media: QuestionMedia.videoSource(
                  fileName: 'clip.mp4',
                  sourcePath: videoFile.path,
                ),
              ),
            ),
          },
        ),
        Quiz(
          title: 'Second quiz',
          description: 'Another description',
          topics: {
            Topic(
              title: 'Music',
              easyQuestion: Question(text: 'Song', answer: 'Artist'),
              hardQuestion: Question(
                text: 'Audio question',
                answer: 'Track',
                media: QuestionMedia.audioSource(
                  fileName: 'song.mp3',
                  sourcePath: audioFile.path,
                ),
              ),
            ),
          },
        ),
      ];

      final packageBytes = await codec.encode(quizzes);
      final decoded = await codec.decode(packageBytes);
      addTearDown(decoded.dispose);

      expect(decoded.quizzes, hasLength(2));
      final decodedQuiz = decoded.quizzes.first;
      expect(decodedQuiz.title, 'Science');
      expect(decodedQuiz.startSoundtrack?.fileName, 'song.mp3');
      expect(
        await File(decodedQuiz.startSoundtrack!.sourcePath!).readAsBytes(),
        [9, 8, 7, 6, 5],
      );
      expect(decodedQuiz.questionSoundtrack?.fileName, 'song.mp3');
      expect(decodedQuiz.winnerSoundtrack?.fileName, 'song.mp3');
      expect(
        await File(decodedQuiz.winnerSoundtrack!.sourcePath!).readAsBytes(),
        [9, 8, 7, 6, 5],
      );
      expect(decodedQuiz.drawSoundtrack?.fileName, 'song.mp3');
      expect(
        await File(decodedQuiz.drawSoundtrack!.sourcePath!).readAsBytes(),
        [9, 8, 7, 6, 5],
      );
      expect(decodedQuiz.backgroundMusicVolumePercent, 37);
      expect(decodedQuiz.backgroundSoundtrack?.fileName, 'song.mp3');
      expect(
        await File(decodedQuiz.backgroundSoundtrack!.sourcePath!).readAsBytes(),
        [9, 8, 7, 6, 5],
      );
      final decodedTopic = decodedQuiz.topics.single;
      expect(decodedTopic.title, 'Space');
      expect(decodedTopic.easyQuestion.media?.imageBytes, [0, 10, 20, 255]);
      final video = decodedTopic.hardQuestion.media!;
      expect(video.type, QuestionMediaType.video);
      expect(await File(video.sourcePath!).readAsBytes(), [1, 2, 3, 4, 5]);

      final decodedAudio = decoded.quizzes[1].topics.single.hardQuestion.media!;
      expect(decodedAudio.type, QuestionMediaType.audio);
      expect(await File(decodedAudio.sourcePath!).readAsBytes(), [
        9,
        8,
        7,
        6,
        5,
      ]);
    },
  );

  test('omits a missing video only when explicitly requested', () async {
    final quiz = Quiz(
      title: 'Missing video',
      topics: {
        Topic(
          title: 'Topic',
          easyQuestion: Question(
            text: 'Question with missing video',
            answer: 'Answer',
            media: QuestionMedia.videoSource(
              fileName: 'missing.mp4',
              sourcePath: '${testDirectory.path}/missing.mp4',
            ),
          ),
          hardQuestion: Question(text: 'Hard', answer: 'Answer'),
        ),
      },
    );

    final bytes = await codec.encode(
      [quiz],
      omittedMediaReferences: {'${testDirectory.path}/missing.mp4'},
    );
    final decoded = await codec.decode(bytes);
    addTearDown(decoded.dispose);

    expect(decoded.quizzes.single.topics.single.easyQuestion.media, isNull);
  });

  test('rejects media extensions that cannot be imported', () async {
    final quiz = Quiz(
      title: 'Invalid media',
      topics: {
        Topic(
          title: 'Topic',
          easyQuestion: Question(
            text: 'Question',
            answer: 'Answer',
            media: QuestionMedia.image(
              fileName: 'attachment.bin',
              bytes: Uint8List.fromList([1, 2, 3]),
            ),
          ),
          hardQuestion: Question(text: 'Hard', answer: 'Answer'),
        ),
      },
    );

    await expectLater(codec.encode([quiz]), throwsFormatException);
  });

  test('round-trips a custom pattern and its sample assets', () async {
    final patternSource = '''
tempo 120
bars 1
K = kick
---
K9 . . . K4 . . . K7 . . . K1 . . .
''';
    final quiz = Quiz.empty(
      title: 'Pattern quiz',
      startSoundtrack: QuizSoundtrack(
        fileName: 'Drum pattern',
        pattern: MusicPatternSoundtrack(
          source: patternSource,
          samples: {
            'kick': MusicPatternSample(
              fileName: 'song.mp3',
              sourcePath: audioFile.path,
            ),
          },
        ),
      ),
    );

    final packageBytes = await codec.encode([quiz]);
    final decoded = await codec.decode(packageBytes);
    addTearDown(decoded.dispose);
    final soundtrack = decoded.quizzes.single.startSoundtrack!;
    expect(soundtrack.fileName, 'Drum pattern');
    expect(soundtrack.pattern!.source, patternSource);
    expect(
      soundtrack.pattern!.validatedPattern.hits.map((hit) => hit.strength),
      [9, 4, 7, 1],
    );
    final sample = soundtrack.pattern!.samples['kick']!;
    expect(sample.fileName, 'song.mp3');
    expect(await File(sample.sourcePath!).readAsBytes(), [9, 8, 7, 6, 5]);
  });

  test(
    'omitting a missing pattern sample omits the whole pattern cleanly',
    () async {
      final missingSample = File('${testDirectory.path}/missing.wav');
      const patternSource = '''
tempo 120
bars 1
K = kick
S = snare
---
K9 . . . S5 . . . . . . . . . . .
''';
      final quiz = Quiz.empty(
        title: 'Pattern with missing sample',
        startSoundtrack: QuizSoundtrack(
          fileName: 'Pattern',
          pattern: MusicPatternSoundtrack(
            source: patternSource,
            samples: {
              'kick': MusicPatternSample(
                fileName: 'song.mp3',
                sourcePath: audioFile.path,
              ),
              'snare': MusicPatternSample(
                fileName: 'missing.wav',
                sourcePath: missingSample.path,
              ),
            },
          ),
        ),
      );

      final bytes = await codec.encode(
        [quiz],
        omittedMediaReferences: {missingSample.path},
      );
      final decoded = await codec.decode(bytes);
      addTearDown(decoded.dispose);
      expect(decoded.quizzes.single.startSoundtrack, isNull);
    },
  );

  test(
    'decodes version 1 packages without optional quiz soundtrack fields',
    () async {
      final archive = Archive()
        ..add(
          ArchiveFile.string(
            'manifest.json',
            '{"format":"quizmaster","formatVersion":1,"quizCount":1}',
          ),
        )
        ..add(
          ArchiveFile.string(
            'quizzes.json',
            '{"quizzes":[{"title":"Legacy","description":"","topics":[]}]}',
          ),
        );
      final decoded = await codec.decode(ZipEncoder().encodeBytes(archive));
      addTearDown(decoded.dispose);

      expect(decoded.quizzes.single.startSoundtrack, isNull);
      expect(decoded.quizzes.single.questionSoundtrack, isNull);
      expect(decoded.quizzes.single.winnerSoundtrack, isNull);
      expect(decoded.quizzes.single.drawSoundtrack, isNull);
      expect(
        decoded.quizzes.single.backgroundMusicVolumePercent,
        Quiz.defaultBackgroundMusicVolumePercent,
      );
    },
  );

  test('rejects unsupported package versions', () async {
    final archive = Archive()
      ..add(
        ArchiveFile.string(
          'manifest.json',
          '{"format":"quizmaster","formatVersion":99,"quizCount":1}',
        ),
      )
      ..add(ArchiveFile.string('quizzes.json', '{"quizzes":[]}'));
    final bytes = ZipEncoder().encodeBytes(archive);

    expect(() => codec.decode(bytes), throwsA(isA<FormatException>()));
  });

  test('rejects paths outside the package media directory', () async {
    final archive = Archive()
      ..add(
        ArchiveFile.string(
          'manifest.json',
          '{"format":"quizmaster","formatVersion":1,"quizCount":1}',
        ),
      )
      ..add(ArchiveFile.string('quizzes.json', '{"quizzes":[]}'))
      ..add(ArchiveFile.string('../outside.txt', 'unsafe'));
    final bytes = ZipEncoder().encodeBytes(archive);

    expect(() => codec.decode(bytes), throwsA(isA<FormatException>()));
  });
}
