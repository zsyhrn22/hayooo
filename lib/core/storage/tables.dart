import 'package:drift/drift.dart';

@DataClassName('BankVersion')
class BankMeta extends Table {
  IntColumn get id => integer()();
  IntColumn get version => integer()();
  @override
  Set<Column<Object>> get primaryKey => {id};
  @override
  List<String> get customConstraints => ['CHECK(id = 1)'];
}

@DataClassName('CategoryRow')
@TableIndex(name: 'category_access', columns: {#enabled, #access, #position})
class Categories extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get position => integer()();
  TextColumn get access => text()();
  BoolColumn get enabled => boolean()();
  @override
  Set<Column<Object>> get primaryKey => {id};
  @override
  List<String> get customConstraints => [
    "CHECK(access IN ('free', 'premium'))",
  ];
}

@DataClassName('PairRow')
@TableIndex(name: 'category_pairs', columns: {#categoryId, #enabled})
class WordPairs extends Table {
  TextColumn get id => text()();
  TextColumn get categoryId =>
      text().references(Categories, #id, onDelete: KeyAction.restrict)();
  TextColumn get wordA => text()();
  TextColumn get wordB => text()();
  TextColumn get difficulty => text()();
  BoolColumn get enabled => boolean()();
  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('PlayerRow')
class Players extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get seatOrder => integer().nullable().unique()();
  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Sessions extends Table {
  TextColumn get id => text()();
  IntColumn get singleton => integer().nullable().unique()();
  TextColumn get title => text().withDefault(const Constant(''))();
  IntColumn get revision => integer()();
  TextColumn get setupStep => text()();
  TextColumn get configJson => text()();
  IntColumn get timerSeconds => integer()();
  TextColumn get categoryMode => text()();
  IntColumn get completedRounds => integer()();
  @override
  Set<Column<Object>> get primaryKey => {id};
  @override
  List<String> get customConstraints => [
    'CHECK(singleton = 1)',
    'CHECK(timer_seconds IN (0, 10, 15, 20))',
  ];
}

class SessionCategories extends Table {
  TextColumn get sessionId =>
      text().references(Sessions, #id, onDelete: KeyAction.cascade)();
  TextColumn get categoryId =>
      text().references(Categories, #id, onDelete: KeyAction.restrict)();
  @override
  Set<Column<Object>> get primaryKey => {sessionId, categoryId};
}

class SessionPlayers extends Table {
  TextColumn get sessionId =>
      text().references(Sessions, #id, onDelete: KeyAction.cascade)();
  TextColumn get playerId =>
      text().references(Players, #id, onDelete: KeyAction.restrict)();
  IntColumn get seatOrder => integer().nullable()();
  IntColumn get total => integer().withDefault(const Constant(0))();
  IntColumn get wins => integer().withDefault(const Constant(0))();
  IntColumn get bonus => integer().withDefault(const Constant(0))();
  @override
  Set<Column<Object>> get primaryKey => {sessionId, playerId};
  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {sessionId, seatOrder},
  ];
}

@TableIndex(name: 'session_status', columns: {#sessionId, #status})
class Rounds extends Table {
  TextColumn get id => text()();
  TextColumn get sessionId =>
      text().references(Sessions, #id, onDelete: KeyAction.cascade)();
  IntColumn get attempt => integer()();
  TextColumn get pairId =>
      text().references(WordPairs, #id, onDelete: KeyAction.restrict)();
  BoolColumn get aIsOriginal => boolean()();
  BoolColumn get jesterUsesSimilarWord =>
      boolean().withDefault(const Constant(false))();
  TextColumn get status => text()();
  TextColumn get winner => text().nullable()();
  @override
  Set<Column<Object>> get primaryKey => {id};
  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {sessionId, attempt},
    {sessionId, id},
  ];
  @override
  List<String> get customConstraints => [
    "CHECK(status IN ('playing', 'finished', 'cancelled'))",
  ];
}

class ActiveRounds extends Table {
  TextColumn get sessionId =>
      text().references(Sessions, #id, onDelete: KeyAction.cascade)();
  TextColumn get roundId => text().unique()();
  TextColumn get phase => text()();
  IntColumn get nextSeat => integer()();
  @ReferenceName('asSpeaker')
  TextColumn get speakerId =>
      text().references(Players, #id, onDelete: KeyAction.restrict)();
  @ReferenceName('asCandidate')
  TextColumn get candidateId => text().nullable().references(
    Players,
    #id,
    onDelete: KeyAction.restrict,
  )();
  IntColumn get remainingMs => integer().nullable()();
  IntColumn get snapshotVersion => integer()();
  @override
  Set<Column<Object>> get primaryKey => {sessionId};
  @override
  List<String> get customConstraints => [
    '''
    FOREIGN KEY (session_id, round_id) REFERENCES
    rounds(session_id, id) ON DELETE CASCADE''',
  ];
}

class RoundPlayers extends Table {
  TextColumn get roundId =>
      text().references(Rounds, #id, onDelete: KeyAction.cascade)();
  TextColumn get playerId =>
      text().references(Players, #id, onDelete: KeyAction.restrict)();
  IntColumn get seatOrder => integer()();
  TextColumn get role => text()();
  @override
  Set<Column<Object>> get primaryKey => {roundId, playerId};
  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {roundId, seatOrder},
  ];
}

@DataClassName('TurnRow')
class Turns extends Table {
  TextColumn get roundId =>
      text().references(Rounds, #id, onDelete: KeyAction.cascade)();
  IntColumn get seq => integer()();
  TextColumn get pickedId => text()();
  TextColumn get pulledId => text().nullable()();
  @override
  Set<Column<Object>> get primaryKey => {roundId, seq};
  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {roundId, pickedId},
  ];
  @override
  List<String> get customConstraints => [
    '''
    FOREIGN KEY (round_id, picked_id) REFERENCES
    round_players(round_id, player_id) ON DELETE CASCADE''',
    '''
    FOREIGN KEY (round_id, pulled_id) REFERENCES
    round_players(round_id, player_id) ON DELETE CASCADE''',
  ];
}

@TableIndex(name: 'player_scores', columns: {#playerId, #roundId})
class RoundScores extends Table {
  TextColumn get roundId => text()();
  TextColumn get playerId => text()();
  BoolColumn get won => boolean()();
  IntColumn get base => integer()();
  IntColumn get survival => integer()();
  IntColumn get clean => integer()();
  IntColumn get pull => integer()();
  @override
  Set<Column<Object>> get primaryKey => {roundId, playerId};
  @override
  List<String> get customConstraints => [
    '''
    FOREIGN KEY (round_id, player_id) REFERENCES
    round_players(round_id, player_id) ON DELETE CASCADE''',
  ];
}

class UsedWordPairs extends Table {
  TextColumn get sessionId =>
      text().references(Sessions, #id, onDelete: KeyAction.cascade)();
  TextColumn get pairId =>
      text().references(WordPairs, #id, onDelete: KeyAction.restrict)();
  @override
  Set<Column<Object>> get primaryKey => {sessionId, pairId};
}
