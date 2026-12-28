/// Platform privacy protection adapter for sensitive round screens.
abstract interface class PrivacyShield {
  /// Enables or disables platform-level window privacy protection.
  Future<void> setProtected({required bool enabled});
}

/// No-op [PrivacyShield] implementation for tests and unsupported platforms.
final class NoopPrivacyShield implements PrivacyShield {
  const new();

  @override
  Future<void> setProtected({required bool enabled}) async {}
}
