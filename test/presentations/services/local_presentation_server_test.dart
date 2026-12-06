import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/domain/models/game_session.dart';
import 'package:quiz_master/domain/models/presentation_style.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/domain/models/quiz.dart';
import 'package:quiz_master/domain/models/topic.dart';
import 'package:quiz_master/presentations/services/local_presentation_server.dart';

void main() {
  test(
    'identifies virtual interfaces instead of offering their dead links',
    () {
      for (final name in [
        'docker0',
        'br-bd8edbfa2181',
        'br0',
        'veth53a0e72',
        'tun0',
        'virbr0',
        'vEthernet (WSL)',
      ]) {
        expect(
          LocalPresentationServer.isVirtualNetworkInterface(name),
          isTrue,
          reason: '$name should not be offered as a player link',
        );
      }
      for (final name in ['wlp3s0', 'wlan0', 'eno1', 'enp0s31f6', 'Ethernet']) {
        expect(
          LocalPresentationServer.isVirtualNetworkInterface(name),
          isFalse,
          reason: '$name is a physical interface candidate',
        );
      }
    },
  );

  late HttpClient client;
  setUp(() => client = HttpClient());
  tearDown(() => client.close(force: true));

  test(
    'serves a token-protected responsive page and current Isar session data',
    () async {
      final session = _session(
        media: QuestionMedia.image(
          fileName: 'clue.png',
          bytes: Uint8List.fromList([1, 2, 3]),
        ),
      );
      final server = LocalPresentationServer(
        readSession: () async => session,
        presentationStyle: const PresentationStyle(),
        brightness: Brightness.dark,
        languageCode: 'ru',
      );
      await server.start();
      addTearDown(server.close);

      final url = Uri.parse(server.urlsForAddresses(['127.0.0.1']).single);
      final page = await _get(client, url);
      expect(page.statusCode, HttpStatus.ok);
      expect(await page.transform(utf8.decoder).join(), contains('viewport'));

      final stateUrl = url.resolve('api/state');
      final request = await client.getUrl(stateUrl);
      final response = await request.close();
      expect(response.statusCode, HttpStatus.ok);
      final etag = response.headers.value(HttpHeaders.etagHeader);
      expect(etag, isNotNull);
      final payload = jsonDecode(
        await response.transform(utf8.decoder).join(),
      ) as Map<String, dynamic>;
      final data = payload['session'] as Map<String, dynamic>;
      expect(data['languageCode'], 'ru');
      expect(data['quizTitle'], 'LAN Quiz');
      expect(data['activeTopicTitle'], 'Networks');
      expect(data['activeQuestionType'], 'easy');
      expect(data['activeQuestion']['text'], 'What is a local network?');
      expect(
        data['activeQuestion']['media']['dataUrl'],
        'data:image/png;base64,AQID',
      );
      expect(data['topics'], hasLength(1));
      expect((data['teams'] as List).single['score'], 12);

      final cachedRequest = await client.getUrl(stateUrl);
      cachedRequest.headers.set(HttpHeaders.ifNoneMatchHeader, etag!);
      final cachedResponse = await cachedRequest.close();
      expect(cachedResponse.statusCode, HttpStatus.notModified);

      final unauthenticated = await _get(
        client,
        Uri.parse('http://127.0.0.1:${server.port}/api/state'),
      );
      expect(unauthenticated.statusCode, HttpStatus.notFound);
      expect(
        server.urlsForAddresses(['192.168.1.20']).single,
        contains('/${server.token}/'),
      );
    },
  );

  test('streams media byte ranges so mobile browsers can seek', () async {
    final temporaryDirectory = await Directory.systemTemp.createTemp(
      'quiz-master-web-media-',
    );
    addTearDown(() => temporaryDirectory.delete(recursive: true));
    final mediaFile = File('${temporaryDirectory.path}/clip.mp4');
    await mediaFile.writeAsBytes([0, 1, 2, 3, 4, 5, 6, 7]);
    const mediaId = '00000000-0000-4000-8000-000000000000.mp4';
    final session = _session(
      media: const QuestionMedia.video(
        fileName: 'clip.mp4',
        videoFileId: mediaId,
      ),
    );
    final server = LocalPresentationServer(
      readSession: () async => session,
      presentationStyle: const PresentationStyle(),
      brightness: Brightness.dark,
      resolveMedia: (type, fileId) async {
        expect(type, QuestionMediaType.video);
        expect(fileId, mediaId);
        return mediaFile;
      },
    );
    await server.start();
    addTearDown(server.close);

    final baseUrl = Uri.parse(server.urlsForAddresses(['127.0.0.1']).single);
    final stateRequest = await client.getUrl(baseUrl.resolve('api/state'));
    final stateResponse = await stateRequest.close();
    final state = jsonDecode(
      await stateResponse.transform(utf8.decoder).join(),
    ) as Map<String, dynamic>;
    final mediaUrl =
        (state['session']
                as Map<String, dynamic>)['activeQuestion']['media']['url']
            as String;
    final mediaRequest = await client.getUrl(baseUrl.resolve(mediaUrl));
    mediaRequest.headers.set(HttpHeaders.rangeHeader, 'bytes=2-5');
    final mediaResponse = await mediaRequest.close();

    expect(mediaResponse.statusCode, HttpStatus.partialContent);
    expect(
      mediaResponse.headers.value(HttpHeaders.contentRangeHeader),
      'bytes 2-5/8',
    );
    expect(await mediaResponse.expand((bytes) => bytes).toList(), [2, 3, 4, 5]);
  });
}

Future<HttpClientResponse> _get(HttpClient client, Uri url) async =>
    client.getUrl(url).then((request) => request.close());

GameSession _session({QuestionMedia? media}) {
  final topic = Topic(
    id: 7,
    title: 'Networks',
    easyQuestion: Question(
      id: 1,
      text: 'What is a local network?',
      answer: 'A connected group of devices',
      media: media,
    ),
    hardQuestion: const Question(
      id: 2,
      text: 'Hard question',
      answer: 'Answer',
    ),
  );
  return GameSession(
    quiz: Quiz(title: 'LAN Quiz', description: 'Test quiz', topics: {topic}),
    activeTopic: topic,
    scorePointsForEasy: 5,
    scorePointsForHard: 10,
    teams: const [Team(name: 'Team One', score: 12)],
    topicsMetadata: {
      topic: TopicMetadata(
        easyQuestionMetadata: QuestionMetadata.active,
        hardQuestionMetadata: QuestionMetadata.inGame,
      ),
    },
    status: GameStatus.inGame,
  );
}
