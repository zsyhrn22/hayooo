import 'package:flutter_test/flutter_test.dart';
import 'package:hayooo/app/lifecycle.dart';
import 'package:hayooo/core/privacy/privacy_shield.dart';
import 'package:hayooo/core/time/clock.dart';
import 'package:hayooo/features/game/application/round_controller.dart';
import 'package:hayooo/features/game/application/round_view.dart';
import 'package:hayooo/features/game/application/session_store.dart';
import 'package:hayooo/features/game/domain/commands.dart';
import 'package:hayooo/features/game/domain/composition.dart';
import 'package:hayooo/features/game/domain/random_source.dart';
import 'package:hayooo/features/game/domain/round_engine.dart';
import 'package:hayooo/features/game/domain/types.dart';
import 'package:material_ui/material_ui.dart';

class _RecordingPrivacyShield implements PrivacyShield {
  final List<bool> calls = <bool>[];

  @override
  Future<void> setProtected({required bool enabled}) async {
    calls.add(enabled);
  }
}

class _FixedRandom implements RandomSource {
  @override
  int nextInt(int upperExclusive) => 0;
}

class _FakeClock implements Clock {
  @override
  Duration elapsed() => Duration.zero;

  @override
  DateTime nowUtc() => DateTime.utc(2026, 12, 27);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'conceals card on inactive/paused, shows P06, skips on billing',
    () async {
      final shield = _RecordingPrivacyShield();
      final store = InMemorySessionStore();
      const players = <Player>[
        Player(id: 'p1', name: 'Ayu', seat: 0),
        Player(id: 'p2', name: 'Budi', seat: 1),
        Player(id: 'p3', name: 'Cici', seat: 2),
      ];
      final config = preset(3);
      await store.saveSetup(
        expectedRevision: 0,
        players: players,
        config: config,
      );
      final controller = RoundController(
        engine: RoundEngine(_FixedRandom()),
        store: store,
        clock: _FakeClock(),
      );
      final bank = WordBankBundle(
        version: 1,
        categories: const <Category>[
          Category(
            id: 'makanan-minuman',
            name: 'Makanan & Minuman',
            premium: false,
            position: 1,
          ),
        ],
        pairs: const <WordPair>[
          WordPair(
            id: 'mm-001',
            categoryId: 'makanan-minuman',
            a: 'Kopi',
            b: 'Teh',
            level: Level.sedang,
          ),
        ],
      );

      var onPremium = false;
      final guard = HayoooLifecycleGuard(
        privacyShield: shield,
        roundController: controller,
        isPremiumRoute: () => onPremium,
      );
      addTearDown(guard.dispose);
      addTearDown(controller.dispose);

      expect(
        await controller.startRound(id: 'r1', bank: bank, premium: false),
        isTrue,
      );
      expect(shield.calls.last, isTrue);

      expect(
        await controller.dispatch(
          OpenCard(expectedRevision: controller.revision),
        ),
        isTrue,
      );
      expect(controller.view, isA<DealOpenView>());

      // Inactive during deal conceals card immediately.
      guard.didChangeAppLifecycleState(AppLifecycleState.inactive);
      expect(controller.view, isA<DealConsumedView>());

      // Paused during deal raises P06 privacy curtain with name only.
      guard.didChangeAppLifecycleState(AppLifecycleState.paused);
      expect(guard.showCurtain, isTrue);
      expect(guard.curtainPlayerName, isNotNull);

      guard.dismissCurtain();
      expect(guard.showCurtain, isFalse);

      // Billing route ignores inactive/paused when not in deal phase.
      await controller.dispatch(
        CancelRound(expectedRevision: controller.revision),
      );
      onPremium = true;
      guard
        ..notifyRouteChanged()
        ..didChangeAppLifecycleState(AppLifecycleState.inactive)
        ..didChangeAppLifecycleState(AppLifecycleState.paused);
      expect(guard.showCurtain, isFalse);
    },
  );
}
