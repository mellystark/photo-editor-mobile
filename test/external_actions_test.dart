import 'package:analog_lab/core/config/app_links.dart';
import 'package:analog_lab/features/settings/application/external_actions.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const MethodChannel channel = MethodChannel('analog_lab/media');

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test(
    'Play Store adresleri tek config kaynağından platforma gönderilir',
    () async {
      MethodCall? captured;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            captured = call;
            return null;
          });

      await const ExternalActions().openStoreListing();

      expect(captured?.method, 'openStoreListing');
      expect(captured?.arguments, <String, Object>{
        'marketUri': AppLinks.playStoreUri,
        'webUrl': AppLinks.playStoreWebUrl,
      });
      expect(AppLinks.playStoreUri, contains(AppLinks.applicationId));
      expect(AppLinks.playStoreWebUrl, contains(AppLinks.applicationId));
    },
  );

  test(
    'geri bildirim alıcı uydurmadan sürüm ve platform bağlamı taşır',
    () async {
      MethodCall? captured;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            captured = call;
            return null;
          });

      await const ExternalActions().sendFeedback(
        applicationVersion: '1.0.0+1',
        platformVersion: 'Android test',
      );

      expect(captured?.method, 'sendFeedback');
      final Map<Object?, Object?> arguments =
          captured?.arguments as Map<Object?, Object?>;
      expect(arguments['subject'], 'Analog Lab geri bildirim');
      expect(arguments['body'], contains('1.0.0+1'));
      expect(arguments['body'], contains('Android test'));
      expect(arguments.containsKey('recipient'), isFalse);
    },
  );
}
