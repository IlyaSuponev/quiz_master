import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

class VideoFileStorage {
  VideoFileStorage({
    Uuid? uuid,
    Future<Directory> Function()? supportDirectoryProvider,
  }) : _uuid = uuid ?? const Uuid(),
       _supportDirectoryProvider =
           supportDirectoryProvider ?? getApplicationSupportDirectory;

  static final VideoFileStorage instance = VideoFileStorage();

  static const _supportedExtensions = {
    'avi',
    'm4v',
    'mkv',
    'mov',
    'mp4',
    'webm',
  };

  final Uuid _uuid;
  final Future<Directory> Function() _supportDirectoryProvider;

  Future<String> importVideo({
    required String sourcePath,
    required String fileName,
  }) async {
    final extension = fileName.contains('.')
        ? fileName.split('.').last.toLowerCase()
        : '';
    if (!_supportedExtensions.contains(extension)) {
      throw FormatException('Unsupported video extension: $extension');
    }

    final directory = await _mediaDirectory();
    final fileId = '${_uuid.v4()}.$extension';
    final destination = File(_join(directory.path, fileId));
    final temporary = File(_join(directory.path, '.$fileId.importing'));

    try {
      await File(sourcePath).copy(temporary.path);
      await temporary.rename(destination.path);
      return fileId;
    } catch (_) {
      if (await temporary.exists()) await temporary.delete();
      rethrow;
    }
  }

  Future<String> resolveVideo(String fileId) async {
    if (!_isValidFileId(fileId)) {
      throw const FormatException('Invalid video asset ID');
    }
    final file = File(_join((await _mediaDirectory()).path, fileId));
    if (!await file.exists()) {
      throw FileSystemException('Video file is missing', file.path);
    }
    return file.path;
  }

  Future<void> deleteVideo(String fileId) async {
    if (!_isValidFileId(fileId)) return;
    final file = File(_join((await _mediaDirectory()).path, fileId));
    if (await file.exists()) await file.delete();
  }

  Future<Directory> _mediaDirectory() async {
    final supportDirectory = await _supportDirectoryProvider();
    final directory = Directory(
      _join(_join(supportDirectory.path, 'quiz_master'), 'media'),
    );
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    return directory;
  }

  bool _isValidFileId(String fileId) =>
      RegExp(r'^[0-9a-fA-F-]{36}\.(avi|m4v|mkv|mov|mp4|webm)$')
          .hasMatch(fileId);

  String _join(String parent, String child) =>
      '$parent${Platform.pathSeparator}$child';
}
