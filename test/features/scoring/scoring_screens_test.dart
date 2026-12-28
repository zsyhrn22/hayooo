import 'package:flutter_test/flutter_test.dart';
import 'package:hayooo/app/theme.dart';
import 'package:hayooo/core/copy/app_strings.dart';
import 'package:hayooo/features/game/domain/types.dart';
import 'package:hayooo/features/scoring/presentation/reset_sheet.dart';
import 'package:hayooo/features/scoring/presentation/result_screen.dart';
import 'package:hayooo/features/scoring/presentation/scoreboard_screen.dart';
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

void main() {
  testWidgets('ResultScreen P37 shows clean win, words, and score breakdown', (
    tester,
  ) async {
    _usePhoneViewport(tester);
    final result = RoundResult(
      roundId: 'r1',
      winner: Faction.good,
      original: 'Kopi',
      similar: 'Teh',
      category: const Category(
        id: 'makanan-minuman',
        name: 'Makanan & Minuman',
        premium: false,
        position: 1,
      ),
      roles: const <String, Role>{
        'p1': Role.mortal,
        'p2': Role.reaper,
        'p3': Role.vampire,
      },
      scores: const <ScoreDelta>[
        ScoreDelta(
          playerId: 'p1',
          won: true,
          base: 100,
          survival: 0,
          clean: 40,
          pull: 0,
        ),
        ScoreDelta(
          playerId: 'p2',
          won: true,
          base: 100,
          survival: 0,
          clean: 40,
          pull: 50,
        ),
        ScoreDelta(
          playerId: 'p3',
          won: false,
          base: 0,
          survival: 20,
          clean: 0,
          pull: 0,
        ),
      ],
    );

    await tester.pumpWidget(
      _wrap(
        ResultScreen(
          result: result,
          players: const <Player>[
            Player(id: 'p1', name: 'Ayu', seat: 0),
            Player(id: 'p2', name: 'Budi', seat: 1),
            Player(id: 'p3', name: 'Cici', seat: 2),
          ],
          onNextRound: () {},
          onOpenScoreboard: () {},
          onBackToHome: () {},
        ),
      ),
    );

    expect(find.text('Mortal menang'), findsOneWidget);
    expect(find.text('Kopi'), findsOneWidget);
    expect(find.text('Teh'), findsOneWidget);
    expect(find.text('+190 poin'), findsOneWidget);
    expect(find.textContaining(AppStrings.bonusCleanWin), findsWidgets);
    expect(find.textContaining(AppStrings.bonusAccuratePull), findsOneWidget);
  });

  testWidgets('ScoreboardScreen P40 empty state and P39 shared rank', (
    tester,
  ) async {
    _usePhoneViewport(tester);
    var reset = false;
    await tester.pumpWidget(
      _wrap(
        ScoreboardScreen(
          summary: SessionSummary(
            sessionId: 's1',
            completedRounds: 0,
            standings: const <Standing>[],
          ),
          playerNames: const <String, String>{},
          onBack: () {},
          onPlayAgain: () {},
          onResetSession: () {},
        ),
      ),
    );
    expect(find.text(AppStrings.scoreboardEmptyTitle), findsOneWidget);

    await tester.pumpWidget(
      _wrap(
        ScoreboardScreen(
          summary: SessionSummary(
            sessionId: 's1',
            completedRounds: 2,
            standings: const <Standing>[
              Standing(playerId: 'p1', total: 240, wins: 2, bonus: 40, rank: 1),
              Standing(playerId: 'p2', total: 240, wins: 2, bonus: 40, rank: 1),
            ],
          ),
          sessionTitle: 'Jumat Malam',
          playerNames: const <String, String>{'p1': 'Ayu', 'p2': 'Budi'},
          onBack: () {},
          onPlayAgain: () {},
          onResetSession: () => reset = true,
        ),
      ),
    );
    expect(find.text('1'), findsNWidgets(2));
    expect(find.text('+240 poin'), findsNWidgets(2));
    expect(find.text('Jumat Malam'), findsOneWidget);
    expect(find.text(AppStrings.nextRoundCta), findsOneWidget);
    expect(find.text(AppStrings.scoreboardResetSessionCta), findsNothing);

    await tester.tap(find.byTooltip(AppStrings.sessionOptions('Jumat Malam')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.scoreboardResetSessionCta));
    await tester.pumpAndSettle();
    expect(reset, isTrue);
  });

  testWidgets('showResetSessionSheet confirms roster preservation copy', (
    tester,
  ) async {
    _usePhoneViewport(tester);
    bool? result;
    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                result = await showResetSessionSheet(context);
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.resetSessionBody), findsOneWidget);
    await tester.tap(find.text(AppStrings.resetSessionConfirmCta));
    await tester.pumpAndSettle();
    expect(result, isTrue);
  });
}
