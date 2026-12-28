import 'package:flutter_test/flutter_test.dart';
import 'package:hayooo/core/audio/sound_engine.dart';

void main() {
  test(
    'SoundController maps routes to music tracks, ducks, and pauses',
    () async {
      final engine = NoopSoundEngine();
      final controller = SoundController(engine);
      addTearDown(controller.dispose);
      await Future<void>.delayed(Duration.zero);

      controller.updateForRoute('/');
      expect(engine.lastTrack, HayoooMusicTrack.lounge);
      expect(engine.lastVolume, 0.40);

      controller.updateForRoute('/round/deal');
      expect(engine.lastTrack, HayoooMusicTrack.tension);
      expect(engine.lastVolume, 0.36);

      controller.updateForRoute('/round/table');
      expect(engine.lastTrack, HayoooMusicTrack.lounge);
      expect(engine.lastVolume, 0.24);

      controller.updateForRoute('/round/reveal/jester-win');
      expect(engine.lastTrack, HayoooMusicTrack.lounge);
      expect(engine.lastVolume, 0.16);

      controller.playSfx(HayoooSfx.cardPass);
      expect(engine.playedSfx, [HayoooSfx.cardPass]);

      controller.setAppPaused(paused: true);
      expect(engine.lastPaused, isTrue);
      controller.playSfx(HayoooSfx.timerTick);
      expect(engine.playedSfx, [HayoooSfx.cardPass]);

      controller
        ..setAppPaused(paused: false)
        ..toggle();
      expect(controller.isEnabled, isFalse);
      expect(engine.enabled, isFalse);
      controller.playSfx(HayoooSfx.eliminate);
      expect(engine.playedSfx, [HayoooSfx.cardPass]);
    },
  );
}
