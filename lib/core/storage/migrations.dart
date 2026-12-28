import 'package:drift/drift.dart';

MigrationStrategy migrations(
  GeneratedDatabase db,
  TableInfo<Table, dynamic> sessions,
  GeneratedColumn title,
) => MigrationStrategy(
  onUpgrade: (m, from, to) async {
    if (from < 2) {
      await db.customStatement('PRAGMA foreign_keys = OFF');
      await db.transaction(() async {
        await m.alterTable(TableMigration(sessions, newColumns: [title]));
        final violations = await db
            .customSelect('PRAGMA foreign_key_check')
            .get();
        if (violations.isNotEmpty) {
          throw StateError('Session migration violated a foreign key');
        }
      });
    }
  },
  beforeOpen: (_) => db.customStatement('PRAGMA foreign_keys = ON'),
);
