import 'package:flutter/services.dart';

class StoredExportService {
  const StoredExportService();

  static const MethodChannel _channel = MethodChannel('analog_lab/media');

  Future<void> share(String path, String format) {
    return _channel.invokeMethod<void>('shareStored', <String, String>{
      'path': path,
      'mimeType': format.toUpperCase() == 'PNG' ? 'image/png' : 'image/jpeg',
    });
  }
}
