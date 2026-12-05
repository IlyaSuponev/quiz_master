import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:quiz_master/data/database/isar_database.dart';
import 'package:quiz_master/data/dtos/quiz_dto.dart';
import 'package:quiz_master/data/repositories/isar_question_repository.dart';
import 'package:quiz_master/data/repositories/isar_quiz_repository.dart';
import 'package:quiz_master/data/repositories/isar_music_sample_repository.dart';
import 'package:quiz_master/data/repositories/isar_topic_repository.dart';
import 'package:quiz_master/data/services/cascade_delete_service.dart';
import 'package:quiz_master/data/storage/video_file_storage.dart';
import 'package:quiz_master/data/transfer/quiz_package_codec.dart';
import 'package:quiz_master/data/transfer/quiz_transfer_service.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/domain/models/quiz.dart';
import 'package:quiz_master/domain/models/quiz_soundtrack.dart';
import 'package:quiz_master/domain/models/topic.dart';
import 'package:quiz_master/domain/music/music_pattern_soundtrack.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory root;
  late Directory documentsDirectory;
  late Directory sourceDirectory;
  late IsarDatabase database;
  late IsarQuestionRepository questionRepository;
  late IsarTopicRepository topicRepository;
  late IsarQuizRepository quizRepository;
  late VideoFileStorage videoStorage;
  late CascadeDeleteService cascadeDeleteService;

  setUpAll(() async {
    final packageConfig = jsonDecode(
      await File('.dart_tool/package_config.json').readAsString(),
    ) as Map<String, dynamic>;
    final packages = packageConfig['packages'] as List<dynamic>;
    final isarLibs = packages.cast<Map<String, dynamic>>().firstWhere(
      (package) => package['name'] == 'isar_community_flutter_libs',
    );
    final packageRoot = Uri.parse(isarLibs['rootUri'] as String).toFilePath();
    final libraryPath = Platform.isWindows
        ? '$packageRoot/windows/libisar.dll'
        : '$packageRoot/linux/libisar.so';
    await Isar.initializeIsarCore(libraries: {Abi.current(): libraryPath});
  });

  setUp(() async {
    root = await Directory.systemTemp.createTemp('quizmaster-video-repo-');
    documentsDirectory = Directory('${root.path}/documents');
    await documentsDirectory.create(recursive: true);
    sourceDirectory = Directory('${root.path}/source');
    await sourceDirectory.create(recursive: true);

    database = IsarDatabase.instance;
    final initialized = await database.init(
      documentsDirectoryProvider: () async => documentsDirectory,
    );
    initialized.fold((_) {}, (error) => throw error);

    videoStorage = VideoFileStorage(
      supportDirectoryProvider: () async => Directory('${root.path}/support'),
    );
    questionRepository = IsarQuestionRepository(
      db: database,
      videoStorage: videoStorage,
    );
    topicRepository = IsarTopicRepository(db: database);
    quizRepository = IsarQuizRepository(
      db: database,
      videoStorage: videoStorage,
    );
    cascadeDeleteService = CascadeDeleteService(
      database: database,
      videoStorage: videoStorage,
    );
  });

  tearDown(() async {
    await database.close();
    if (await root.exists()) await root.delete(recursive: true);
  });

  test('previews packages and imports only selected quizzes', () async {
    final existingResult = await quizRepository.create(
      Quiz.empty(title: 'Shared title'),
    );
    existingResult.fold((quiz) => quiz, (error) => throw error);

    final videoSource = File('${sourceDirectory.path}/preview.mp4');
    final soundtrackSource = File('${sourceDirectory.path}/quiz-start.mp3');
    await videoSource.writeAsBytes([11, 22, 33], flush: true);
    await soundtrackSource.writeAsBytes([12, 24, 36], flush: true);
    final duplicateByTitle = Quiz.empty(
      title: ' shared   TITLE ',
      description: 'Different content',
    );
    final selectedQuiz = Quiz(
      title: 'Selected quiz',
      description: 'Package details',
      startSoundtrack: QuizSoundtrack(
        fileName: 'quiz-start.mp3',
        sourcePath: soundtrackSource.path,
      ),
      winnerSoundtrack: QuizSoundtrack(
        fileName: 'quiz-winner.mp3',
        sourcePath: soundtrackSource.path,
      ),
      drawSoundtrack: QuizSoundtrack(
        fileName: 'quiz-draw.mp3',
        sourcePath: soundtrackSource.path,
      ),
      topics: {
        Topic(
          title: 'Media topic',
          description: 'Topic description',
          easyQuestion: Question(
            text: 'Image question',
            answer: 'Image answer',
            media: QuestionMedia.image(
              fileName: 'image.png',
              bytes: Uint8List.fromList([1, 2, 3]),
            ),
          ),
          hardQuestion: Question(
            text: 'Video question',
            answer: 'Video answer',
            media: QuestionMedia.videoSource(
              fileName: 'preview.mp4',
              sourcePath: videoSource.path,
            ),
          ),
        ),
      },
    );
    final codec = QuizPackageCodec(videoStorage: videoStorage);
    final packageBytes = await codec.encode([duplicateByTitle, selectedQuiz]);
    final service = QuizTransferService(
      db: database,
      videoStorage: videoStorage,
    );
    final previews = await service.previewPackages(
      [
        packageBytes,
        Uint8List.fromList([0, 1, 2]),
      ],
      fileNames: ['bundle.quizmaster', 'broken.quizmaster'],
    );

    expect(previews, hasLength(2));
    expect(previews.first.quizzes, hasLength(2));
    expect(previews.first.quizzes.first.conflicts, hasLength(1));
    expect(previews.first.quizzes.first.conflicts.single.kind, 'quiz');
    expect(previews.first.quizzes[1].topics.single.title, 'Media topic');
    expect(previews.first.quizzes[1].questionCount, 2);
    expect(previews.first.quizzes[1].imageCount, 1);
    expect(previews.first.quizzes[1].videoCount, 1);
    expect(previews.last.error, isNotNull);

    final report = await service.importPackages(
      [packageBytes],
      selectedQuizIndices: {
        0: {1},
      },
    );
    expect(report.importedQuizCount, 1);
    expect(report.errors, isEmpty);

    final importedQuizzesResult = await quizRepository.readAll();
    final importedQuizzes = importedQuizzesResult.fold(
      (quizzes) => quizzes,
      (error) => throw error,
    );
    expect(importedQuizzes.map((quiz) => quiz.title), [
      'Shared title',
      'Selected quiz',
    ]);
    final importedVideo =
        importedQuizzes.last.topics.single.hardQuestion.media!;
    expect(
      await File(await videoStorage.resolveVideo(importedVideo.videoFileId!))
          .readAsBytes(),
      [11, 22, 33],
    );
    expect(importedQuizzes.last.startSoundtrack?.fileId, isNotNull);
    expect(importedQuizzes.last.winnerSoundtrack?.fileId, isNotNull);
    expect(importedQuizzes.last.drawSoundtrack?.fileId, isNotNull);
    for (final soundtrack in [
      importedQuizzes.last.startSoundtrack!,
      importedQuizzes.last.winnerSoundtrack!,
      importedQuizzes.last.drawSoundtrack!,
    ]) {
      expect(
        await File(await videoStorage.resolveAudio(soundtrack.fileId!))
            .readAsBytes(),
        [12, 24, 36],
      );
    }
  });

  test('cancels import and rolls back the package in progress', () async {
    final packageBytes = await QuizPackageCodec(videoStorage: videoStorage)
        .encode([
          Quiz.empty(title: 'First quiz'),
          Quiz.empty(title: 'Second quiz'),
        ]);
    final cancellationToken = QuizImportCancellationToken();
    final service = QuizTransferService(
      db: database,
      videoStorage: videoStorage,
    );

    final report = await service.importPackages(
      [packageBytes],
      cancellationToken: cancellationToken,
      onProgress: (packageIndex, completed, total) {
        if (completed == 1) cancellationToken.cancel();
      },
    );

    expect(report.cancelled, isTrue);
    expect(report.importedQuizCount, 0);
    expect(report.errors, isEmpty);
    final savedQuizzes = (await quizRepository.readAll()).getOrThrow();
    expect(savedQuizzes, isEmpty);
  });

  test(
    'merges an edited duplicate question and repoints all topic links',
    () async {
      final firstResult = await questionRepository.create(
        Question(text: 'Q2', answer: 'A3'),
      );
      final secondResult = await questionRepository.create(
        Question(text: 'Q2', answer: 'A2'),
      );
      final first = firstResult.fold(
        (question) => question,
        (error) => throw error,
      );
      final second = secondResult.fold(
        (question) => question,
        (error) => throw error,
      );

      final topicResult = await topicRepository.create(
        Topic(title: 'Shared topic', easyQuestion: first, hardQuestion: second),
      );
      topicResult.fold((topic) => topic, (error) => throw error);

      expect(
        (await questionRepository.mergeIfIdenticalQuestions(
          second,
          first,
        )).getOrThrow(),
        isFalse,
      );

      final updatedResult = await questionRepository.update(
        first.copy(answer: 'A2'),
      );
      final updatedFirst = updatedResult.fold(
        (question) => question,
        (error) => throw error,
      );

      final mergeResult = await questionRepository.mergeIfIdenticalQuestions(
        second,
        updatedFirst,
      );
      expect(mergeResult.getOrThrow(), isTrue);

      final questionsResult = await questionRepository.readAll();
      final questions = questionsResult.fold(
        (items) => items,
        (error) => throw error,
      );
      expect(questions, hasLength(1));
      expect(questions.single.id, second.id);

      final topicsResult = await topicRepository.readAll();
      final topics = topicsResult.fold(
        (items) => items,
        (error) => throw error,
      );
      expect(topics.single.easyQuestion.id, second.id);
      expect(topics.single.hardQuestion.id, second.id);
    },
  );

  test('question audio is persisted as a managed attachment', () async {
    final sourceAudio = File('${sourceDirectory.path}/song.mp3');
    final sourceBytes = [7, 14, 21, 28, 35];
    await sourceAudio.writeAsBytes(sourceBytes, flush: true);

    final created = await questionRepository.create(
      Question(
        text: 'Audio question',
        answer: 'Song title',
        media: QuestionMedia.audioSource(
          fileName: 'song.mp3',
          sourcePath: sourceAudio.path,
        ),
      ),
    );
    final savedQuestion = created.fold(
      (question) => question,
      (error) => throw error,
    );
    final savedMedia = savedQuestion.media!;

    expect(savedMedia.type, QuestionMediaType.audio);
    expect(savedMedia.audioFileId, isNotNull);
    expect(savedMedia.sourcePath, isNull);
    final managedPath = await videoStorage.resolveAudio(
      savedMedia.audioFileId!,
    );
    expect(await File(managedPath).readAsBytes(), sourceBytes);

    final restored = await questionRepository.read(savedQuestion.id);
    final restoredQuestion = restored.fold(
      (question) => question,
      (error) => throw error,
    );
    expect(restoredQuestion.media?.audioFileId, savedMedia.audioFileId);
    expect(restoredQuestion.media?.type, QuestionMediaType.audio);
  });

  test('quiz soundtracks use managed storage and are cleaned up', () async {
    final startSource = File('${sourceDirectory.path}/start.mp3');
    final questionSource = File('${sourceDirectory.path}/question.wav');
    await startSource.writeAsBytes([1, 3, 5], flush: true);
    await questionSource.writeAsBytes([2, 4, 6], flush: true);

    final created = (await quizRepository.create(
      Quiz.empty(
        title: 'Soundtrack quiz',
        startSoundtrack: QuizSoundtrack(
          fileName: 'start.mp3',
          sourcePath: startSource.path,
        ),
        questionSoundtrack: QuizSoundtrack(
          fileName: 'question.wav',
          sourcePath: questionSource.path,
        ),
        winnerSoundtrack: QuizSoundtrack(
          fileName: 'winner.mp3',
          sourcePath: startSource.path,
        ),
        drawSoundtrack: QuizSoundtrack(
          fileName: 'draw.wav',
          sourcePath: questionSource.path,
        ),
      ),
    )).getOrThrow();

    expect(created.startSoundtrack?.fileId, isNotNull);
    expect(created.questionSoundtrack?.fileId, isNotNull);
    expect(created.winnerSoundtrack?.fileId, isNotNull);
    expect(created.drawSoundtrack?.fileId, isNotNull);
    expect(created.startSoundtrack?.sourcePath, isNull);
    expect(
      await File(
        await videoStorage.resolveAudio(created.startSoundtrack!.fileId!),
      ).readAsBytes(),
      [1, 3, 5],
    );

    final restored = (await quizRepository.read(created.id)).getOrThrow();
    expect(restored.startSoundtrack?.fileName, 'start.mp3');
    expect(restored.questionSoundtrack?.fileName, 'question.wav');
    expect(restored.winnerSoundtrack?.fileName, 'winner.mp3');
    expect(restored.drawSoundtrack?.fileName, 'draw.wav');

    final updated = (await quizRepository.update(
      restored.copy(clearStartSoundtrack: true),
    )).getOrThrow();
    expect(updated.startSoundtrack, isNull);
    expect(
      await File(
        await videoStorage.resolveAudio(restored.questionSoundtrack!.fileId!),
      ).exists(),
      isTrue,
    );
    await quizRepository.delete(updated);
    for (final soundtrack in [
      restored.questionSoundtrack!,
      restored.winnerSoundtrack!,
      restored.drawSoundtrack!,
    ]) {
      expect(
        await File(
          '${root.path}/support/quiz_master/media/${soundtrack.fileId}',
        ).exists(),
        isFalse,
      );
    }
  });

  test(
    'built-in samples seed the library and pattern references protect assets',
    () async {
      final sampleRepository = IsarMusicSampleRepository(
        db: database,
        videoStorage: videoStorage,
      );
      await sampleRepository.ensureBuiltIns();
      final builtIns = await sampleRepository.readAll();
      expect(
        builtIns.map((sample) => sample.builtInKey).whereType<String>().toSet(),
        {
          'kick',
          'snare',
          'closed_hat',
          'low_kick',
          'open_hat',
          'clap',
          'low_tom',
          'piano_c4',
          'trumpet_c4',
          'trombone_g3',
          'flute_c5',
          'marimba_c5',
          'strings_c4',
          'synth_bass_c2',
        },
      );
      for (final sample in builtIns.where((sample) => sample.isBuiltIn)) {
        expect(
          await File(await videoStorage.resolveAudio(sample.fileId!)).exists(),
          isTrue,
        );
      }

      final source = File('${sourceDirectory.path}/library-kick.wav');
      await source.writeAsBytes([3, 4, 5], flush: true);
      final sample = await sampleRepository.importSample(
        sourcePath: source.path,
        fileName: 'library-kick.wav',
      );
      const patternSource = '''
tempo 120
bars 1
K = kick
---
K9 . . . . . . . . . . . . . . .
''';
      final reusablePattern = await sampleRepository.savePattern(
        name: 'Reusable drum pattern',
        pattern: MusicPatternSoundtrack(
          source: patternSource,
          samples: {
            'kick': MusicPatternSample(
              fileName: sample.fileName,
              fileId: sample.fileId!,
            ),
          },
        ),
      );
      final reloadedPattern = (await sampleRepository.readAll()).singleWhere(
        (item) => item.id == reusablePattern.id,
      );
      expect(reloadedPattern.pattern?.source, patternSource);
      expect(reloadedPattern.isPattern, isTrue);

      final quiz = (await quizRepository.create(
        Quiz.empty(
          title: 'Uses library sample',
          startSoundtrack: QuizSoundtrack(
            fileName: 'Library pattern',
            pattern: MusicPatternSoundtrack(
              source: patternSource,
              samples: {
                'kick': MusicPatternSample(
                  fileName: sample.fileName,
                  fileId: sample.fileId!,
                ),
              },
            ),
          ),
        ),
      )).getOrThrow();
      final managedSample = File(
        await videoStorage.resolveAudio(sample.fileId!),
      );

      await sampleRepository.deleteSample(sample);
      expect(await managedSample.exists(), isTrue);
      await sampleRepository.deleteSample(reusablePattern);
      expect(await managedSample.exists(), isTrue);
      await quizRepository.delete(quiz);
      expect(await managedSample.exists(), isFalse);
    },
  );

  test(
    'custom pattern samples persist and are cleaned up with their quiz',
    () async {
      final sampleSource = File('${sourceDirectory.path}/kick.wav');
      final sampleBytes = [8, 16, 24, 32];
      await sampleSource.writeAsBytes(sampleBytes, flush: true);
      const source = '''
tempo 120
bars 1
K = kick
---
K9 . . . . . . . . . . . . . . .
''';

      final created = await quizRepository.create(
        Quiz.empty(
          title: 'Custom pattern quiz',
          startSoundtrack: QuizSoundtrack(
            fileName: 'Opening pattern',
            pattern: MusicPatternSoundtrack(
              source: source,
              samples: {
                'kick': MusicPatternSample(
                  fileName: 'kick.wav',
                  sourcePath: sampleSource.path,
                ),
              },
            ),
          ),
        ),
      );
      final savedQuiz = created.getOrThrow();
      final savedPattern = savedQuiz.startSoundtrack!.pattern!;
      final sampleId = savedPattern.samples['kick']!.fileId!;
      final managedSample = File(await videoStorage.resolveAudio(sampleId));

      expect(savedPattern.source, source);
      expect(savedPattern.samples['kick']!.sourcePath, isNull);
      expect(await managedSample.readAsBytes(), sampleBytes);

      final restored = (await quizRepository.read(savedQuiz.id)).getOrThrow();
      expect(restored.startSoundtrack!.pattern!.source, source);
      expect(
        restored.startSoundtrack!.pattern!.samples['kick']!.fileId,
        sampleId,
      );
      final survivingQuiz = (await quizRepository.create(
        Quiz.empty(
          title: 'Pattern sample shared elsewhere',
          startSoundtrack: restored.startSoundtrack,
        ),
      )).getOrThrow();

      await quizRepository.update(restored.copy(clearStartSoundtrack: true));
      expect(await managedSample.exists(), isTrue);
      await quizRepository.delete(survivingQuiz);
      expect(await managedSample.exists(), isFalse);

      final cascadeSource = File('${sourceDirectory.path}/cascade-kick.wav');
      await cascadeSource.writeAsBytes(sampleBytes, flush: true);
      final cascadeQuiz = (await quizRepository.create(
        Quiz.empty(
          title: 'Pattern cascade deletion',
          startSoundtrack: QuizSoundtrack(
            fileName: 'Cascade pattern',
            pattern: MusicPatternSoundtrack(
              source: source,
              samples: {
                'kick': MusicPatternSample(
                  fileName: 'cascade-kick.wav',
                  sourcePath: cascadeSource.path,
                ),
              },
            ),
          ),
        ),
      )).getOrThrow();
      final cascadeSample = File(
        await videoStorage.resolveAudio(
          cascadeQuiz.startSoundtrack!.pattern!.samples['kick']!.fileId!,
        ),
      );
      await cascadeDeleteService.cascadeDelete(cascadeQuiz);
      expect(await cascadeSample.exists(), isFalse);
    },
  );

  test('question deletion keeps audio still used by a quiz', () async {
    final source = File('${sourceDirectory.path}/shared-question-audio.mp3');
    await source.writeAsBytes([7, 8, 9], flush: true);
    final question = (await questionRepository.create(
      Question(
        text: 'Question with shared audio',
        answer: 'Answer',
        media: QuestionMedia.audioSource(
          fileName: 'shared-question-audio.mp3',
          sourcePath: source.path,
        ),
      ),
    )).getOrThrow();
    final fileId = question.media!.audioFileId!;
    final quiz = (await quizRepository.create(
      Quiz.empty(
        title: 'Quiz using the same audio',
        startSoundtrack: QuizSoundtrack(
          fileName: 'shared-question-audio.mp3',
          fileId: fileId,
        ),
      ),
    )).getOrThrow();
    final managedFile = File('${root.path}/support/quiz_master/media/$fileId');

    expect((await questionRepository.delete(question)).getOrThrow(), isTrue);
    expect(await managedFile.exists(), isTrue);

    expect((await quizRepository.delete(quiz)).getOrThrow(), isTrue);
    expect(await managedFile.exists(), isFalse);
  });

  test('quiz deletion keeps audio still used by a question', () async {
    final source = File('${sourceDirectory.path}/shared-quiz-audio.mp3');
    await source.writeAsBytes([10, 11, 12], flush: true);
    final quiz = (await quizRepository.create(
      Quiz.empty(
        title: 'Quiz with shared audio',
        startSoundtrack: QuizSoundtrack(
          fileName: 'shared-quiz-audio.mp3',
          sourcePath: source.path,
        ),
      ),
    )).getOrThrow();
    final fileId = quiz.startSoundtrack!.fileId!;
    final question = (await questionRepository.create(
      Question(
        text: 'Question using the same audio',
        answer: 'Answer',
        media: QuestionMedia.audio(
          fileName: 'shared-quiz-audio.mp3',
          audioFileId: fileId,
        ),
      ),
    )).getOrThrow();
    final managedFile = File('${root.path}/support/quiz_master/media/$fileId');

    expect((await quizRepository.delete(quiz)).getOrThrow(), isTrue);
    expect(await managedFile.exists(), isTrue);

    expect((await questionRepository.delete(question)).getOrThrow(), isTrue);
    expect(await managedFile.exists(), isFalse);
  });

  test('question update keeps audio still used by another question', () async {
    final source = File('${sourceDirectory.path}/shared-question-update.mp3');
    await source.writeAsBytes([16, 17, 18], flush: true);
    final question = (await questionRepository.create(
      Question(
        text: 'Question to update',
        answer: 'Answer',
        media: QuestionMedia.audioSource(
          fileName: 'shared-question-update.mp3',
          sourcePath: source.path,
        ),
      ),
    )).getOrThrow();
    final fileId = question.media!.audioFileId!;
    final otherQuestion = (await questionRepository.create(
      Question(
        text: 'Other question',
        answer: 'Other answer',
        media: QuestionMedia.audio(
          fileName: 'shared-question-update.mp3',
          audioFileId: fileId,
        ),
      ),
    )).getOrThrow();
    final managedFile = File('${root.path}/support/quiz_master/media/$fileId');

    (await questionRepository.update(question.copy(mediaGenerator: () => null)))
        .getOrThrow();
    expect(await managedFile.exists(), isTrue);

    await questionRepository.delete(otherQuestion);
    expect(await managedFile.exists(), isFalse);
  });

  test('quiz update keeps audio still used by another quiz', () async {
    final source = File('${sourceDirectory.path}/shared-quiz-update.mp3');
    await source.writeAsBytes([19, 20, 21], flush: true);
    final quiz = (await quizRepository.create(
      Quiz.empty(
        title: 'Quiz to update',
        startSoundtrack: QuizSoundtrack(
          fileName: 'shared-quiz-update.mp3',
          sourcePath: source.path,
        ),
      ),
    )).getOrThrow();
    final fileId = quiz.startSoundtrack!.fileId!;
    final otherQuiz = (await quizRepository.create(
      Quiz.empty(
        title: 'Other quiz',
        startSoundtrack: QuizSoundtrack(
          fileName: 'shared-quiz-update.mp3',
          fileId: fileId,
        ),
      ),
    )).getOrThrow();
    final managedFile = File('${root.path}/support/quiz_master/media/$fileId');

    (await quizRepository.update(quiz.copy(clearStartSoundtrack: true)))
        .getOrThrow();
    expect(await managedFile.exists(), isTrue);

    await quizRepository.delete(otherQuiz);
    expect(await managedFile.exists(), isFalse);
  });

  test(
    'blocked question deletion leaves its media and database record intact',
    () async {
      final source = File(
        '${sourceDirectory.path}/referenced-question-audio.mp3',
      );
      await source.writeAsBytes([13, 14, 15], flush: true);
      final question = (await questionRepository.create(
        Question(
          text: 'Referenced question',
          answer: 'Answer',
          media: QuestionMedia.audioSource(
            fileName: 'referenced-question-audio.mp3',
            sourcePath: source.path,
          ),
        ),
      )).getOrThrow();
      final hardQuestion = (await questionRepository.create(
        const Question(text: 'Hard question', answer: 'Answer'),
      )).getOrThrow();
      await topicRepository.create(
        Topic(
          title: 'Topic using question',
          easyQuestion: question,
          hardQuestion: hardQuestion,
        ),
      );
      final managedFile = File(
        '${root.path}/support/quiz_master/media/${question.media!.audioFileId}',
      );

      expect((await questionRepository.delete(question)).isError(), isTrue);
      expect((await questionRepository.read(question.id)).isSuccess(), isTrue);
      expect(await managedFile.exists(), isTrue);
    },
  );

  test(
    'cascade delete removes an unreferenced question and its media',
    () async {
      final source = File('${sourceDirectory.path}/cascade-question.mp3');
      await source.writeAsBytes([22, 23, 24], flush: true);
      final question = (await questionRepository.create(
        Question(
          text: 'Question to cascade',
          answer: 'Answer',
          media: QuestionMedia.audioSource(
            fileName: 'cascade-question.mp3',
            sourcePath: source.path,
          ),
        ),
      )).getOrThrow();
      final managedFile = File(
        '${root.path}/support/quiz_master/media/${question.media!.audioFileId}',
      );

      expect(
        (await cascadeDeleteService.cascadeDelete(question)).getOrThrow(),
        isTrue,
      );
      expect((await questionRepository.read(question.id)).isError(), isTrue);
      expect(await managedFile.exists(), isFalse);
    },
  );

  test('cascade delete of a topic keeps questions shared by another topic', () async {
    final source = File('${sourceDirectory.path}/cascade-shared-question.mp3');
    await source.writeAsBytes([25, 26, 27], flush: true);
    final sharedQuestion = (await questionRepository.create(
      Question(
        text: 'Shared question',
        answer: 'Shared answer',
        media: QuestionMedia.audioSource(
          fileName: 'cascade-shared-question.mp3',
          sourcePath: source.path,
        ),
      ),
    )).getOrThrow();
    final rootOnlyQuestion = (await questionRepository.create(
      const Question(text: 'Root-only question', answer: 'Answer'),
    )).getOrThrow();
    final otherQuestion = (await questionRepository.create(
      const Question(text: 'Other question', answer: 'Answer'),
    )).getOrThrow();
    final rootTopic = (await topicRepository.create(
      Topic(
        title: 'Root topic',
        easyQuestion: sharedQuestion,
        hardQuestion: rootOnlyQuestion,
      ),
    )).getOrThrow();
    final otherTopic = (await topicRepository.create(
      Topic(
        title: 'Other topic',
        easyQuestion: sharedQuestion,
        hardQuestion: otherQuestion,
      ),
    )).getOrThrow();
    final managedFile = File(
      '${root.path}/support/quiz_master/media/${sharedQuestion.media!.audioFileId}',
    );

    expect(
      (await cascadeDeleteService.cascadeDelete(rootTopic)).getOrThrow(),
      isTrue,
    );
    expect((await topicRepository.read(rootTopic.id)).isError(), isTrue);
    expect(
      (await questionRepository.read(rootOnlyQuestion.id)).isError(),
      isTrue,
    );
    expect(
      (await questionRepository.read(sharedQuestion.id)).isSuccess(),
      isTrue,
    );
    expect(await managedFile.exists(), isTrue);

    expect(
      (await cascadeDeleteService.cascadeDelete(otherTopic)).getOrThrow(),
      isTrue,
    );
    expect(
      (await questionRepository.read(sharedQuestion.id)).isError(),
      isTrue,
    );
    expect(await managedFile.exists(), isFalse);
  });

  test('cascade delete of a quiz preserves topics and questions used elsewhere', () async {
    final sharedSource = File('${sourceDirectory.path}/cascade-shared.mp3');
    final uniqueSource = File('${sourceDirectory.path}/cascade-unique.mp3');
    final soundtrackSource = File('${sourceDirectory.path}/cascade-quiz.mp3');
    await sharedSource.writeAsBytes([28, 29, 30], flush: true);
    await uniqueSource.writeAsBytes([31, 32, 33], flush: true);
    await soundtrackSource.writeAsBytes([34, 35, 36], flush: true);

    final sharedQuestion = (await questionRepository.create(
      Question(
        text: 'Shared quiz question',
        answer: 'Answer',
        media: QuestionMedia.audioSource(
          fileName: 'cascade-shared.mp3',
          sourcePath: sharedSource.path,
        ),
      ),
    )).getOrThrow();
    final sharedHardQuestion = (await questionRepository.create(
      const Question(text: 'Shared hard question', answer: 'Answer'),
    )).getOrThrow();
    final uniqueQuestion = (await questionRepository.create(
      Question(
        text: 'Unique quiz question',
        answer: 'Answer',
        media: QuestionMedia.audioSource(
          fileName: 'cascade-unique.mp3',
          sourcePath: uniqueSource.path,
        ),
      ),
    )).getOrThrow();
    final sharedTopic = (await topicRepository.create(
      Topic(
        title: 'Shared quiz topic',
        easyQuestion: sharedQuestion,
        hardQuestion: sharedHardQuestion,
      ),
    )).getOrThrow();
    final uniqueTopic = (await topicRepository.create(
      Topic(
        title: 'Unique quiz topic',
        easyQuestion: sharedQuestion,
        hardQuestion: uniqueQuestion,
      ),
    )).getOrThrow();
    final quizToDelete = (await quizRepository.create(
      Quiz(
        title: 'Quiz to cascade',
        topics: {sharedTopic, uniqueTopic},
        startSoundtrack: QuizSoundtrack(
          fileName: 'cascade-quiz.mp3',
          sourcePath: soundtrackSource.path,
        ),
      ),
    )).getOrThrow();
    final survivingQuiz = (await quizRepository.create(
      Quiz(title: 'Surviving quiz', topics: {sharedTopic}),
    )).getOrThrow();

    expect(
      (await cascadeDeleteService.cascadeDelete(sharedTopic)).isError(),
      isTrue,
    );
    expect(
      (await cascadeDeleteService.cascadeDelete(sharedQuestion)).isError(),
      isTrue,
    );

    final sharedFile = File(
      '${root.path}/support/quiz_master/media/${sharedQuestion.media!.audioFileId}',
    );
    final uniqueFile = File(
      '${root.path}/support/quiz_master/media/${uniqueQuestion.media!.audioFileId}',
    );
    final soundtrackFile = File(
      '${root.path}/support/quiz_master/media/${quizToDelete.startSoundtrack!.fileId}',
    );

    expect(
      (await cascadeDeleteService.cascadeDelete(quizToDelete)).getOrThrow(),
      isTrue,
    );
    expect((await quizRepository.read(quizToDelete.id)).isError(), isTrue);
    expect((await quizRepository.read(survivingQuiz.id)).isSuccess(), isTrue);
    expect((await topicRepository.read(sharedTopic.id)).isSuccess(), isTrue);
    expect((await topicRepository.read(uniqueTopic.id)).isError(), isTrue);
    expect(
      (await questionRepository.read(sharedQuestion.id)).isSuccess(),
      isTrue,
    );
    expect(
      (await questionRepository.read(uniqueQuestion.id)).isError(),
      isTrue,
    );
    expect(await sharedFile.exists(), isTrue);
    expect(await uniqueFile.exists(), isFalse);
    expect(await soundtrackFile.exists(), isFalse);
  });

  test(
    'quiz schema keeps existing property IDs for backwards compatibility',
    () {
      expect(QuizDtoSchema.properties['description']?.id, 0);
      expect(QuizDtoSchema.properties['title']?.id, 1);
      expect(QuizDtoSchema.properties['trackQuestionSoundtrackFileId']?.id, 2);
      expect(QuizDtoSchema.properties['trackStartSoundtrackFileId']?.id, 4);
      expect(QuizDtoSchema.properties['zDrawSoundtrackFileId']?.id, 6);
      expect(QuizDtoSchema.properties['zWinnerSoundtrackFileId']?.id, 8);
      expect(QuizDtoSchema.properties['zzSoundtrackPatternsJson']?.id, 10);
      expect(QuizDtoSchema.properties['zzzBackgroundSoundtrackFileId']?.id, 11);
      expect(
        QuizDtoSchema.properties['zzzBackgroundSoundtrackFileName']?.id,
        12,
      );
      expect(
        QuizDtoSchema.properties['zzzzBackgroundMusicVolumePercent']?.id,
        13,
      );
    },
  );

  test(
    'persists background music, volume, and cleans up its managed file',
    () async {
      final source = File('${sourceDirectory.path}/background.mp3');
      await source.writeAsBytes([4, 8, 15, 16, 23, 42], flush: true);
      final saved = (await quizRepository.create(
        Quiz.empty(
          title: 'Quiz with background music',
          backgroundSoundtrack: QuizSoundtrack(
            fileName: 'background.mp3',
            sourcePath: source.path,
          ),
          backgroundMusicVolumePercent: 27,
        ),
      )).fold((quiz) => quiz, (error) => throw error);

      expect(saved.backgroundMusicVolumePercent, 27);
      expect(saved.backgroundSoundtrack?.fileId, isNotNull);
      final persisted = (await quizRepository.read(saved.id))
          .fold((quiz) => quiz, (error) => throw error);
      expect(persisted.backgroundMusicVolumePercent, 27);
      final storedFile = File(
        await videoStorage.resolveAudio(
          persisted.backgroundSoundtrack!.fileId!,
        ),
      );
      expect(await storedFile.readAsBytes(), [4, 8, 15, 16, 23, 42]);

      expect(
        (await cascadeDeleteService.cascadeDelete(persisted)).getOrThrow(),
        isTrue,
      );
      expect(await storedFile.exists(), isFalse);
    },
  );

  test('question video is persisted and remains exportable', () async {
    final sourceVideo = File('${sourceDirectory.path}/original.mp4');
    final sourceBytes = [0, 1, 2, 17, 255];
    await sourceVideo.writeAsBytes(sourceBytes, flush: true);

    final created = await questionRepository.create(
      Question(
        text: 'Video question',
        answer: 'Answer',
        media: QuestionMedia.videoSource(
          fileName: 'original.mp4',
          sourcePath: sourceVideo.path,
        ),
      ),
    );
    final savedQuestion = created.fold(
      (question) => question,
      (error) => throw error,
    );
    final savedMedia = savedQuestion.media!;

    expect(savedMedia.videoFileId, isNotNull);
    expect(savedMedia.sourcePath, isNull);
    final managedPath = await videoStorage.resolveVideo(
      savedMedia.videoFileId!,
    );
    expect(await File(managedPath).readAsBytes(), sourceBytes);

    final restored = await questionRepository.read(savedQuestion.id);
    final restoredQuestion = restored.fold(
      (question) => question,
      (error) => throw error,
    );
    expect(restoredQuestion.media?.videoFileId, savedMedia.videoFileId);

    final hardQuestionResult = await questionRepository.create(
      Question(text: 'Hard', answer: 'Answer'),
    );
    final hardQuestion = hardQuestionResult.fold(
      (question) => question,
      (error) => throw error,
    );
    final topicResult = await topicRepository.create(
      Topic(
        title: 'Video topic',
        easyQuestion: restoredQuestion,
        hardQuestion: hardQuestion,
      ),
    );
    final savedTopic = topicResult.fold(
      (topic) => topic,
      (error) => throw error,
    );
    final quizResult = await quizRepository.create(
      Quiz(title: 'Video quiz', topics: {savedTopic}),
    );
    quizResult.fold((quiz) => quiz, (error) => throw error);

    final quizzesResult = await quizRepository.readAll();
    final restoredQuiz = quizzesResult.fold(
      (quizzes) => quizzes.single,
      (error) => throw error,
    );
    expect(
      restoredQuiz.topics.single.easyQuestion.media?.videoFileId,
      savedMedia.videoFileId,
    );
    expect(
      await File(await videoStorage.resolveVideo(savedMedia.videoFileId!))
          .exists(),
      isTrue,
    );

    final package = await QuizPackageCodec(videoStorage: videoStorage)
        .encode([restoredQuiz]);
    final decoded = await QuizPackageCodec(videoStorage: videoStorage)
        .decode(package);
    addTearDown(decoded.dispose);
    final exportedMedia =
        decoded.quizzes.single.topics.single.easyQuestion.media!;
    expect(await File(exportedMedia.sourcePath!).readAsBytes(), sourceBytes);
  });
}
