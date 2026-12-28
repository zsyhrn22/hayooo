part of 'drift_session_store.dart';

Category _category(CategoryRow row) => Category(
  id: row.id,
  name: row.name,
  position: row.position,
  premium: row.access == 'premium',
);

WordPair _pair(PairRow row) => WordPair(
  id: row.id,
  categoryId: row.categoryId,
  a: row.wordA,
  b: row.wordB,
  level: Level.values.byName(row.difficulty),
);

extension _BankSync on HayoooDatabase {
  Future<void> importBank(WordBankBundle bundle) async {
    final current = await select(bankMeta).getSingleOrNull();
    if ((current?.version ?? 0) >= bundle.version) return;
    // Keep the entire prior version coherent until the next sync after play.
    if (await (select(activeRounds)..limit(1)).getSingleOrNull() != null) {
      return;
    }
    // The saved A/B direction refers to these exact positions. Reusing an
    // ID for different words (even swapping A and B) would rewrite history.
    final existing = {
      for (final row in await select(wordPairs).get()) row.id: row,
    };
    for (final pair in bundle.pairs) {
      final old = existing[pair.id];
      if (old != null &&
          (normalizeWord(old.wordA) != normalizeWord(pair.a) ||
              normalizeWord(old.wordB) != normalizeWord(pair.b))) {
        throw Violation.invalidPair;
      }
    }
    await update(categories)
        .write(const CategoriesCompanion(enabled: Value(false)));
    await update(wordPairs)
        .write(const WordPairsCompanion(enabled: Value(false)));
    await batch((batch) {
      batch
        ..insertAllOnConflictUpdate(categories, [
          for (final c in bundle.categories)
            CategoryRow(
              id: c.id,
              name: c.name,
              position: c.position,
              access: c.premium ? 'premium' : 'free',
              enabled: true,
            ),
        ])
        ..insertAllOnConflictUpdate(wordPairs, [
          for (final p in bundle.pairs)
            PairRow(
              id: p.id,
              categoryId: p.categoryId,
              wordA: p.a,
              wordB: p.b,
              difficulty: p.level.name,
              enabled: true,
            ),
        ]);
    });
    await into(bankMeta)
        .insertOnConflictUpdate(BankVersion(id: 1, version: bundle.version));
  }

  Future<WordBankBundle> readBank() async {
    final version = await select(bankMeta).getSingleOrNull();
    if (version == null) throw Violation.noEligiblePair;
    final groups =
        await (select(categories)
              ..where((c) => c.enabled)
              ..orderBy([(c) => OrderingTerm.asc(c.position)]))
            .get();
    final pairs = await (select(wordPairs)..where((p) => p.enabled)).get();
    return WordBankBundle(
      version: version.version,
      categories: groups.map(_category).toList(),
      pairs: pairs.map(_pair).toList(),
    );
  }
}
