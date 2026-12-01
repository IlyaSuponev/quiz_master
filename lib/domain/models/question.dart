import 'package:flutter/foundation.dart';
import 'package:quiz_master/domain/models/model.dart';

class Question extends Model {
  const Question({
    super.id = 0,
    required this.text,
    required this.answer,
    this.media,
  });

  final String text;
  final String answer;
  final QuestionMedia? media;

  Question copy({
    int? id,
    String? text,
    String? answer,
    QuestionMedia? Function()? mediaGenerator,
  }) => Question(
    id: id ?? this.id,
    text: text ?? this.text,
    answer: answer ?? this.answer,
    media: mediaGenerator == null ? media : mediaGenerator(),
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Question &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          text == other.text &&
          answer == other.answer &&
          media == other.media;

  @override
  int get hashCode => Object.hash(runtimeType, id, text, answer, media);

  @override
  String toString() =>
      "Question(id: $id, text: $text, answer: $answer, media: $media)";
}

enum QuestionMediaType { image, video, audio }

class QuestionMedia {
  const QuestionMedia.image({required this.fileName, required Uint8List bytes})
    : type = QuestionMediaType.image,
      imageBytes = bytes,
      videoFileId = null,
      audioFileId = null,
      sourcePath = null;

  const QuestionMedia.video({required this.fileName, required this.videoFileId})
    : type = QuestionMediaType.video,
      imageBytes = null,
      sourcePath = null,
      audioFileId = null;

  const QuestionMedia.videoSource({
    required this.fileName,
    required this.sourcePath,
  }) : type = QuestionMediaType.video,
       imageBytes = null,
       videoFileId = null,
       audioFileId = null;

  const QuestionMedia.audio({required this.fileName, required this.audioFileId})
    : type = QuestionMediaType.audio,
      imageBytes = null,
      videoFileId = null,
      sourcePath = null;

  const QuestionMedia.audioSource({
    required this.fileName,
    required this.sourcePath,
  }) : type = QuestionMediaType.audio,
       imageBytes = null,
       videoFileId = null,
       audioFileId = null;

  final QuestionMediaType type;
  final String fileName;
  final Uint8List? imageBytes;
  final String? videoFileId;
  final String? audioFileId;

  /// Set only while a newly picked audio or video is waiting to be imported.
  final String? sourcePath;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QuestionMedia &&
          type == other.type &&
          fileName == other.fileName &&
          listEquals(imageBytes, other.imageBytes) &&
          videoFileId == other.videoFileId &&
          audioFileId == other.audioFileId &&
          sourcePath == other.sourcePath;

  @override
  int get hashCode => Object.hash(
    type,
    fileName,
    Object.hashAll(imageBytes ?? const []),
    videoFileId,
    audioFileId,
    sourcePath,
  );

  @override
  String toString() => 'QuestionMedia(type: $type, fileName: $fileName)';
}
