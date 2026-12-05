import 'package:flutter/services.dart';

class DownloadService {
  static const _channel = MethodChannel('sarebscanner/downloads');

  static Future<String> saveToDownloads({
    required String sourcePath,
    required String fileName,
    required String mimeType,
  }) async {
    final savedPath = await _channel.invokeMethod<String>('saveToDownloads', {
      'sourcePath': sourcePath,
      'fileName': fileName,
      'mimeType': mimeType,
    });

    if (savedPath == null || savedPath.isEmpty) {
      throw PlatformException(
        code: 'save_failed',
        message: 'File tidak dapat disimpan ke folder Download.',
      );
    }

    return savedPath;
  }
}
