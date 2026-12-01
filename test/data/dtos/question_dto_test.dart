import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/data/dtos/question_dto.dart';
import 'package:quiz_master/domain/models/question.dart';

void main() {
  test('adds media after existing QuestionDto properties', () {
    expect(QuestionDtoSchema.properties['answer']?.id, 0);
    expect(QuestionDtoSchema.properties['text']?.id, 1);
    expect(QuestionDtoSchema.properties['visualAttachment']?.id, 2);
  });

  test('round-trips image bytes and original filename', () {
    final media = QuestionMedia.image(
      fileName: 'picture.png',
      bytes: Uint8List.fromList([0, 1, 127, 255]),
    );
    final question = Question(text: 'Question', answer: 'Answer', media: media);

    final restored = QuestionDto.fromDomain(question).domain;

    expect(restored.text, question.text);
    expect(restored.answer, question.answer);
    expect(restored.media, media);
    expect(restored.media?.imageBytes, [0, 1, 127, 255]);
  });

  test('round-trips a managed audio ID without persisting its source path', () {
    const media = QuestionMedia.audio(
      fileName: 'clip.mp3',
      audioFileId: 'managed-id.mp3',
    );
    final question = Question(text: 'Question', answer: 'Answer', media: media);

    final restored = QuestionDto.fromDomain(question).domain;

    expect(restored.media, media);
    expect(restored.media?.sourcePath, isNull);
    expect(restored.media?.audioFileId, 'managed-id.mp3');
  });

  test('round-trips a managed video ID without persisting its source path', () {
    const media = QuestionMedia.video(
      fileName: 'clip.mp4',
      videoFileId: 'managed-id.mp4',
    );
    final question = Question(text: 'Question', answer: 'Answer', media: media);

    final restored = QuestionDto.fromDomain(question).domain;

    expect(restored.text, question.text);
    expect(restored.answer, question.answer);
    expect(restored.media, media);
    expect(restored.media?.sourcePath, isNull);
    expect(restored.media?.videoFileId, 'managed-id.mp4');
  });
}
