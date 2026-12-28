import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:hayooo/core/privacy/privacy_shield.dart';

/// Android [PrivacyShield] backed by the native `id.hayooo.app/privacy`
/// [MethodChannel].
final class AndroidPrivacyShield implements PrivacyShield {
  const new({this._channel = const MethodChannel(channelName)});

  static const String channelName = 'id.hayooo.app/privacy';
  static const String methodSetProtected = 'setProtected';

  final MethodChannel _channel;

  @override
  Future<void> setProtected({required bool enabled}) async {
    try {
      await _channel.invokeMethod<void>(methodSetProtected, <String, Object>{
        'enabled': enabled,
      });
    } on MissingPluginException {
      // Gracefully ignore on non-Android platforms or unit test harnesses.
      debugPrint('Privacy channel unavailable.');
    } on PlatformException {
      // Never log sensitive game state or exception details that might leak
      // context; fall back cleanly to in-app privacy curtain protection.
      debugPrint('Privacy protection toggle failed.');
    }
  }
}
