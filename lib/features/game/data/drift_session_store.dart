import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:hayooo/core/storage/database.dart';
import 'package:hayooo/features/game/application/session_store.dart';
import 'package:hayooo/features/game/application/word_bank_repository.dart';
import 'package:hayooo/features/game/data/word_identity.dart';
import 'package:hayooo/features/game/domain/round_state.dart';
import 'package:hayooo/features/game/domain/types.dart';

part 'session_reader.dart';
part 'bank_sync.dart';

/// Session switches and all game writes are atomic.
final class DriftSessionStore implements SessionStore, WordBankRepository {
  new(this._db);

  final HayoooDatabase _db;

  /// Import a validated bundle at startup and again before a new deal if
  /// an active round prevented the earlier upgrade.
  Future<void> syncBank(WordBankBundle bundle) =>
      _db.transaction(() => _db.importBank(bundle));

  @override
  Future<WordBankBundle> readBundle() => _db.transaction(_db.readBank);

  @override
  Future<SessionSnapshot> load() => _db.transaction(() async {
    final session = await _current();
    return await _db.readSession(session);
  });

  @override
  Future<SessionScoreboard?> loadSessionScoreboard(String id) =>
      _db.transaction(() async {
        final saved = await (_db.select(
          _db.sessions,
        )..where((session) => session.id.equals(id))).getSingleOrNull();
        if (saved == null) return null;
        return SessionScoreboard.fromSnapshot(await _db.readSession(saved));
      });

  Future<Session?> _selected() => (_db.select(
    _db.sessions,
  )..where((s) => s.singleton.equals(1))).getSingleOrNull();

  Future<Session> _current() async => await _selected() ?? await _create(0);

  Future<Session> _create(int revision, {String title = ''}) async {
    final row = Session(
      id: 'session-${DateTime.now().microsecondsSinceEpoch}-$revision',
      singleton: 1,
      title: title,
      revision: revision,
      setupStep: SetupStep.players.name,
      configJson: 'null',
      timerSeconds: TimerDuration.seconds15.seconds,
      categoryMode: CategoryMode.random.name,
      completedRounds: 0,
    );
    await _db.into(_db.sessions).insert(row);
    return row;
  }

  @override
  Future<List<SessionItem>> listSessions() async {
    final rows = await _db
        .customSelect(
          'SELECT s.id, s.title, s.singleton, s.completed_rounds, '
          '(SELECT count(*) FROM session_players p '
          'WHERE p.session_id = s.id AND p.seat_order IS NOT NULL) AS players, '
          'EXISTS(SELECT 1 FROM active_rounds a WHERE a.session_id = s.id) '
          'AS has_round '
          'FROM sessions s ORDER BY s.singleton DESC, s.revision DESC',
        )
        .get();
    return [
      for (final row in rows)
        if (row.read<String>('title').isNotEmpty ||
            row.read<int>('players') > 0 ||
            row.read<int>('completed_rounds') > 0)
          (
            id: row.read<String>('id'),
            title: row.read<String>('title'),
            isCurrent: row.readNullable<int>('singleton') == 1,
            hasRound: row.read<int>('has_round') == 1,
            playerCount: row.read<int>('players'),
            completedRounds: row.read<int>('completed_rounds'),
          ),
    ];
  }

  Future<int> _nextRevision() async {
    final row = await _db
        .customSelect(
          'SELECT coalesce(max(revision), 0) + 1 AS revision FROM sessions',
        )
        .getSingle();
    return row.read<int>('revision');
  }

  Future<void> _unselect() async {
    final current = await _selected();
    if (current == null) return;
    if (current.title.isEmpty && current.revision == 0) {
      await (_db.delete(
        _db.sessions,
      )..where((s) => s.id.equals(current.id))).go();
      return;
    }
    await (_db.update(_db.sessions)..where((s) => s.id.equals(current.id)))
        .write(const SessionsCompanion(singleton: Value(null)));
  }

  @override
  Future<void> createSession(String title) => _db.transaction(() async {
    final revision = await _nextRevision();
    await _unselect();
    await _create(revision, title: title);
  });

  Future<void> _select(String id, int revision) async {
    final updated =
        await (_db.update(_db.sessions)..where((s) => s.id.equals(id))).write(
          SessionsCompanion(
            singleton: const Value(1),
            revision: Value(revision),
          ),
        );
    if (updated != 1) throw Violation.invalidPhase;
  }

  @override
  Future<void> selectSession(String id) => _db.transaction(() async {
    if ((await _selected())?.id == id) return;
    final revision = await _nextRevision();
    await _unselect();
    await _select(id, revision);
  });

  @override
  Future<void> renameSession(String id, String title) async {
    final updated =
        await (_db.update(_db.sessions)..where((s) => s.id.equals(id))).write(
          SessionsCompanion(title: Value(title)),
        );
    if (updated != 1) throw Violation.invalidPhase;
  }

  Future<void> _delete(String id) async {
    await (_db.delete(_db.sessions)..where((s) => s.id.equals(id))).go();
    await _deleteUnusedPlayers();
  }

  Future<void> _deleteUnusedPlayers() => _db.customStatement(
    'DELETE FROM players WHERE NOT EXISTS (SELECT 1 FROM session_players '
    'WHERE player_id = players.id)',
  );

  @override
  Future<void> deleteSession(String id) => _db.transaction(() async {
    final wasSelected = (await _selected())?.id == id;
    final revision = await _nextRevision();
    await _delete(id);
    if (!wasSelected) return;
    final next =
        await (_db.select(_db.sessions)
              ..orderBy([(s) => OrderingTerm.desc(s.revision)])
              ..limit(1))
            .getSingleOrNull();
    if (next == null) {
      await _create(revision);
    } else {
      await _select(next.id, revision);
    }
  });

  Future<Session> _claim(int expectedRevision, {bool active = false}) async {
    final session = await _current();
    final changed =
        await (_db.update(_db.sessions)..where(
              (s) =>
                  s.id.equals(session.id) & s.revision.equals(expectedRevision),
            ))
            .write(SessionsCompanion(revision: Value(expectedRevision + 1)));
    if (changed != 1) throw Violation.staleRevision;
    if ((await _db.activeFor(session.id) != null) != active) {
      throw Violation.invalidPhase;
    }
    return session;
  }

  @override
  Future<void> saveSetup({
    required int expectedRevision,
    required List<Player> players,
    RoleConfig? config,
    TimerDuration timer = TimerDuration.seconds15,
    SetupStep setupStep = SetupStep.players,
    CategoryMode categoryMode = CategoryMode.random,
    Set<String> selectedCategoryIds = const {},
  }) => _db.transaction(() async {
    final session = await _claim(expectedRevision);
    await (_db.update(
      _db.sessions,
    )..where((s) => s.id.equals(session.id))).write(
      SessionsCompanion(
        configJson: Value(
          jsonEncode(
            config == null
                ? null
                : {
                    'total': config.total,
                    'vampire': config.vampire,
                    'phantom': config.phantom,
                    'jester': config.jester,
                    'reaper': config.reaper,
                  },
          ),
        ),
        timerSeconds: Value(timer.seconds),
        setupStep: Value(setupStep.name),
        categoryMode: Value(categoryMode.name),
      ),
    );
    await (_db.delete(
      _db.sessionCategories,
    )..where((c) => c.sessionId.equals(session.id))).go();
    // Release all seats first so a swap cannot collide with a unique key.
    await (_db.update(_db.sessionPlayers)
          ..where((p) => p.sessionId.equals(session.id)))
        .write(const SessionPlayersCompanion(seatOrder: Value(null)));
    await _db.batch((batch) {
      for (final player in players) {
        batch
          ..insert(
            _db.players,
            PlayerRow(id: player.id, name: player.name),
            onConflict: DoUpdate(
              (_) => PlayersCompanion(name: Value(player.name)),
            ),
          )
          ..insert(
            _db.sessionPlayers,
            SessionPlayersCompanion.insert(
              sessionId: session.id,
              playerId: player.id,
              seatOrder: Value(player.seat),
            ),
            onConflict: DoUpdate(
              (_) => SessionPlayersCompanion(seatOrder: Value(player.seat)),
            ),
          );
      }
      for (final id in selectedCategoryIds) {
        batch.insert(
          _db.sessionCategories,
          SessionCategory(sessionId: session.id, categoryId: id),
        );
      }
    });
  });

  @override
  Future<void> commitRoundStart(
    RoundState next, {
    Set<String> clearUsed = const {},
  }) => _db.transaction(() async {
    final session = await _claim(next.revision - 1);
    final last = await _db.lastAttempt(session.id);
    if (next.phase != RoundPhase.dealClosed ||
        next.nextSeat != 0 ||
        next.config != _parseConfig(session) ||
        next.timer.seconds != session.timerSeconds ||
        !sameItems(next.players, await _db.roster(session.id))) {
      throw Violation.invalidPhase;
    }
    final pair = await (_db.select(
      _db.wordPairs,
    )..where((p) => p.id.equals(next.pair.id) & p.enabled)).getSingleOrNull();
    final category =
        await (_db.select(_db.categories)
              ..where((c) => c.id.equals(next.category.id) & c.enabled))
            .getSingleOrNull();
    if (pair == null ||
        category == null ||
        _pair(pair) != next.pair ||
        _category(category) != next.category ||
        (last?.status == 'cancelled' && last?.pairId == next.pair.id)) {
      throw Violation.invalidPair;
    }
    if (clearUsed.isNotEmpty) {
      await (_db.delete(_db.usedWordPairs)..where(
            (u) => u.sessionId.equals(session.id) & u.pairId.isIn(clearUsed),
          ))
          .go();
    }
    await _db
        .into(_db.usedWordPairs)
        .insert(UsedWordPair(sessionId: session.id, pairId: next.pair.id));
    await _db
        .into(_db.rounds)
        .insert(
          Round(
            id: next.id,
            sessionId: session.id,
            attempt: (last?.attempt ?? 0) + 1,
            pairId: next.pair.id,
            aIsOriginal: next.aIsOriginal,
            jesterUsesSimilarWord: next.jesterUsesSimilarWord,
            status: 'playing',
          ),
        );
    await _db.batch((batch) {
      for (final player in next.players) {
        batch.insert(
          _db.roundPlayers,
          RoundPlayer(
            roundId: next.id,
            playerId: player.id,
            seatOrder: player.seat,
            role: next.roles[player.id]!.name,
          ),
        );
      }
    });
    await _db
        .into(_db.activeRounds)
        .insert(
          ActiveRound(
            sessionId: session.id,
            roundId: next.id,
            phase: next.phase.name,
            nextSeat: next.nextSeat,
            speakerId: next.firstSpeaker,
            snapshotVersion: 1,
          ),
        );
  });

  Future<void> _move(
    String sessionId,
    RoundState next,
    int? remainingMs,
  ) async {
    final count =
        await (_db.update(_db.activeRounds)..where(
              (a) =>
                  a.sessionId.equals(sessionId) &
                  a.roundId.equals(next.id) &
                  a.phase.equals(RoundPhase.roundResult.name).not(),
            ))
            .write(
              ActiveRoundsCompanion(
                phase: Value(next.phase.name),
                nextSeat: Value(next.nextSeat),
                speakerId: Value(next.currentSpeaker),
                candidateId: Value(next.candidate),
                remainingMs: Value(remainingMs),
              ),
            );
    if (count != 1) throw Violation.invalidPhase;
  }

  @override
  Future<void> commitTransition(RoundState next, {int? remainingMs}) =>
      _db.transaction(() async {
        if (const {
          RoundPhase.roundResult,
          RoundPhase.setup,
          RoundPhase.sessionScoreboard,
          RoundPhase.cancelled,
        }.contains(next.phase)) {
          throw Violation.invalidPhase;
        }
        final session = await _claim(next.revision - 1, active: true);
        await _move(session.id, next, remainingMs);
        if (next.phase == RoundPhase.revealRole ||
            next.phase == RoundPhase.revealPulledRole) {
          final turn = next.turns.last;
          await _db
              .into(_db.turns)
              .insertOnConflictUpdate(
                TurnRow(
                  roundId: next.id,
                  seq: next.turns.length - 1,
                  pickedId: turn.picked,
                  pulledId: turn.pulled,
                ),
              );
          await (_db.update(_db.rounds)..where((r) => r.id.equals(next.id)))
              .write(RoundsCompanion(winner: Value(next.winner?.name)));
        }
      });

  @override
  Future<void> commitRoundFinish(
    RoundState next,
    RoundResult result,
  ) => _db.transaction(() async {
    if (next.phase != RoundPhase.roundResult ||
        result.roundId != next.id ||
        next.winner != result.winner) {
      throw Violation.invalidPhase;
    }
    final round = await (_db.select(
      _db.rounds,
    )..where((r) => r.id.equals(next.id))).getSingleOrNull();
    if (round?.status == 'finished') return;
    final session = await _claim(next.revision - 1, active: true);
    await _move(session.id, next, null);
    final count =
        await (_db.update(_db.rounds)
              ..where((r) => r.id.equals(next.id) & r.status.equals('playing')))
            .write(
              RoundsCompanion(
                status: const Value('finished'),
                winner: Value(result.winner.name),
              ),
            );
    if (count != 1 || result.scores.length != next.players.length) {
      throw Violation.invalidPhase;
    }
    await _db.batch((batch) {
      for (final score in result.scores) {
        batch.insert(
          _db.roundScores,
          RoundScore(
            roundId: next.id,
            playerId: score.playerId,
            won: score.won,
            base: score.base,
            survival: score.survival,
            clean: score.clean,
            pull: score.pull,
          ),
        );
        final p = _db.sessionPlayers;
        batch.update(
          p,
          SessionPlayersCompanion.custom(
            total: p.total + Constant(score.total),
            wins: p.wins + Constant(score.won ? 1 : 0),
            bonus: p.bonus + Constant(score.bonus),
          ),
          where: (row) =>
              row.sessionId.equals(session.id) &
              row.playerId.equals(score.playerId),
        );
      }
    });
    await (_db.update(
      _db.sessions,
    )..where((s) => s.id.equals(session.id))).write(
      SessionsCompanion(completedRounds: Value(session.completedRounds + 1)),
    );
  });

  @override
  Future<void> cancelRound(int expectedRevision) => _db.transaction(() async {
    final session = await _claim(expectedRevision, active: true);
    final active = await _db.activeFor(session.id);
    if (active == null) throw Violation.invalidPhase;
    final count =
        await (_db.update(_db.rounds)..where(
              (r) => r.id.equals(active.roundId) & r.status.equals('playing'),
            ))
            .write(
              const RoundsCompanion(
                status: Value('cancelled'),
                winner: Value(null),
              ),
            );
    if (count != 1) throw Violation.invalidPhase;
    await (_db.delete(
      _db.activeRounds,
    )..where((a) => a.sessionId.equals(session.id))).go();
    await (_db.delete(
      _db.roundPlayers,
    )..where((p) => p.roundId.equals(active.roundId))).go();
  });

  @override
  Future<void> clearActivePointer(int expectedRevision) =>
      _db.transaction(() async {
        final session = await _claim(expectedRevision, active: true);
        final removed =
            await (_db.delete(_db.activeRounds)..where(
                  (a) =>
                      a.sessionId.equals(session.id) &
                      a.phase.equals(RoundPhase.roundResult.name),
                ))
                .go();
        if (removed != 1) throw Violation.invalidPhase;
      });

  @override
  Future<void> resetSessionKeepPlayers(int expectedRevision) => _db.transaction(
    () async {
      final current = await _claim(expectedRevision);
      final players = await _db.roster(current.id);
      await (_db.delete(
        _db.sessions,
      )..where((s) => s.id.equals(current.id))).go();
      final session = await _create(expectedRevision + 1, title: current.title);
      await _db.batch((batch) {
        for (final player in players) {
          batch.insert(
            _db.sessionPlayers,
            SessionPlayersCompanion.insert(
              sessionId: session.id,
              playerId: player.id,
              seatOrder: Value(player.seat),
            ),
          );
        }
      });
      await _deleteUnusedPlayers();
    },
  );
}
