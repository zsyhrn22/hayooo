import 'package:drift/drift.dart';

MigrationStrategy migrations(
  GeneratedDatabase db,
  TableInfo<Table, dynamic> sessions,
  GeneratedColumn title,
  TableInfo<Table, dynamic> rounds,
  GeneratedColumn jesterUsesSimilarWord,
) => MigrationStrategy(
  onUpgrade: (m, from, to) async {
    if (from < 2) {
      await db.customStatement('PRAGMA foreign_keys = OFF');
    }
    await db.transaction(() async {
      if (from < 2) {
        await m.alterTable(TableMigration(sessions, newColumns: [title]));
      }
      if (from < 3) {
        await m.addColumn(rounds, jesterUsesSimilarWord);
      }
      if (from < 2) {
        final violations = await db
            .customSelect('PRAGMA foreign_key_check')
            .get();
        if (violations.isNotEmpty) {
          throw StateError('Session migration violated a foreign key');
        }
      }
    });
  },
  beforeOpen: (_) => db.customStatement('PRAGMA foreign_keys = ON'),
);
