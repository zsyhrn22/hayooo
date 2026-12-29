part of 'drift_session_store.dart';

RoleConfig? _parseConfig(Session session) {
  final json = jsonDecode(session.configJson) as Map<String, dynamic>?;
  if (json == null) return null;
  return RoleConfig(
    total: json['total'] as int,
    vampire: json['vampire'] as int,
    phantom: json['phantom'] as int,
    jester: json['jester'] as int,
    reaper: json['reaper'] as int,
  );
}

Never _invalid() => throw StateError('Inconsistent session snapshot');

extension _SessionReader on HayoooDatabase {
  Future<ActiveRound?> activeFor(String id) => (select(
    activeRounds,
  )..where((a) => a.sessionId.equals(id))).getSingleOrNull();

  Future<Round?> lastAttempt(String id) =>
      (select(rounds)
            ..where((r) => r.sessionId.equals(id))
            ..orderBy([(r) => OrderingTerm.desc(r.attempt)])
            ..limit(1))
          .getSingleOrNull();

  Future<List<TypedResult>> _sessionPlayers(String id) =>
      (select(sessionPlayers).join([
              innerJoin(players, players.id.equalsExp(sessionPlayers.playerId)),
            ])
            ..where(sessionPlayers.sessionId.equals(id))
            ..orderBy([OrderingTerm.asc(sessionPlayers.seatOrder)]))
          .get();

  List<Player> _seatedPlayers(List<TypedResult> rows) => [
    for (final row in rows)
      if (row.readTable(sessionPlayers).seatOrder case final seat?)
        Player(
          id: row.readTable(players).id,
          name: row.readTable(players).name,
          seat: seat,
        ),
  ];

  Future<List<Player>> roster(String id) async =>
      _seatedPlayers(await _sessionPlayers(id));

  Future<SessionSnapshot> readSession(Session session) async {
    final id = session.id;
    final pointer = await activeFor(id);
    final latest = await lastAttempt(id);
    final selected = await (select(
      sessionCategories,
    )..where((c) => c.sessionId.equals(id))).get();
    final used = await (select(
      usedWordPairs,
    )..where((p) => p.sessionId.equals(id))).get();
    final rows = await _sessionPlayers(id);
    final participants = _seatedPlayers(rows);
    final timer = TimerDuration.values.firstWhere(
      (t) => t.seconds == session.timerSeconds,
    );
    final config = _parseConfig(session);
    final results = <RoundResult>[];
    RoundState? active;
    if (latest?.status == 'playing' && pointer?.roundId != latest?.id) {
      _invalid();
    }

    // Read history in a fixed number of queries, preserving each deal's
    // original seat order even after a later roster edit.
    final roundIds = selectOnly(rounds)
      ..addColumns([rounds.id])
      ..where(rounds.sessionId.equals(id));
    final seats =
        await (select(roundPlayers)
              ..where((p) => p.roundId.isInQuery(roundIds))
              ..orderBy([(p) => OrderingTerm.asc(p.seatOrder)]))
            .get();
    final roles = <String, Map<String, Role>>{};
    for (final seat in seats) {
      (roles[seat.roundId] ??= {})[seat.playerId] = Role.values.byName(
        seat.role,
      );
    }
    final scores = <(String, String), ScoreDelta>{};
    for (final row in await (select(
      roundScores,
    )..where((p) => p.roundId.isInQuery(roundIds))).get()) {
      scores[(row.roundId, row.playerId)] = ScoreDelta(
        playerId: row.playerId,
        won: row.won,
        base: row.base,
        survival: row.survival,
        clean: row.clean,
        pull: row.pull,
      );
    }

    final deals =
        await (select(rounds).join([
                innerJoin(wordPairs, wordPairs.id.equalsExp(rounds.pairId)),
                innerJoin(
                  categories,
                  categories.id.equalsExp(wordPairs.categoryId),
                ),
              ])
              ..where(
                rounds.sessionId.equals(id) &
                    rounds.status.equals('cancelled').not(),
              )
              ..orderBy([OrderingTerm.asc(rounds.attempt)]))
            .get();
    for (final deal in deals) {
      final round = deal.readTable(rounds);
      final assigned = roles[round.id] ?? _invalid();
      final pair = _pair(deal.readTable(wordPairs));
      final category = _category(deal.readTable(categories));
      final winner = round.winner == null
          ? null
          : Faction.values.byName(round.winner!);
      if (round.status == 'finished') {
        results.add(
          RoundResult(
            roundId: round.id,
            winner: winner ?? _invalid(),
            original: round.aIsOriginal ? pair.a : pair.b,
            similar: round.aIsOriginal ? pair.b : pair.a,
            category: category,
            roles: assigned,
            scores: [
              for (final id in assigned.keys)
                scores[(round.id, id)] ?? _invalid(),
            ],
          ),
        );
      }
      if (pointer == null || pointer.roundId != round.id) continue;
      final phase = RoundPhase.values.byName(pointer.phase);
      if (pointer.snapshotVersion != 1 ||
          (phase == RoundPhase.roundResult) != (round.status == 'finished') ||
          !sameItems(
            assigned.keys.toList(),
            participants.map((p) => p.id).toList(),
          ) ||
          !assigned.containsKey(pointer.speakerId) ||
          pointer.nextSeat < 0 ||
          pointer.nextSeat > participants.length ||
          (phase == RoundPhase.dealOpen && pointer.nextSeat == 0) ||
          ((phase == RoundPhase.dealClosed ||
                  phase == RoundPhase.dealPeeking) &&
              pointer.nextSeat == participants.length)) {
        _invalid();
      }
      final history =
          await (select(turns)
                ..where((t) => t.roundId.equals(round.id))
                ..orderBy([(t) => OrderingTerm.asc(t.seq)]))
              .get();
      active = RoundState(
        id: round.id,
        revision: session.revision,
        phase: phase,
        players: participants,
        config: config ?? _invalid(),
        timer: timer,
        pair: pair,
        category: category,
        aIsOriginal: round.aIsOriginal,
        jesterUsesSimilarWord: round.jesterUsesSimilarWord,
        roles: assigned,
        firstSpeaker: pointer.speakerId,
        nextSeat: pointer.nextSeat,
        candidate: pointer.candidateId,
        winner: winner,
        turns: [
          for (final t in history) Turn(picked: t.pickedId, pulled: t.pulledId),
        ],
      );
    }
    if (results.length != session.completedRounds ||
        (pointer != null && active == null)) {
      _invalid();
    }
    return SessionSnapshot(
      sessionId: session.id,
      title: session.title,
      sessionRevision: session.revision,
      players: participants,
      playerNames: {
        for (final row in rows)
          row.readTable(players).id: row.readTable(players).name,
      },
      setupStep: SetupStep.values.byName(session.setupStep),
      config: config,
      timer: timer,
      categoryMode: CategoryMode.values.byName(session.categoryMode),
      selectedCategoryIds: {for (final row in selected) row.categoryId},
      activeRound: active,
      remainingMs: pointer?.remainingMs,
      completedResults: results,
      usedPairIds: {for (final row in used) row.pairId},
      cancelledPairId: latest?.status == 'cancelled' ? latest?.pairId : null,
    );
  }
}
