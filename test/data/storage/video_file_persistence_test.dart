import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:quiz_master/data/database/isar_database.dart';
import 'package:quiz_master/data/repositories/isar_question_repository.dart';
import 'package:quiz_master/data/repositories/isar_quiz_repository.dart';
import 'package:quiz_master/data/repositories/isar_topic_repository.dart';
import 'package:quiz_master/data/storage/video_file_storage.dart';
import 'package:quiz_master/data/transfer/quiz_package_codec.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/domain/models/quiz.dart';
import 'package:quiz_master/domain/models/topic.dart';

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
    quizRepository = IsarQuizRepository(db: database);
  });

  tearDown(() async {
    await database.close();
    if (await root.exists()) await root.delete(recursive: true);
  });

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
