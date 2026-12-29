import 'package:flutter_test/flutter_test.dart';
import 'package:hayooo/app/theme.dart';
import 'package:hayooo/core/copy/app_strings.dart';
import 'package:hayooo/features/game/domain/types.dart';
import 'package:hayooo/features/game/presentation/cancel_sheet.dart';
import 'package:hayooo/features/game/presentation/confirm_target_screen.dart';
import 'package:hayooo/features/game/presentation/deal_screen.dart';
import 'package:hayooo/features/game/presentation/eliminate_sheet.dart';
import 'package:hayooo/features/game/presentation/reaper_screen.dart';
import 'package:hayooo/features/game/presentation/reveal_screen.dart';
import 'package:hayooo/features/game/presentation/secret_card.dart';
import 'package:hayooo/features/game/presentation/table_screen.dart';
import 'package:hayooo/features/game/presentation/win_screen.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(Widget child) {
  return MaterialApp(theme: buildHayoooTheme(), home: child);
}

void _usePhoneViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

const List<TableSeat> _seats = <TableSeat>[
  TableSeat(playerId: 'p1', name: 'Ayu', seat: 0, isActive: true),
  TableSeat(playerId: 'p2', name: 'Budi', seat: 1, isActive: true),
  TableSeat(
    playerId: 'p3',
    name: 'Cici',
    seat: 2,
    isActive: false,
    revealedRole: Role.mortal,
  ),
];

void main() {
  testWidgets('DealScreen hides advance CTA while closed and shows when open', (
    tester,
  ) async {
    _usePhoneViewport(tester);
    var advanced = false;

    await tester.pumpWidget(
      _wrap(
        DealScreen(
          playerName: 'Ayu',
          nextPlayerName: 'Budi',
          seatNumber: 1,
          totalPlayers: 5,
          isLastPlayer: false,
          isOpen: false,
          onRevealCommitted: () {},
          onAdvance: () async => advanced = true,
          onBackToHome: () {},
        ),
      ),
    );
    expect(find.text(AppStrings.passToNext('Budi')), findsOneWidget);
    ElevatedButton advanceBtn() => tester.widget<ElevatedButton>(
      find.ancestor(
        of: find.text(AppStrings.passToNext('Budi')),
        matching: find.byType(ElevatedButton),
      ),
    );
    expect(advanceBtn().onPressed, isNull);

    await tester.pumpWidget(
      _wrap(
        DealScreen(
          playerName: 'Ayu',
          nextPlayerName: 'Budi',
          seatNumber: 1,
          totalPlayers: 5,
          isLastPlayer: false,
          isOpen: false,
          cardWasDealt: true,
          onRevealCommitted: () {},
          onAdvance: () async => advanced = true,
          onBackToHome: () {},
        ),
      ),
    );
    expect(advanceBtn().onPressed, isNotNull);

    await tester.pumpWidget(
      _wrap(
        DealScreen(
          playerName: 'Ayu',
          nextPlayerName: 'Budi',
          seatNumber: 1,
          totalPlayers: 5,
          isLastPlayer: false,
          isOpen: true,
          revealedContent: const SecretCardContent(word: 'Kopi', note: ''),
          onRevealCommitted: () {},
          onAdvance: () async => advanced = true,
          onBackToHome: () {},
        ),
      ),
    );
    expect(find.text('Kopi'), findsOneWidget);
    expect(find.text(AppStrings.passToNext('Budi')), findsOneWidget);

    await tester.tap(find.text(AppStrings.passToNext('Budi')));
    expect(advanced, isTrue);

    await tester.tap(find.byTooltip(AppStrings.back));
    await tester.pumpAndSettle();
    expect(find.text('Kopi'), findsNothing);
  });

  testWidgets('TableScreen renders active, time-up, and off timer modes', (
    tester,
  ) async {
    _usePhoneViewport(tester);
    await tester.pumpWidget(
      _wrap(
        TableScreen(
          seats: _seats,
          firstSpeakerName: 'Ayu',
          timerDuration: TimerDuration.seconds15,
          remainingMs: 9000,
          isTimerRunning: true,
          onToggleTimer: () {},
          onResetTimer: () {},
          onSelectOut: () {},
          onCancelRound: () {},
          onBackToHome: () {},
        ),
      ),
    );
    expect(find.text('00:09'), findsOneWidget);
    expect(find.byTooltip(AppStrings.tableTimerPause), findsOneWidget);
    expect(find.text(AppStrings.tableTimerPause), findsNothing);

    await tester.pumpWidget(
      _wrap(
        TableScreen(
          seats: _seats,
          firstSpeakerName: 'Ayu',
          timerDuration: TimerDuration.seconds15,
          remainingMs: 0,
          isTimerRunning: false,
          onToggleTimer: () {},
          onResetTimer: () {},
          onSelectOut: () {},
          onCancelRound: () {},
          onBackToHome: () {},
        ),
      ),
    );
    expect(find.text('00:00'), findsOneWidget);
    expect(find.text(AppStrings.tableTimeUpTitle), findsOneWidget);
    expect(find.byTooltip(AppStrings.tableTimerStart), findsNothing);
    expect(find.byTooltip(AppStrings.tableTimerPrepare), findsOneWidget);
    expect(find.text(AppStrings.tableTimerPrepare), findsNothing);
    expect(find.byTooltip(AppStrings.roundOptions), findsOneWidget);
    expect(find.text(AppStrings.tableCancelRoundAction), findsNothing);

    await tester.pumpWidget(
      _wrap(
        TableScreen(
          seats: _seats,
          firstSpeakerName: 'Ayu',
          timerDuration: TimerDuration.off,
          remainingMs: 0,
          isTimerRunning: false,
          onToggleTimer: () {},
          onResetTimer: () {},
          onSelectOut: () {},
          onCancelRound: () {},
          onBackToHome: () {},
        ),
      ),
    );
    expect(find.text(AppStrings.tableActiveCount(2)), findsOneWidget);
    expect(find.text('00:00'), findsNothing);
    expect(find.text('Ayu'), findsOneWidget);
    expect(
      find.bySemanticsLabel(AppStrings.tableSeatCurrentSemantics('Ayu')),
      findsOneWidget,
    );
    expect(find.text(AppStrings.tableOutPlayersHeader), findsNothing);

    var nextTapped = false;
    await tester.pumpWidget(
      _wrap(
        TableScreen(
          seats: _seats,
          firstSpeakerName: 'Ayu',
          timerDuration: TimerDuration.seconds15,
          remainingMs: 9000,
          isTimerRunning: true,
          onToggleTimer: () {},
          onResetTimer: () {},
          onNextSpeaker: () => nextTapped = true,
          onSelectOut: () {},
          onCancelRound: () {},
          onBackToHome: () {},
        ),
      ),
    );
    expect(find.text(AppStrings.tableNextSpeakerCta), findsNothing);
    await tester.tap(find.byTooltip(AppStrings.tableNextSpeakerCta));
    expect(nextTapped, isTrue);
  });

  testWidgets(
    'ten seats fit the compact orbit and large text puts controls first',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final seats = [
        for (var i = 0; i < 10; i++)
          TableSeat(
            playerId: 'p$i',
            name: 'Nama $i',
            seat: i,
            isActive: i != 4,
            revealedRole: i == 4 ? Role.vampire : null,
          ),
      ];
      Widget table(double scale) => _wrap(
        MediaQuery(
          data: MediaQueryData(
            size: const Size(320, 640),
            textScaler: TextScaler.linear(scale),
          ),
          child: TableScreen(
            seats: seats,
            firstSpeakerName: 'Nama 1',
            timerDuration: TimerDuration.seconds15,
            remainingMs: 9200,
            isTimerRunning: false,
            onToggleTimer: () {},
            onResetTimer: () {},
            onNextSpeaker: () {},
            onSelectOut: () {},
            onCancelRound: () {},
            onBackToHome: () {},
          ),
        ),
      );

      await tester.pumpWidget(table(1));
      final positions = [
        for (final seat in seats)
          tester.getRect(find.byKey(ValueKey(seat.playerId))),
      ];
      final timer = tester.getCenter(find.text('00:10'));
      expect(positions.first.center.dy, lessThan(timer.dy));
      expect(positions[5].center.dy, greaterThan(timer.dy));
      for (var i = 0; i < positions.length; i++) {
        expect(positions[i].left, greaterThanOrEqualTo(16));
        expect(positions[i].right, lessThanOrEqualTo(304));
        for (final previous in positions.take(i)) {
          expect(positions[i].overlaps(previous), isFalse);
        }
      }
      expect(find.bySemanticsLabel('Nama 1, giliran clue'), findsOneWidget);
      expect(find.bySemanticsLabel('Nama 4, Vampire gugur'), findsOneWidget);

      await tester.pumpWidget(table(2));
      final eliminatedName = tester.widget<Text>(find.text('Nama 4'));
      expect(
        eliminatedName.style?.decoration,
        isNot(TextDecoration.lineThrough),
      );

      final next = find.byTooltip(AppStrings.tableNextSpeakerCta);
      expect(next.hitTestable(), findsOneWidget);
      expect(
        tester.getBottomLeft(next).dy,
        lessThan(tester.getTopLeft(find.text('Nama 0')).dy),
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('EliminateScreen keeps out players unselectable and struck', (
    tester,
  ) async {
    _usePhoneViewport(tester);
    String? chosen;
    await tester.pumpWidget(
      _wrap(
        EliminateScreen(
          seats: _seats,
          onSelectPlayer: (id) => chosen = id,
          onBack: () {},
        ),
      ),
    );

    final ciciText = tester.widget<Text>(find.text('Cici'));
    expect(ciciText.style?.decoration, TextDecoration.lineThrough);

    await tester.tap(find.text('Budi'));
    expect(chosen, 'p2');
  });

  testWidgets('RevealScreen P34 states pulled Jester does not win', (
    tester,
  ) async {
    _usePhoneViewport(tester);
    await tester.pumpWidget(
      _wrap(
        RevealScreen(
          playerName: 'Dodi',
          role: Role.jester,
          wasPulledByReaper: true,
          onNext: () {},
        ),
      ),
    );
    expect(find.text(AppStrings.revealPulledJesterBody), findsOneWidget);

    for (final (role, expected) in [
      (Role.mortal, 'Mortal gugur.'),
      (Role.vampire, 'Vampire gugur.'),
      (Role.phantom, 'Phantom gugur.'),
      (Role.jester, 'Jester gugur.'),
      (Role.reaper, 'Reaper gugur.'),
    ]) {
      await tester.pumpWidget(
        _wrap(RevealScreen(playerName: 'Dodi', role: role, onNext: () {})),
      );
      expect(find.text(expected), findsOneWidget);
    }
  });

  testWidgets('ReaperScreen enforces target pull without skip', (tester) async {
    _usePhoneViewport(tester);
    String? target;
    await tester.pumpWidget(
      _wrap(
        ReaperScreen(
          reaperName: 'Eka',
          targetCandidates: _seats.where((seat) => seat.isActive).toList(),
          onSelectTarget: (id) => target = id,
        ),
      ),
    );
    expect(find.text('Lewati'), findsNothing);
    await tester.tap(find.text('Ayu'));
    expect(target, 'p1');
  });

  testWidgets('WinScreen omits hardcoded points across all variants', (
    tester,
  ) async {
    _usePhoneViewport(tester);
    for (final moment in WinMoment.values) {
      await tester.pumpWidget(
        _wrap(WinScreen(moment: moment, onViewResult: () {})),
      );
      expect(find.textContaining('poin'), findsNothing);
      expect(find.textContaining('+'), findsNothing);
    }
  });

  testWidgets('Target confirmation exposes clear confirm and cancel actions', (
    tester,
  ) async {
    _usePhoneViewport(tester);
    var confirmed = false;
    var cancelled = false;
    await tester.pumpWidget(
      _wrap(
        ConfirmTargetScreen(
          playerName: 'Budi',
          isReaperPull: true,
          onConfirm: () => confirmed = true,
          onCancel: () => cancelled = true,
        ),
      ),
    );
    await tester.tap(find.text(AppStrings.reaperPullCta('Budi')));
    expect(confirmed, isTrue);
    await tester.tap(find.text(AppStrings.cancel));
    expect(cancelled, isTrue);
  });

  testWidgets('Round cancellation explains what happens to previous scores', (
    tester,
  ) async {
    _usePhoneViewport(tester);
    bool? cancelled;
    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async =>
                  cancelled = await showCancelRoundSheet(context),
              child: const Text('Buka opsi'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Buka opsi'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining(AppStrings.cancelRoundScoreSafeNote),
      findsOneWidget,
    );
    await tester.tap(find.text(AppStrings.cancelRoundConfirmCta));
    await tester.pumpAndSettle();
    expect(cancelled, isTrue);
  });
}
