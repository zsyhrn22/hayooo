import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:hayooo/core/storage/migrations.dart';
import 'package:hayooo/core/storage/tables.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [
    BankMeta,
    Categories,
    WordPairs,
    Players,
    Sessions,
    SessionCategories,
    SessionPlayers,
    Rounds,
    ActiveRounds,
    RoundPlayers,
    Turns,
    RoundScores,
    UsedWordPairs,
  ],
)
class HayoooDatabase extends _$HayoooDatabase {
  new([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'hayooo'));

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => migrations(
    this,
    sessions,
    sessions.title,
    rounds,
    rounds.jesterUsesSimilarWord,
  );
}
