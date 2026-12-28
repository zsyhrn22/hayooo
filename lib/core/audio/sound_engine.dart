import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Looping ambient soundtrack beds bundled offline in Android `res/raw/`.
enum HayoooMusicTrack { none, lounge, tension }

/// Low-latency sound effects bundled offline in Android `res/raw/`.
enum HayoooSfx {
  cardPeek('card_peek'),
  cardPass('card_pass'),
  timerTick('timer_tick'),
  timerEnd('timer_end'),
  eliminate('eliminate'),
  revealGood('reveal_good'),
  revealDark('reveal_dark'),
  winGood('win_good'),
  winDark('win_dark'),
  winJester('win_jester');

  new(this.wireName);
  final String wireName;
}

/// Platform audio adapter interface.
abstract interface class SoundEngine {
  Future<bool> loadEnabled();
  Future<void> setEnabled({required bool enabled});
  Future<void> setMusic(HayoooMusicTrack track, {required double volume});
  Future<void> playSfx(HayoooSfx sfx, {double volume = 1});
  Future<void> setPaused({required bool paused});
}

/// No-op implementation for tests and non-Android hosts.
final class NoopSoundEngine implements SoundEngine {
  new({this.enabled = true});

  bool enabled;
  HayoooMusicTrack lastTrack = HayoooMusicTrack.none;
  double lastVolume = 0;
  bool lastPaused = false;
  final List<HayoooSfx> playedSfx = <HayoooSfx>[];

  @override
  Future<bool> loadEnabled() async => enabled;

  @override
  Future<void> setEnabled({required bool enabled}) async {
    this.enabled = enabled;
  }

  @override
  Future<void> setMusic(
    HayoooMusicTrack track, {
    required double volume,
  }) async {
    lastTrack = track;
    lastVolume = volume;
  }

  @override
  Future<void> playSfx(HayoooSfx sfx, {double volume = 1}) async {
    if (enabled) playedSfx.add(sfx);
  }

  @override
  Future<void> setPaused({required bool paused}) async {
    lastPaused = paused;
  }
}

/// Android [SoundEngine] backed by `id.hayooo.app/audio` [MethodChannel].
final class AndroidSoundEngine implements SoundEngine {
  const new({this._channel = const MethodChannel(channelName)});

  static const String channelName = 'id.hayooo.app/audio';

  final MethodChannel _channel;

  @override
  Future<bool> loadEnabled() async {
    try {
      return await _channel.invokeMethod<bool>('isEnabled') ?? true;
    } on MissingPluginException {
      return true;
    } on PlatformException {
      return true;
    }
  }

  @override
  Future<void> setEnabled({required bool enabled}) async {
    try {
      await _channel.invokeMethod<void>('setEnabled', <String, Object>{
        'enabled': enabled,
      });
    } on MissingPluginException {
      // Ignore outside Android.
    } on PlatformException {
      // Ignore transient audio service failures.
    }
  }

  @override
  Future<void> setMusic(
    HayoooMusicTrack track, {
    required double volume,
  }) async {
    try {
      await _channel.invokeMethod<void>('setMusic', <String, Object>{
        'track': track.name,
        'volume': volume.clamp(0.0, 1.0),
      });
    } on MissingPluginException {
      // Ignore outside Android.
    } on PlatformException {
      // Ignore transient audio service failures.
    }
  }

  @override
  Future<void> playSfx(HayoooSfx sfx, {double volume = 1}) async {
    try {
      await _channel.invokeMethod<void>('playSfx', <String, Object>{
        'name': sfx.wireName,
        'volume': volume.clamp(0.0, 1.0),
      });
    } on MissingPluginException {
      // Ignore outside Android.
    } on PlatformException {
      // Ignore transient audio service failures.
    }
  }

  @override
  Future<void> setPaused({required bool paused}) async {
    try {
      await _channel.invokeMethod<void>('setPaused', <String, Object>{
        'paused': paused,
      });
    } on MissingPluginException {
      // Ignore outside Android.
    } on PlatformException {
      // Ignore transient audio service failures.
    }
  }
}

/// Manages mute persistence, route-aware ambient music, ducking, and SFX.
final class SoundController extends ChangeNotifier {
  new(this._engine) {
    unawaited(_hydrate());
  }

  final SoundEngine _engine;
  bool _enabled = true;
  bool _paused = false;
  bool _disposed = false;
  HayoooMusicTrack _track = HayoooMusicTrack.none;
  double _volume = 0;

  bool get isEnabled => _enabled;

  Future<void> _hydrate() async {
    final stored = await _engine.loadEnabled();
    if (_disposed) return;
    _enabled = stored;
    if (!_enabled) {
      unawaited(_engine.setMusic(HayoooMusicTrack.none, volume: 0));
    } else if (_track != HayoooMusicTrack.none && !_paused) {
      unawaited(_engine.setMusic(_track, volume: _volume));
    }
    notifyListeners();
  }

  void toggle() {
    _enabled = !_enabled;
    unawaited(_engine.setEnabled(enabled: _enabled));
    if (_enabled) {
      if (_track != HayoooMusicTrack.none && !_paused) {
        unawaited(_engine.setMusic(_track, volume: _volume));
      }
      unawaited(_engine.playSfx(HayoooSfx.cardPeek, volume: 0.55));
    }
    notifyListeners();
  }

  void updateForRoute(String path) {
    final (HayoooMusicTrack track, double volume) = switch (path) {
      '/splash' => (HayoooMusicTrack.none, 0.0),
      '/round/table' => (HayoooMusicTrack.lounge, 0.24),
      '/round/deal' ||
      '/round/eliminate' ||
      '/round/reveal' ||
      '/round/reveal/target' ||
      '/round/reveal/reaper' => (HayoooMusicTrack.tension, 0.36),
      '/round/reveal/jester-win' ||
      '/round/win/mortal' ||
      '/round/win/vampire' ||
      '/round/win/phantom' ||
      '/round/win/reaper' ||
      '/round/result' => (HayoooMusicTrack.lounge, 0.16),
      _ => (HayoooMusicTrack.lounge, 0.40),
    };
    if (track == _track && (_volume - volume).abs() < 0.005) {
      return;
    }
    _track = track;
    _volume = volume;
    if (_enabled && !_paused) {
      unawaited(_engine.setMusic(track, volume: volume));
    }
  }

  void playSfx(HayoooSfx sfx, {double volume = 1}) {
    if (!_enabled || _paused) return;
    unawaited(_engine.playSfx(sfx, volume: volume));
  }

  void setAppPaused({required bool paused}) {
    if (_paused == paused) return;
    _paused = paused;
    unawaited(_engine.setPaused(paused: paused));
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_engine.setMusic(HayoooMusicTrack.none, volume: 0));
    super.dispose();
  }
}
