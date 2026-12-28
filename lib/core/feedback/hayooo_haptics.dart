import 'package:flutter/services.dart';

/// Tactile haptic cues for key tabletop moments.
abstract final class HayoooHaptics {
  static Future<void> cardPeek() => HapticFeedback.selectionClick();
  static Future<void> cardReveal() => HapticFeedback.mediumImpact();
  static Future<void> cardPass() => HapticFeedback.lightImpact();
  static Future<void> eliminate() => HapticFeedback.heavyImpact();
  static Future<void> reveal() => HapticFeedback.mediumImpact();
  static Future<void> timeUp() async {
    await HapticFeedback.mediumImpact();
    await Future<void>.delayed(const Duration(milliseconds: 90));
    await HapticFeedback.lightImpact();
  }

  static Future<void> win() async {
    await HapticFeedback.mediumImpact();
    await Future<void>.delayed(const Duration(milliseconds: 110));
    await HapticFeedback.mediumImpact();
  }
}
