import 'package:flutter/services.dart';

class DeviceSettingsService {
  const DeviceSettingsService();

  static const MethodChannel _channel = MethodChannel('analog_lab/media');

  Future<void> openAppSettings() {
    return _channel.invokeMethod<void>('openAppSettings');
  }
}
