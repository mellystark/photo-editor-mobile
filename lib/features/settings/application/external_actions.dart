import 'package:flutter/services.dart';

import '../../../core/config/app_links.dart';

class ExternalActions {
  const ExternalActions();

  static const MethodChannel _channel = MethodChannel('analog_lab/media');

  Future<void> sendFeedback({
    required String applicationVersion,
    required String platformVersion,
  }) {
    return _channel.invokeMethod<void>('sendFeedback', <String, Object>{
      'subject': 'Analog Lab geri bildirim',
      'body':
          'Uygulama: Analog Lab $applicationVersion\n'
          'Platform: $platformVersion\n\n'
          'Geri bildiriminiz:\n',
    });
  }

  Future<void> openStoreListing() {
    return _channel.invokeMethod<void>('openStoreListing', <String, Object>{
      'marketUri': AppLinks.playStoreUri,
      'webUrl': AppLinks.playStoreWebUrl,
    });
  }
}
