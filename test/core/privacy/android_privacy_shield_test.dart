import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hayooo/core/privacy/android_privacy_shield.dart';
import 'package:hayooo/core/privacy/privacy_shield.dart';
import 'package:hayooo/core/time/clock.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel(AndroidPrivacyShield.channelName);

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  group('AndroidPrivacyShield', () {
    test(
      'invokes setProtected with enabled flag on platform channel',
      () async {
        final calls = <MethodCall>[];
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, (call) async {
              calls.add(call);
              return null;
            });

        const shield = AndroidPrivacyShield();
        await shield.setProtected(enabled: true);
        await shield.setProtected(enabled: false);

        expect(calls, hasLength(2));
        expect(calls[0].method, AndroidPrivacyShield.methodSetProtected);
        expect(calls[0].arguments, <String, Object>{'enabled': true});
        expect(calls[1].method, AndroidPrivacyShield.methodSetProtected);
        expect(calls[1].arguments, <String, Object>{'enabled': false});
      },
    );

    test('gracefully catches MissingPluginException', () async {
      // No handler registered => platform throws MissingPluginException.
      const shield = AndroidPrivacyShield();
      await expectLater(shield.setProtected(enabled: true), completes);
    });

    test('gracefully catches PlatformException', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (_) async {
            throw PlatformException(
              code: 'UNAVAILABLE',
              message: 'No active activity',
            );
          });

      const shield = AndroidPrivacyShield();
      await expectLater(shield.setProtected(enabled: true), completes);
    });
  });

  group('NoopPrivacyShield', () {
    test('completes without invoking platform channel', () async {
      const shield = NoopPrivacyShield();
      await expectLater(shield.setProtected(enabled: true), completes);
      await expectLater(shield.setProtected(enabled: false), completes);
    });
  });

  group('SystemClock', () {
    test('returns UTC timestamps and monotonic elapsed duration', () async {
      final clock = SystemClock();
      final now = clock.nowUtc();
      expect(now.isUtc, isTrue);

      final first = clock.elapsed();
      await Future<void>.delayed(const Duration(milliseconds: 5));
      final second = clock.elapsed();
      expect(second, greaterThanOrEqualTo(first));
    });
  });
}
