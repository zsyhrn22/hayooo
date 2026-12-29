// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $BankMetaTable extends BankMeta
    with TableInfo<$BankMetaTable, BankVersion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BankMetaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, version];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bank_meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<BankVersion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BankVersion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BankVersion(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
    );
  }

  @override
  $BankMetaTable createAlias(String alias) {
    return $BankMetaTable(attachedDatabase, alias);
  }
}

class BankVersion extends DataClass implements Insertable<BankVersion> {
  final int id;
  final int version;
  const BankVersion({required this.id, required this.version});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['version'] = Variable<int>(version);
    return map;
  }

  BankMetaCompanion toCompanion(bool nullToAbsent) {
    return BankMetaCompanion(id: Value(id), version: Value(version));
  }

  factory BankVersion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BankVersion(
      id: serializer.fromJson<int>(json['id']),
      version: serializer.fromJson<int>(json['version']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'version': serializer.toJson<int>(version),
    };
  }

  BankVersion copyWith({int? id, int? version}) =>
      BankVersion(id: id ?? this.id, version: version ?? this.version);
  BankVersion copyWithCompanion(BankMetaCompanion data) {
    return BankVersion(
      id: data.id.present ? data.id.value : this.id,
      version: data.version.present ? data.version.value : this.version,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BankVersion(')
          ..write('id: $id, ')
          ..write('version: $version')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, version);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BankVersion &&
          other.id == this.id &&
          other.version == this.version);
}

class BankMetaCompanion extends UpdateCompanion<BankVersion> {
  final Value<int> id;
  final Value<int> version;
  const BankMetaCompanion({
    this.id = const Value.absent(),
    this.version = const Value.absent(),
  });
  BankMetaCompanion.insert({
    this.id = const Value.absent(),
    required int version,
  }) : version = Value(version);
  static Insertable<BankVersion> custom({
    Expression<int>? id,
    Expression<int>? version,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (version != null) 'version': version,
    });
  }

  BankMetaCompanion copyWith({Value<int>? id, Value<int>? version}) {
    return BankMetaCompanion(
      id: id ?? this.id,
      version: version ?? this.version,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BankMetaCompanion(')
          ..write('id: $id, ')
          ..write('version: $version')
          ..write(')'))
        .toString();
  }
}

class $CategoriesTable extends Categories
    with TableInfo<$CategoriesTable, CategoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accessMeta = const VerificationMeta('access');
  @override
  late final GeneratedColumn<String> access = GeneratedColumn<String>(
    'access',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, position, access, enabled];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<CategoryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('access')) {
      context.handle(
        _accessMeta,
        access.isAcceptableOrUnknown(data['access']!, _accessMeta),
      );
    } else if (isInserting) {
      context.missing(_accessMeta);
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    } else if (isInserting) {
      context.missing(_enabledMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CategoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CategoryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      access: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}access'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
    );
  }

  @override
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }
}

class CategoryRow extends DataClass implements Insertable<CategoryRow> {
  final String id;
  final String name;
  final int position;
  final String access;
  final bool enabled;
  const CategoryRow({
    required this.id,
    required this.name,
    required this.position,
    required this.access,
    required this.enabled,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['position'] = Variable<int>(position);
    map['access'] = Variable<String>(access);
    map['enabled'] = Variable<bool>(enabled);
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      id: Value(id),
      name: Value(name),
      position: Value(position),
      access: Value(access),
      enabled: Value(enabled),
    );
  }

  factory CategoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CategoryRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      position: serializer.fromJson<int>(json['position']),
      access: serializer.fromJson<String>(json['access']),
      enabled: serializer.fromJson<bool>(json['enabled']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'position': serializer.toJson<int>(position),
      'access': serializer.toJson<String>(access),
      'enabled': serializer.toJson<bool>(enabled),
    };
  }

  CategoryRow copyWith({
    String? id,
    String? name,
    int? position,
    String? access,
    bool? enabled,
  }) => CategoryRow(
    id: id ?? this.id,
    name: name ?? this.name,
    position: position ?? this.position,
    access: access ?? this.access,
    enabled: enabled ?? this.enabled,
  );
  CategoryRow copyWithCompanion(CategoriesCompanion data) {
    return CategoryRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      position: data.position.present ? data.position.value : this.position,
      access: data.access.present ? data.access.value : this.access,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CategoryRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('position: $position, ')
          ..write('access: $access, ')
          ..write('enabled: $enabled')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, position, access, enabled);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CategoryRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.position == this.position &&
          other.access == this.access &&
          other.enabled == this.enabled);
}

class CategoriesCompanion extends UpdateCompanion<CategoryRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<int> position;
  final Value<String> access;
  final Value<bool> enabled;
  final Value<int> rowid;
  const CategoriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.position = const Value.absent(),
    this.access = const Value.absent(),
    this.enabled = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriesCompanion.insert({
    required String id,
    required String name,
    required int position,
    required String access,
    required bool enabled,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       position = Value(position),
       access = Value(access),
       enabled = Value(enabled);
  static Insertable<CategoryRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? position,
    Expression<String>? access,
    Expression<bool>? enabled,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (position != null) 'position': position,
      if (access != null) 'access': access,
      if (enabled != null) 'enabled': enabled,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<int>? position,
    Value<String>? access,
    Value<bool>? enabled,
    Value<int>? rowid,
  }) {
    return CategoriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      position: position ?? this.position,
      access: access ?? this.access,
      enabled: enabled ?? this.enabled,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (access.present) {
      map['access'] = Variable<String>(access.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('position: $position, ')
          ..write('access: $access, ')
          ..write('enabled: $enabled, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WordPairsTable extends WordPairs
    with TableInfo<$WordPairsTable, PairRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WordPairsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categories (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _wordAMeta = const VerificationMeta('wordA');
  @override
  late final GeneratedColumn<String> wordA = GeneratedColumn<String>(
    'word_a',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wordBMeta = const VerificationMeta('wordB');
  @override
  late final GeneratedColumn<String> wordB = GeneratedColumn<String>(
    'word_b',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _difficultyMeta = const VerificationMeta(
    'difficulty',
  );
  @override
  late final GeneratedColumn<String> difficulty = GeneratedColumn<String>(
    'difficulty',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    categoryId,
    wordA,
    wordB,
    difficulty,
    enabled,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'word_pairs';
  @override
  VerificationContext validateIntegrity(
    Insertable<PairRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('word_a')) {
      context.handle(
        _wordAMeta,
        wordA.isAcceptableOrUnknown(data['word_a']!, _wordAMeta),
      );
    } else if (isInserting) {
      context.missing(_wordAMeta);
    }
    if (data.containsKey('word_b')) {
      context.handle(
        _wordBMeta,
        wordB.isAcceptableOrUnknown(data['word_b']!, _wordBMeta),
      );
    } else if (isInserting) {
      context.missing(_wordBMeta);
    }
    if (data.containsKey('difficulty')) {
      context.handle(
        _difficultyMeta,
        difficulty.isAcceptableOrUnknown(data['difficulty']!, _difficultyMeta),
      );
    } else if (isInserting) {
      context.missing(_difficultyMeta);
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    } else if (isInserting) {
      context.missing(_enabledMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PairRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PairRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      )!,
      wordA: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word_a'],
      )!,
      wordB: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word_b'],
      )!,
      difficulty: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}difficulty'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
    );
  }

  @override
  $WordPairsTable createAlias(String alias) {
    return $WordPairsTable(attachedDatabase, alias);
  }
}

class PairRow extends DataClass implements Insertable<PairRow> {
  final String id;
  final String categoryId;
  final String wordA;
  final String wordB;
  final String difficulty;
  final bool enabled;
  const PairRow({
    required this.id,
    required this.categoryId,
    required this.wordA,
    required this.wordB,
    required this.difficulty,
    required this.enabled,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['category_id'] = Variable<String>(categoryId);
    map['word_a'] = Variable<String>(wordA);
    map['word_b'] = Variable<String>(wordB);
    map['difficulty'] = Variable<String>(difficulty);
    map['enabled'] = Variable<bool>(enabled);
    return map;
  }

  WordPairsCompanion toCompanion(bool nullToAbsent) {
    return WordPairsCompanion(
      id: Value(id),
      categoryId: Value(categoryId),
      wordA: Value(wordA),
      wordB: Value(wordB),
      difficulty: Value(difficulty),
      enabled: Value(enabled),
    );
  }

  factory PairRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PairRow(
      id: serializer.fromJson<String>(json['id']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      wordA: serializer.fromJson<String>(json['wordA']),
      wordB: serializer.fromJson<String>(json['wordB']),
      difficulty: serializer.fromJson<String>(json['difficulty']),
      enabled: serializer.fromJson<bool>(json['enabled']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'categoryId': serializer.toJson<String>(categoryId),
      'wordA': serializer.toJson<String>(wordA),
      'wordB': serializer.toJson<String>(wordB),
      'difficulty': serializer.toJson<String>(difficulty),
      'enabled': serializer.toJson<bool>(enabled),
    };
  }

  PairRow copyWith({
    String? id,
    String? categoryId,
    String? wordA,
    String? wordB,
    String? difficulty,
    bool? enabled,
  }) => PairRow(
    id: id ?? this.id,
    categoryId: categoryId ?? this.categoryId,
    wordA: wordA ?? this.wordA,
    wordB: wordB ?? this.wordB,
    difficulty: difficulty ?? this.difficulty,
    enabled: enabled ?? this.enabled,
  );
  PairRow copyWithCompanion(WordPairsCompanion data) {
    return PairRow(
      id: data.id.present ? data.id.value : this.id,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      wordA: data.wordA.present ? data.wordA.value : this.wordA,
      wordB: data.wordB.present ? data.wordB.value : this.wordB,
      difficulty: data.difficulty.present
          ? data.difficulty.value
          : this.difficulty,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PairRow(')
          ..write('id: $id, ')
          ..write('categoryId: $categoryId, ')
          ..write('wordA: $wordA, ')
          ..write('wordB: $wordB, ')
          ..write('difficulty: $difficulty, ')
          ..write('enabled: $enabled')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, categoryId, wordA, wordB, difficulty, enabled);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PairRow &&
          other.id == this.id &&
          other.categoryId == this.categoryId &&
          other.wordA == this.wordA &&
          other.wordB == this.wordB &&
          other.difficulty == this.difficulty &&
          other.enabled == this.enabled);
}

class WordPairsCompanion extends UpdateCompanion<PairRow> {
  final Value<String> id;
  final Value<String> categoryId;
  final Value<String> wordA;
  final Value<String> wordB;
  final Value<String> difficulty;
  final Value<bool> enabled;
  final Value<int> rowid;
  const WordPairsCompanion({
    this.id = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.wordA = const Value.absent(),
    this.wordB = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.enabled = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WordPairsCompanion.insert({
    required String id,
    required String categoryId,
    required String wordA,
    required String wordB,
    required String difficulty,
    required bool enabled,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       categoryId = Value(categoryId),
       wordA = Value(wordA),
       wordB = Value(wordB),
       difficulty = Value(difficulty),
       enabled = Value(enabled);
  static Insertable<PairRow> custom({
    Expression<String>? id,
    Expression<String>? categoryId,
    Expression<String>? wordA,
    Expression<String>? wordB,
    Expression<String>? difficulty,
    Expression<bool>? enabled,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (categoryId != null) 'category_id': categoryId,
      if (wordA != null) 'word_a': wordA,
      if (wordB != null) 'word_b': wordB,
      if (difficulty != null) 'difficulty': difficulty,
      if (enabled != null) 'enabled': enabled,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WordPairsCompanion copyWith({
    Value<String>? id,
    Value<String>? categoryId,
    Value<String>? wordA,
    Value<String>? wordB,
    Value<String>? difficulty,
    Value<bool>? enabled,
    Value<int>? rowid,
  }) {
    return WordPairsCompanion(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      wordA: wordA ?? this.wordA,
      wordB: wordB ?? this.wordB,
      difficulty: difficulty ?? this.difficulty,
      enabled: enabled ?? this.enabled,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (wordA.present) {
      map['word_a'] = Variable<String>(wordA.value);
    }
    if (wordB.present) {
      map['word_b'] = Variable<String>(wordB.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<String>(difficulty.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WordPairsCompanion(')
          ..write('id: $id, ')
          ..write('categoryId: $categoryId, ')
          ..write('wordA: $wordA, ')
          ..write('wordB: $wordB, ')
          ..write('difficulty: $difficulty, ')
          ..write('enabled: $enabled, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlayersTable extends Players with TableInfo<$PlayersTable, PlayerRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlayersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seatOrderMeta = const VerificationMeta(
    'seatOrder',
  );
  @override
  late final GeneratedColumn<int> seatOrder = GeneratedColumn<int>(
    'seat_order',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, seatOrder];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'players';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlayerRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('seat_order')) {
      context.handle(
        _seatOrderMeta,
        seatOrder.isAcceptableOrUnknown(data['seat_order']!, _seatOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlayerRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlayerRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      seatOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seat_order'],
      ),
    );
  }

  @override
  $PlayersTable createAlias(String alias) {
    return $PlayersTable(attachedDatabase, alias);
  }
}

class PlayerRow extends DataClass implements Insertable<PlayerRow> {
  final String id;
  final String name;
  final int? seatOrder;
  const PlayerRow({required this.id, required this.name, this.seatOrder});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || seatOrder != null) {
      map['seat_order'] = Variable<int>(seatOrder);
    }
    return map;
  }

  PlayersCompanion toCompanion(bool nullToAbsent) {
    return PlayersCompanion(
      id: Value(id),
      name: Value(name),
      seatOrder: seatOrder == null && nullToAbsent
          ? const Value.absent()
          : Value(seatOrder),
    );
  }

  factory PlayerRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlayerRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      seatOrder: serializer.fromJson<int?>(json['seatOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'seatOrder': serializer.toJson<int?>(seatOrder),
    };
  }

  PlayerRow copyWith({
    String? id,
    String? name,
    Value<int?> seatOrder = const Value.absent(),
  }) => PlayerRow(
    id: id ?? this.id,
    name: name ?? this.name,
    seatOrder: seatOrder.present ? seatOrder.value : this.seatOrder,
  );
  PlayerRow copyWithCompanion(PlayersCompanion data) {
    return PlayerRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      seatOrder: data.seatOrder.present ? data.seatOrder.value : this.seatOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlayerRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('seatOrder: $seatOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, seatOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlayerRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.seatOrder == this.seatOrder);
}

class PlayersCompanion extends UpdateCompanion<PlayerRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<int?> seatOrder;
  final Value<int> rowid;
  const PlayersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.seatOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlayersCompanion.insert({
    required String id,
    required String name,
    this.seatOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name);
  static Insertable<PlayerRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? seatOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (seatOrder != null) 'seat_order': seatOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlayersCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<int?>? seatOrder,
    Value<int>? rowid,
  }) {
    return PlayersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      seatOrder: seatOrder ?? this.seatOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (seatOrder.present) {
      map['seat_order'] = Variable<int>(seatOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlayersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('seatOrder: $seatOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SessionsTable extends Sessions with TableInfo<$SessionsTable, Session> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _singletonMeta = const VerificationMeta(
    'singleton',
  );
  @override
  late final GeneratedColumn<int> singleton = GeneratedColumn<int>(
    'singleton',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _setupStepMeta = const VerificationMeta(
    'setupStep',
  );
  @override
  late final GeneratedColumn<String> setupStep = GeneratedColumn<String>(
    'setup_step',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _configJsonMeta = const VerificationMeta(
    'configJson',
  );
  @override
  late final GeneratedColumn<String> configJson = GeneratedColumn<String>(
    'config_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timerSecondsMeta = const VerificationMeta(
    'timerSeconds',
  );
  @override
  late final GeneratedColumn<int> timerSeconds = GeneratedColumn<int>(
    'timer_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryModeMeta = const VerificationMeta(
    'categoryMode',
  );
  @override
  late final GeneratedColumn<String> categoryMode = GeneratedColumn<String>(
    'category_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedRoundsMeta = const VerificationMeta(
    'completedRounds',
  );
  @override
  late final GeneratedColumn<int> completedRounds = GeneratedColumn<int>(
    'completed_rounds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    singleton,
    title,
    revision,
    setupStep,
    configJson,
    timerSeconds,
    categoryMode,
    completedRounds,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Session> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('singleton')) {
      context.handle(
        _singletonMeta,
        singleton.isAcceptableOrUnknown(data['singleton']!, _singletonMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('setup_step')) {
      context.handle(
        _setupStepMeta,
        setupStep.isAcceptableOrUnknown(data['setup_step']!, _setupStepMeta),
      );
    } else if (isInserting) {
      context.missing(_setupStepMeta);
    }
    if (data.containsKey('config_json')) {
      context.handle(
        _configJsonMeta,
        configJson.isAcceptableOrUnknown(data['config_json']!, _configJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_configJsonMeta);
    }
    if (data.containsKey('timer_seconds')) {
      context.handle(
        _timerSecondsMeta,
        timerSeconds.isAcceptableOrUnknown(
          data['timer_seconds']!,
          _timerSecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_timerSecondsMeta);
    }
    if (data.containsKey('category_mode')) {
      context.handle(
        _categoryModeMeta,
        categoryMode.isAcceptableOrUnknown(
          data['category_mode']!,
          _categoryModeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_categoryModeMeta);
    }
    if (data.containsKey('completed_rounds')) {
      context.handle(
        _completedRoundsMeta,
        completedRounds.isAcceptableOrUnknown(
          data['completed_rounds']!,
          _completedRoundsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_completedRoundsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Session map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Session(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      singleton: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}singleton'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      setupStep: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}setup_step'],
      )!,
      configJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}config_json'],
      )!,
      timerSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}timer_seconds'],
      )!,
      categoryMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_mode'],
      )!,
      completedRounds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completed_rounds'],
      )!,
    );
  }

  @override
  $SessionsTable createAlias(String alias) {
    return $SessionsTable(attachedDatabase, alias);
  }
}

class Session extends DataClass implements Insertable<Session> {
  final String id;
  final int? singleton;
  final String title;
  final int revision;
  final String setupStep;
  final String configJson;
  final int timerSeconds;
  final String categoryMode;
  final int completedRounds;
  const Session({
    required this.id,
    this.singleton,
    required this.title,
    required this.revision,
    required this.setupStep,
    required this.configJson,
    required this.timerSeconds,
    required this.categoryMode,
    required this.completedRounds,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || singleton != null) {
      map['singleton'] = Variable<int>(singleton);
    }
    map['title'] = Variable<String>(title);
    map['revision'] = Variable<int>(revision);
    map['setup_step'] = Variable<String>(setupStep);
    map['config_json'] = Variable<String>(configJson);
    map['timer_seconds'] = Variable<int>(timerSeconds);
    map['category_mode'] = Variable<String>(categoryMode);
    map['completed_rounds'] = Variable<int>(completedRounds);
    return map;
  }

  SessionsCompanion toCompanion(bool nullToAbsent) {
    return SessionsCompanion(
      id: Value(id),
      singleton: singleton == null && nullToAbsent
          ? const Value.absent()
          : Value(singleton),
      title: Value(title),
      revision: Value(revision),
      setupStep: Value(setupStep),
      configJson: Value(configJson),
      timerSeconds: Value(timerSeconds),
      categoryMode: Value(categoryMode),
      completedRounds: Value(completedRounds),
    );
  }

  factory Session.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Session(
      id: serializer.fromJson<String>(json['id']),
      singleton: serializer.fromJson<int?>(json['singleton']),
      title: serializer.fromJson<String>(json['title']),
      revision: serializer.fromJson<int>(json['revision']),
      setupStep: serializer.fromJson<String>(json['setupStep']),
      configJson: serializer.fromJson<String>(json['configJson']),
      timerSeconds: serializer.fromJson<int>(json['timerSeconds']),
      categoryMode: serializer.fromJson<String>(json['categoryMode']),
      completedRounds: serializer.fromJson<int>(json['completedRounds']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'singleton': serializer.toJson<int?>(singleton),
      'title': serializer.toJson<String>(title),
      'revision': serializer.toJson<int>(revision),
      'setupStep': serializer.toJson<String>(setupStep),
      'configJson': serializer.toJson<String>(configJson),
      'timerSeconds': serializer.toJson<int>(timerSeconds),
      'categoryMode': serializer.toJson<String>(categoryMode),
      'completedRounds': serializer.toJson<int>(completedRounds),
    };
  }

  Session copyWith({
    String? id,
    Value<int?> singleton = const Value.absent(),
    String? title,
    int? revision,
    String? setupStep,
    String? configJson,
    int? timerSeconds,
    String? categoryMode,
    int? completedRounds,
  }) => Session(
    id: id ?? this.id,
    singleton: singleton.present ? singleton.value : this.singleton,
    title: title ?? this.title,
    revision: revision ?? this.revision,
    setupStep: setupStep ?? this.setupStep,
    configJson: configJson ?? this.configJson,
    timerSeconds: timerSeconds ?? this.timerSeconds,
    categoryMode: categoryMode ?? this.categoryMode,
    completedRounds: completedRounds ?? this.completedRounds,
  );
  Session copyWithCompanion(SessionsCompanion data) {
    return Session(
      id: data.id.present ? data.id.value : this.id,
      singleton: data.singleton.present ? data.singleton.value : this.singleton,
      title: data.title.present ? data.title.value : this.title,
      revision: data.revision.present ? data.revision.value : this.revision,
      setupStep: data.setupStep.present ? data.setupStep.value : this.setupStep,
      configJson: data.configJson.present
          ? data.configJson.value
          : this.configJson,
      timerSeconds: data.timerSeconds.present
          ? data.timerSeconds.value
          : this.timerSeconds,
      categoryMode: data.categoryMode.present
          ? data.categoryMode.value
          : this.categoryMode,
      completedRounds: data.completedRounds.present
          ? data.completedRounds.value
          : this.completedRounds,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Session(')
          ..write('id: $id, ')
          ..write('singleton: $singleton, ')
          ..write('title: $title, ')
          ..write('revision: $revision, ')
          ..write('setupStep: $setupStep, ')
          ..write('configJson: $configJson, ')
          ..write('timerSeconds: $timerSeconds, ')
          ..write('categoryMode: $categoryMode, ')
          ..write('completedRounds: $completedRounds')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    singleton,
    title,
    revision,
    setupStep,
    configJson,
    timerSeconds,
    categoryMode,
    completedRounds,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Session &&
          other.id == this.id &&
          other.singleton == this.singleton &&
          other.title == this.title &&
          other.revision == this.revision &&
          other.setupStep == this.setupStep &&
          other.configJson == this.configJson &&
          other.timerSeconds == this.timerSeconds &&
          other.categoryMode == this.categoryMode &&
          other.completedRounds == this.completedRounds);
}

class SessionsCompanion extends UpdateCompanion<Session> {
  final Value<String> id;
  final Value<int?> singleton;
  final Value<String> title;
  final Value<int> revision;
  final Value<String> setupStep;
  final Value<String> configJson;
  final Value<int> timerSeconds;
  final Value<String> categoryMode;
  final Value<int> completedRounds;
  final Value<int> rowid;
  const SessionsCompanion({
    this.id = const Value.absent(),
    this.singleton = const Value.absent(),
    this.title = const Value.absent(),
    this.revision = const Value.absent(),
    this.setupStep = const Value.absent(),
    this.configJson = const Value.absent(),
    this.timerSeconds = const Value.absent(),
    this.categoryMode = const Value.absent(),
    this.completedRounds = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SessionsCompanion.insert({
    required String id,
    this.singleton = const Value.absent(),
    this.title = const Value.absent(),
    required int revision,
    required String setupStep,
    required String configJson,
    required int timerSeconds,
    required String categoryMode,
    required int completedRounds,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       revision = Value(revision),
       setupStep = Value(setupStep),
       configJson = Value(configJson),
       timerSeconds = Value(timerSeconds),
       categoryMode = Value(categoryMode),
       completedRounds = Value(completedRounds);
  static Insertable<Session> custom({
    Expression<String>? id,
    Expression<int>? singleton,
    Expression<String>? title,
    Expression<int>? revision,
    Expression<String>? setupStep,
    Expression<String>? configJson,
    Expression<int>? timerSeconds,
    Expression<String>? categoryMode,
    Expression<int>? completedRounds,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (singleton != null) 'singleton': singleton,
      if (title != null) 'title': title,
      if (revision != null) 'revision': revision,
      if (setupStep != null) 'setup_step': setupStep,
      if (configJson != null) 'config_json': configJson,
      if (timerSeconds != null) 'timer_seconds': timerSeconds,
      if (categoryMode != null) 'category_mode': categoryMode,
      if (completedRounds != null) 'completed_rounds': completedRounds,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SessionsCompanion copyWith({
    Value<String>? id,
    Value<int?>? singleton,
    Value<String>? title,
    Value<int>? revision,
    Value<String>? setupStep,
    Value<String>? configJson,
    Value<int>? timerSeconds,
    Value<String>? categoryMode,
    Value<int>? completedRounds,
    Value<int>? rowid,
  }) {
    return SessionsCompanion(
      id: id ?? this.id,
      singleton: singleton ?? this.singleton,
      title: title ?? this.title,
      revision: revision ?? this.revision,
      setupStep: setupStep ?? this.setupStep,
      configJson: configJson ?? this.configJson,
      timerSeconds: timerSeconds ?? this.timerSeconds,
      categoryMode: categoryMode ?? this.categoryMode,
      completedRounds: completedRounds ?? this.completedRounds,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (singleton.present) {
      map['singleton'] = Variable<int>(singleton.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (setupStep.present) {
      map['setup_step'] = Variable<String>(setupStep.value);
    }
    if (configJson.present) {
      map['config_json'] = Variable<String>(configJson.value);
    }
    if (timerSeconds.present) {
      map['timer_seconds'] = Variable<int>(timerSeconds.value);
    }
    if (categoryMode.present) {
      map['category_mode'] = Variable<String>(categoryMode.value);
    }
    if (completedRounds.present) {
      map['completed_rounds'] = Variable<int>(completedRounds.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionsCompanion(')
          ..write('id: $id, ')
          ..write('singleton: $singleton, ')
          ..write('title: $title, ')
          ..write('revision: $revision, ')
          ..write('setupStep: $setupStep, ')
          ..write('configJson: $configJson, ')
          ..write('timerSeconds: $timerSeconds, ')
          ..write('categoryMode: $categoryMode, ')
          ..write('completedRounds: $completedRounds, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SessionCategoriesTable extends SessionCategories
    with TableInfo<$SessionCategoriesTable, SessionCategory> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionCategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sessions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categories (id) ON DELETE RESTRICT',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [sessionId, categoryId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'session_categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<SessionCategory> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sessionId, categoryId};
  @override
  SessionCategory map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionCategory(
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      )!,
    );
  }

  @override
  $SessionCategoriesTable createAlias(String alias) {
    return $SessionCategoriesTable(attachedDatabase, alias);
  }
}

class SessionCategory extends DataClass implements Insertable<SessionCategory> {
  final String sessionId;
  final String categoryId;
  const SessionCategory({required this.sessionId, required this.categoryId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['session_id'] = Variable<String>(sessionId);
    map['category_id'] = Variable<String>(categoryId);
    return map;
  }

  SessionCategoriesCompanion toCompanion(bool nullToAbsent) {
    return SessionCategoriesCompanion(
      sessionId: Value(sessionId),
      categoryId: Value(categoryId),
    );
  }

  factory SessionCategory.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessionCategory(
      sessionId: serializer.fromJson<String>(json['sessionId']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sessionId': serializer.toJson<String>(sessionId),
      'categoryId': serializer.toJson<String>(categoryId),
    };
  }

  SessionCategory copyWith({String? sessionId, String? categoryId}) =>
      SessionCategory(
        sessionId: sessionId ?? this.sessionId,
        categoryId: categoryId ?? this.categoryId,
      );
  SessionCategory copyWithCompanion(SessionCategoriesCompanion data) {
    return SessionCategory(
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SessionCategory(')
          ..write('sessionId: $sessionId, ')
          ..write('categoryId: $categoryId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(sessionId, categoryId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionCategory &&
          other.sessionId == this.sessionId &&
          other.categoryId == this.categoryId);
}

class SessionCategoriesCompanion extends UpdateCompanion<SessionCategory> {
  final Value<String> sessionId;
  final Value<String> categoryId;
  final Value<int> rowid;
  const SessionCategoriesCompanion({
    this.sessionId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SessionCategoriesCompanion.insert({
    required String sessionId,
    required String categoryId,
    this.rowid = const Value.absent(),
  }) : sessionId = Value(sessionId),
       categoryId = Value(categoryId);
  static Insertable<SessionCategory> custom({
    Expression<String>? sessionId,
    Expression<String>? categoryId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sessionId != null) 'session_id': sessionId,
      if (categoryId != null) 'category_id': categoryId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SessionCategoriesCompanion copyWith({
    Value<String>? sessionId,
    Value<String>? categoryId,
    Value<int>? rowid,
  }) {
    return SessionCategoriesCompanion(
      sessionId: sessionId ?? this.sessionId,
      categoryId: categoryId ?? this.categoryId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionCategoriesCompanion(')
          ..write('sessionId: $sessionId, ')
          ..write('categoryId: $categoryId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SessionPlayersTable extends SessionPlayers
    with TableInfo<$SessionPlayersTable, SessionPlayer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionPlayersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sessions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _playerIdMeta = const VerificationMeta(
    'playerId',
  );
  @override
  late final GeneratedColumn<String> playerId = GeneratedColumn<String>(
    'player_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES players (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _seatOrderMeta = const VerificationMeta(
    'seatOrder',
  );
  @override
  late final GeneratedColumn<int> seatOrder = GeneratedColumn<int>(
    'seat_order',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalMeta = const VerificationMeta('total');
  @override
  late final GeneratedColumn<int> total = GeneratedColumn<int>(
    'total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _winsMeta = const VerificationMeta('wins');
  @override
  late final GeneratedColumn<int> wins = GeneratedColumn<int>(
    'wins',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _bonusMeta = const VerificationMeta('bonus');
  @override
  late final GeneratedColumn<int> bonus = GeneratedColumn<int>(
    'bonus',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    sessionId,
    playerId,
    seatOrder,
    total,
    wins,
    bonus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'session_players';
  @override
  VerificationContext validateIntegrity(
    Insertable<SessionPlayer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('player_id')) {
      context.handle(
        _playerIdMeta,
        playerId.isAcceptableOrUnknown(data['player_id']!, _playerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_playerIdMeta);
    }
    if (data.containsKey('seat_order')) {
      context.handle(
        _seatOrderMeta,
        seatOrder.isAcceptableOrUnknown(data['seat_order']!, _seatOrderMeta),
      );
    }
    if (data.containsKey('total')) {
      context.handle(
        _totalMeta,
        total.isAcceptableOrUnknown(data['total']!, _totalMeta),
      );
    }
    if (data.containsKey('wins')) {
      context.handle(
        _winsMeta,
        wins.isAcceptableOrUnknown(data['wins']!, _winsMeta),
      );
    }
    if (data.containsKey('bonus')) {
      context.handle(
        _bonusMeta,
        bonus.isAcceptableOrUnknown(data['bonus']!, _bonusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sessionId, playerId};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {sessionId, seatOrder},
  ];
  @override
  SessionPlayer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionPlayer(
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      playerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}player_id'],
      )!,
      seatOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seat_order'],
      ),
      total: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total'],
      )!,
      wins: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wins'],
      )!,
      bonus: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bonus'],
      )!,
    );
  }

  @override
  $SessionPlayersTable createAlias(String alias) {
    return $SessionPlayersTable(attachedDatabase, alias);
  }
}

class SessionPlayer extends DataClass implements Insertable<SessionPlayer> {
  final String sessionId;
  final String playerId;
  final int? seatOrder;
  final int total;
  final int wins;
  final int bonus;
  const SessionPlayer({
    required this.sessionId,
    required this.playerId,
    this.seatOrder,
    required this.total,
    required this.wins,
    required this.bonus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['session_id'] = Variable<String>(sessionId);
    map['player_id'] = Variable<String>(playerId);
    if (!nullToAbsent || seatOrder != null) {
      map['seat_order'] = Variable<int>(seatOrder);
    }
    map['total'] = Variable<int>(total);
    map['wins'] = Variable<int>(wins);
    map['bonus'] = Variable<int>(bonus);
    return map;
  }

  SessionPlayersCompanion toCompanion(bool nullToAbsent) {
    return SessionPlayersCompanion(
      sessionId: Value(sessionId),
      playerId: Value(playerId),
      seatOrder: seatOrder == null && nullToAbsent
          ? const Value.absent()
          : Value(seatOrder),
      total: Value(total),
      wins: Value(wins),
      bonus: Value(bonus),
    );
  }

  factory SessionPlayer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessionPlayer(
      sessionId: serializer.fromJson<String>(json['sessionId']),
      playerId: serializer.fromJson<String>(json['playerId']),
      seatOrder: serializer.fromJson<int?>(json['seatOrder']),
      total: serializer.fromJson<int>(json['total']),
      wins: serializer.fromJson<int>(json['wins']),
      bonus: serializer.fromJson<int>(json['bonus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sessionId': serializer.toJson<String>(sessionId),
      'playerId': serializer.toJson<String>(playerId),
      'seatOrder': serializer.toJson<int?>(seatOrder),
      'total': serializer.toJson<int>(total),
      'wins': serializer.toJson<int>(wins),
      'bonus': serializer.toJson<int>(bonus),
    };
  }

  SessionPlayer copyWith({
    String? sessionId,
    String? playerId,
    Value<int?> seatOrder = const Value.absent(),
    int? total,
    int? wins,
    int? bonus,
  }) => SessionPlayer(
    sessionId: sessionId ?? this.sessionId,
    playerId: playerId ?? this.playerId,
    seatOrder: seatOrder.present ? seatOrder.value : this.seatOrder,
    total: total ?? this.total,
    wins: wins ?? this.wins,
    bonus: bonus ?? this.bonus,
  );
  SessionPlayer copyWithCompanion(SessionPlayersCompanion data) {
    return SessionPlayer(
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      playerId: data.playerId.present ? data.playerId.value : this.playerId,
      seatOrder: data.seatOrder.present ? data.seatOrder.value : this.seatOrder,
      total: data.total.present ? data.total.value : this.total,
      wins: data.wins.present ? data.wins.value : this.wins,
      bonus: data.bonus.present ? data.bonus.value : this.bonus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SessionPlayer(')
          ..write('sessionId: $sessionId, ')
          ..write('playerId: $playerId, ')
          ..write('seatOrder: $seatOrder, ')
          ..write('total: $total, ')
          ..write('wins: $wins, ')
          ..write('bonus: $bonus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(sessionId, playerId, seatOrder, total, wins, bonus);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionPlayer &&
          other.sessionId == this.sessionId &&
          other.playerId == this.playerId &&
          other.seatOrder == this.seatOrder &&
          other.total == this.total &&
          other.wins == this.wins &&
          other.bonus == this.bonus);
}

class SessionPlayersCompanion extends UpdateCompanion<SessionPlayer> {
  final Value<String> sessionId;
  final Value<String> playerId;
  final Value<int?> seatOrder;
  final Value<int> total;
  final Value<int> wins;
  final Value<int> bonus;
  final Value<int> rowid;
  const SessionPlayersCompanion({
    this.sessionId = const Value.absent(),
    this.playerId = const Value.absent(),
    this.seatOrder = const Value.absent(),
    this.total = const Value.absent(),
    this.wins = const Value.absent(),
    this.bonus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SessionPlayersCompanion.insert({
    required String sessionId,
    required String playerId,
    this.seatOrder = const Value.absent(),
    this.total = const Value.absent(),
    this.wins = const Value.absent(),
    this.bonus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : sessionId = Value(sessionId),
       playerId = Value(playerId);
  static Insertable<SessionPlayer> custom({
    Expression<String>? sessionId,
    Expression<String>? playerId,
    Expression<int>? seatOrder,
    Expression<int>? total,
    Expression<int>? wins,
    Expression<int>? bonus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sessionId != null) 'session_id': sessionId,
      if (playerId != null) 'player_id': playerId,
      if (seatOrder != null) 'seat_order': seatOrder,
      if (total != null) 'total': total,
      if (wins != null) 'wins': wins,
      if (bonus != null) 'bonus': bonus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SessionPlayersCompanion copyWith({
    Value<String>? sessionId,
    Value<String>? playerId,
    Value<int?>? seatOrder,
    Value<int>? total,
    Value<int>? wins,
    Value<int>? bonus,
    Value<int>? rowid,
  }) {
    return SessionPlayersCompanion(
      sessionId: sessionId ?? this.sessionId,
      playerId: playerId ?? this.playerId,
      seatOrder: seatOrder ?? this.seatOrder,
      total: total ?? this.total,
      wins: wins ?? this.wins,
      bonus: bonus ?? this.bonus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (playerId.present) {
      map['player_id'] = Variable<String>(playerId.value);
    }
    if (seatOrder.present) {
      map['seat_order'] = Variable<int>(seatOrder.value);
    }
    if (total.present) {
      map['total'] = Variable<int>(total.value);
    }
    if (wins.present) {
      map['wins'] = Variable<int>(wins.value);
    }
    if (bonus.present) {
      map['bonus'] = Variable<int>(bonus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionPlayersCompanion(')
          ..write('sessionId: $sessionId, ')
          ..write('playerId: $playerId, ')
          ..write('seatOrder: $seatOrder, ')
          ..write('total: $total, ')
          ..write('wins: $wins, ')
          ..write('bonus: $bonus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RoundsTable extends Rounds with TableInfo<$RoundsTable, Round> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoundsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sessions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _attemptMeta = const VerificationMeta(
    'attempt',
  );
  @override
  late final GeneratedColumn<int> attempt = GeneratedColumn<int>(
    'attempt',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pairIdMeta = const VerificationMeta('pairId');
  @override
  late final GeneratedColumn<String> pairId = GeneratedColumn<String>(
    'pair_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES word_pairs (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _aIsOriginalMeta = const VerificationMeta(
    'aIsOriginal',
  );
  @override
  late final GeneratedColumn<bool> aIsOriginal = GeneratedColumn<bool>(
    'a_is_original',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("a_is_original" IN (0, 1))',
    ),
  );
  static const VerificationMeta _jesterUsesSimilarWordMeta =
      const VerificationMeta('jesterUsesSimilarWord');
  @override
  late final GeneratedColumn<bool> jesterUsesSimilarWord =
      GeneratedColumn<bool>(
        'jester_uses_similar_word',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("jester_uses_similar_word" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _winnerMeta = const VerificationMeta('winner');
  @override
  late final GeneratedColumn<String> winner = GeneratedColumn<String>(
    'winner',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    attempt,
    pairId,
    aIsOriginal,
    jesterUsesSimilarWord,
    status,
    winner,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rounds';
  @override
  VerificationContext validateIntegrity(
    Insertable<Round> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('attempt')) {
      context.handle(
        _attemptMeta,
        attempt.isAcceptableOrUnknown(data['attempt']!, _attemptMeta),
      );
    } else if (isInserting) {
      context.missing(_attemptMeta);
    }
    if (data.containsKey('pair_id')) {
      context.handle(
        _pairIdMeta,
        pairId.isAcceptableOrUnknown(data['pair_id']!, _pairIdMeta),
      );
    } else if (isInserting) {
      context.missing(_pairIdMeta);
    }
    if (data.containsKey('a_is_original')) {
      context.handle(
        _aIsOriginalMeta,
        aIsOriginal.isAcceptableOrUnknown(
          data['a_is_original']!,
          _aIsOriginalMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_aIsOriginalMeta);
    }
    if (data.containsKey('jester_uses_similar_word')) {
      context.handle(
        _jesterUsesSimilarWordMeta,
        jesterUsesSimilarWord.isAcceptableOrUnknown(
          data['jester_uses_similar_word']!,
          _jesterUsesSimilarWordMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('winner')) {
      context.handle(
        _winnerMeta,
        winner.isAcceptableOrUnknown(data['winner']!, _winnerMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {sessionId, attempt},
    {sessionId, id},
  ];
  @override
  Round map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Round(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      attempt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempt'],
      )!,
      pairId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pair_id'],
      )!,
      aIsOriginal: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}a_is_original'],
      )!,
      jesterUsesSimilarWord: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}jester_uses_similar_word'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      winner: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}winner'],
      ),
    );
  }

  @override
  $RoundsTable createAlias(String alias) {
    return $RoundsTable(attachedDatabase, alias);
  }
}

class Round extends DataClass implements Insertable<Round> {
  final String id;
  final String sessionId;
  final int attempt;
  final String pairId;
  final bool aIsOriginal;
  final bool jesterUsesSimilarWord;
  final String status;
  final String? winner;
  const Round({
    required this.id,
    required this.sessionId,
    required this.attempt,
    required this.pairId,
    required this.aIsOriginal,
    required this.jesterUsesSimilarWord,
    required this.status,
    this.winner,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['session_id'] = Variable<String>(sessionId);
    map['attempt'] = Variable<int>(attempt);
    map['pair_id'] = Variable<String>(pairId);
    map['a_is_original'] = Variable<bool>(aIsOriginal);
    map['jester_uses_similar_word'] = Variable<bool>(jesterUsesSimilarWord);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || winner != null) {
      map['winner'] = Variable<String>(winner);
    }
    return map;
  }

  RoundsCompanion toCompanion(bool nullToAbsent) {
    return RoundsCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      attempt: Value(attempt),
      pairId: Value(pairId),
      aIsOriginal: Value(aIsOriginal),
      jesterUsesSimilarWord: Value(jesterUsesSimilarWord),
      status: Value(status),
      winner: winner == null && nullToAbsent
          ? const Value.absent()
          : Value(winner),
    );
  }

  factory Round.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Round(
      id: serializer.fromJson<String>(json['id']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      attempt: serializer.fromJson<int>(json['attempt']),
      pairId: serializer.fromJson<String>(json['pairId']),
      aIsOriginal: serializer.fromJson<bool>(json['aIsOriginal']),
      jesterUsesSimilarWord: serializer.fromJson<bool>(
        json['jesterUsesSimilarWord'],
      ),
      status: serializer.fromJson<String>(json['status']),
      winner: serializer.fromJson<String?>(json['winner']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sessionId': serializer.toJson<String>(sessionId),
      'attempt': serializer.toJson<int>(attempt),
      'pairId': serializer.toJson<String>(pairId),
      'aIsOriginal': serializer.toJson<bool>(aIsOriginal),
      'jesterUsesSimilarWord': serializer.toJson<bool>(jesterUsesSimilarWord),
      'status': serializer.toJson<String>(status),
      'winner': serializer.toJson<String?>(winner),
    };
  }

  Round copyWith({
    String? id,
    String? sessionId,
    int? attempt,
    String? pairId,
    bool? aIsOriginal,
    bool? jesterUsesSimilarWord,
    String? status,
    Value<String?> winner = const Value.absent(),
  }) => Round(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    attempt: attempt ?? this.attempt,
    pairId: pairId ?? this.pairId,
    aIsOriginal: aIsOriginal ?? this.aIsOriginal,
    jesterUsesSimilarWord: jesterUsesSimilarWord ?? this.jesterUsesSimilarWord,
    status: status ?? this.status,
    winner: winner.present ? winner.value : this.winner,
  );
  Round copyWithCompanion(RoundsCompanion data) {
    return Round(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      attempt: data.attempt.present ? data.attempt.value : this.attempt,
      pairId: data.pairId.present ? data.pairId.value : this.pairId,
      aIsOriginal: data.aIsOriginal.present
          ? data.aIsOriginal.value
          : this.aIsOriginal,
      jesterUsesSimilarWord: data.jesterUsesSimilarWord.present
          ? data.jesterUsesSimilarWord.value
          : this.jesterUsesSimilarWord,
      status: data.status.present ? data.status.value : this.status,
      winner: data.winner.present ? data.winner.value : this.winner,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Round(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('attempt: $attempt, ')
          ..write('pairId: $pairId, ')
          ..write('aIsOriginal: $aIsOriginal, ')
          ..write('jesterUsesSimilarWord: $jesterUsesSimilarWord, ')
          ..write('status: $status, ')
          ..write('winner: $winner')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sessionId,
    attempt,
    pairId,
    aIsOriginal,
    jesterUsesSimilarWord,
    status,
    winner,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Round &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.attempt == this.attempt &&
          other.pairId == this.pairId &&
          other.aIsOriginal == this.aIsOriginal &&
          other.jesterUsesSimilarWord == this.jesterUsesSimilarWord &&
          other.status == this.status &&
          other.winner == this.winner);
}

class RoundsCompanion extends UpdateCompanion<Round> {
  final Value<String> id;
  final Value<String> sessionId;
  final Value<int> attempt;
  final Value<String> pairId;
  final Value<bool> aIsOriginal;
  final Value<bool> jesterUsesSimilarWord;
  final Value<String> status;
  final Value<String?> winner;
  final Value<int> rowid;
  const RoundsCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.attempt = const Value.absent(),
    this.pairId = const Value.absent(),
    this.aIsOriginal = const Value.absent(),
    this.jesterUsesSimilarWord = const Value.absent(),
    this.status = const Value.absent(),
    this.winner = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RoundsCompanion.insert({
    required String id,
    required String sessionId,
    required int attempt,
    required String pairId,
    required bool aIsOriginal,
    this.jesterUsesSimilarWord = const Value.absent(),
    required String status,
    this.winner = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sessionId = Value(sessionId),
       attempt = Value(attempt),
       pairId = Value(pairId),
       aIsOriginal = Value(aIsOriginal),
       status = Value(status);
  static Insertable<Round> custom({
    Expression<String>? id,
    Expression<String>? sessionId,
    Expression<int>? attempt,
    Expression<String>? pairId,
    Expression<bool>? aIsOriginal,
    Expression<bool>? jesterUsesSimilarWord,
    Expression<String>? status,
    Expression<String>? winner,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (attempt != null) 'attempt': attempt,
      if (pairId != null) 'pair_id': pairId,
      if (aIsOriginal != null) 'a_is_original': aIsOriginal,
      if (jesterUsesSimilarWord != null)
        'jester_uses_similar_word': jesterUsesSimilarWord,
      if (status != null) 'status': status,
      if (winner != null) 'winner': winner,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RoundsCompanion copyWith({
    Value<String>? id,
    Value<String>? sessionId,
    Value<int>? attempt,
    Value<String>? pairId,
    Value<bool>? aIsOriginal,
    Value<bool>? jesterUsesSimilarWord,
    Value<String>? status,
    Value<String?>? winner,
    Value<int>? rowid,
  }) {
    return RoundsCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      attempt: attempt ?? this.attempt,
      pairId: pairId ?? this.pairId,
      aIsOriginal: aIsOriginal ?? this.aIsOriginal,
      jesterUsesSimilarWord:
          jesterUsesSimilarWord ?? this.jesterUsesSimilarWord,
      status: status ?? this.status,
      winner: winner ?? this.winner,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (attempt.present) {
      map['attempt'] = Variable<int>(attempt.value);
    }
    if (pairId.present) {
      map['pair_id'] = Variable<String>(pairId.value);
    }
    if (aIsOriginal.present) {
      map['a_is_original'] = Variable<bool>(aIsOriginal.value);
    }
    if (jesterUsesSimilarWord.present) {
      map['jester_uses_similar_word'] = Variable<bool>(
        jesterUsesSimilarWord.value,
      );
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (winner.present) {
      map['winner'] = Variable<String>(winner.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoundsCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('attempt: $attempt, ')
          ..write('pairId: $pairId, ')
          ..write('aIsOriginal: $aIsOriginal, ')
          ..write('jesterUsesSimilarWord: $jesterUsesSimilarWord, ')
          ..write('status: $status, ')
          ..write('winner: $winner, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ActiveRoundsTable extends ActiveRounds
    with TableInfo<$ActiveRoundsTable, ActiveRound> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ActiveRoundsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sessions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _roundIdMeta = const VerificationMeta(
    'roundId',
  );
  @override
  late final GeneratedColumn<String> roundId = GeneratedColumn<String>(
    'round_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _phaseMeta = const VerificationMeta('phase');
  @override
  late final GeneratedColumn<String> phase = GeneratedColumn<String>(
    'phase',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nextSeatMeta = const VerificationMeta(
    'nextSeat',
  );
  @override
  late final GeneratedColumn<int> nextSeat = GeneratedColumn<int>(
    'next_seat',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _speakerIdMeta = const VerificationMeta(
    'speakerId',
  );
  @override
  late final GeneratedColumn<String> speakerId = GeneratedColumn<String>(
    'speaker_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES players (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _candidateIdMeta = const VerificationMeta(
    'candidateId',
  );
  @override
  late final GeneratedColumn<String> candidateId = GeneratedColumn<String>(
    'candidate_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES players (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _remainingMsMeta = const VerificationMeta(
    'remainingMs',
  );
  @override
  late final GeneratedColumn<int> remainingMs = GeneratedColumn<int>(
    'remaining_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _snapshotVersionMeta = const VerificationMeta(
    'snapshotVersion',
  );
  @override
  late final GeneratedColumn<int> snapshotVersion = GeneratedColumn<int>(
    'snapshot_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    sessionId,
    roundId,
    phase,
    nextSeat,
    speakerId,
    candidateId,
    remainingMs,
    snapshotVersion,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'active_rounds';
  @override
  VerificationContext validateIntegrity(
    Insertable<ActiveRound> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('round_id')) {
      context.handle(
        _roundIdMeta,
        roundId.isAcceptableOrUnknown(data['round_id']!, _roundIdMeta),
      );
    } else if (isInserting) {
      context.missing(_roundIdMeta);
    }
    if (data.containsKey('phase')) {
      context.handle(
        _phaseMeta,
        phase.isAcceptableOrUnknown(data['phase']!, _phaseMeta),
      );
    } else if (isInserting) {
      context.missing(_phaseMeta);
    }
    if (data.containsKey('next_seat')) {
      context.handle(
        _nextSeatMeta,
        nextSeat.isAcceptableOrUnknown(data['next_seat']!, _nextSeatMeta),
      );
    } else if (isInserting) {
      context.missing(_nextSeatMeta);
    }
    if (data.containsKey('speaker_id')) {
      context.handle(
        _speakerIdMeta,
        speakerId.isAcceptableOrUnknown(data['speaker_id']!, _speakerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_speakerIdMeta);
    }
    if (data.containsKey('candidate_id')) {
      context.handle(
        _candidateIdMeta,
        candidateId.isAcceptableOrUnknown(
          data['candidate_id']!,
          _candidateIdMeta,
        ),
      );
    }
    if (data.containsKey('remaining_ms')) {
      context.handle(
        _remainingMsMeta,
        remainingMs.isAcceptableOrUnknown(
          data['remaining_ms']!,
          _remainingMsMeta,
        ),
      );
    }
    if (data.containsKey('snapshot_version')) {
      context.handle(
        _snapshotVersionMeta,
        snapshotVersion.isAcceptableOrUnknown(
          data['snapshot_version']!,
          _snapshotVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_snapshotVersionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sessionId};
  @override
  ActiveRound map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ActiveRound(
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      roundId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}round_id'],
      )!,
      phase: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phase'],
      )!,
      nextSeat: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}next_seat'],
      )!,
      speakerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}speaker_id'],
      )!,
      candidateId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}candidate_id'],
      ),
      remainingMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}remaining_ms'],
      ),
      snapshotVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}snapshot_version'],
      )!,
    );
  }

  @override
  $ActiveRoundsTable createAlias(String alias) {
    return $ActiveRoundsTable(attachedDatabase, alias);
  }
}

class ActiveRound extends DataClass implements Insertable<ActiveRound> {
  final String sessionId;
  final String roundId;
  final String phase;
  final int nextSeat;
  final String speakerId;
  final String? candidateId;
  final int? remainingMs;
  final int snapshotVersion;
  const ActiveRound({
    required this.sessionId,
    required this.roundId,
    required this.phase,
    required this.nextSeat,
    required this.speakerId,
    this.candidateId,
    this.remainingMs,
    required this.snapshotVersion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['session_id'] = Variable<String>(sessionId);
    map['round_id'] = Variable<String>(roundId);
    map['phase'] = Variable<String>(phase);
    map['next_seat'] = Variable<int>(nextSeat);
    map['speaker_id'] = Variable<String>(speakerId);
    if (!nullToAbsent || candidateId != null) {
      map['candidate_id'] = Variable<String>(candidateId);
    }
    if (!nullToAbsent || remainingMs != null) {
      map['remaining_ms'] = Variable<int>(remainingMs);
    }
    map['snapshot_version'] = Variable<int>(snapshotVersion);
    return map;
  }

  ActiveRoundsCompanion toCompanion(bool nullToAbsent) {
    return ActiveRoundsCompanion(
      sessionId: Value(sessionId),
      roundId: Value(roundId),
      phase: Value(phase),
      nextSeat: Value(nextSeat),
      speakerId: Value(speakerId),
      candidateId: candidateId == null && nullToAbsent
          ? const Value.absent()
          : Value(candidateId),
      remainingMs: remainingMs == null && nullToAbsent
          ? const Value.absent()
          : Value(remainingMs),
      snapshotVersion: Value(snapshotVersion),
    );
  }

  factory ActiveRound.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ActiveRound(
      sessionId: serializer.fromJson<String>(json['sessionId']),
      roundId: serializer.fromJson<String>(json['roundId']),
      phase: serializer.fromJson<String>(json['phase']),
      nextSeat: serializer.fromJson<int>(json['nextSeat']),
      speakerId: serializer.fromJson<String>(json['speakerId']),
      candidateId: serializer.fromJson<String?>(json['candidateId']),
      remainingMs: serializer.fromJson<int?>(json['remainingMs']),
      snapshotVersion: serializer.fromJson<int>(json['snapshotVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sessionId': serializer.toJson<String>(sessionId),
      'roundId': serializer.toJson<String>(roundId),
      'phase': serializer.toJson<String>(phase),
      'nextSeat': serializer.toJson<int>(nextSeat),
      'speakerId': serializer.toJson<String>(speakerId),
      'candidateId': serializer.toJson<String?>(candidateId),
      'remainingMs': serializer.toJson<int?>(remainingMs),
      'snapshotVersion': serializer.toJson<int>(snapshotVersion),
    };
  }

  ActiveRound copyWith({
    String? sessionId,
    String? roundId,
    String? phase,
    int? nextSeat,
    String? speakerId,
    Value<String?> candidateId = const Value.absent(),
    Value<int?> remainingMs = const Value.absent(),
    int? snapshotVersion,
  }) => ActiveRound(
    sessionId: sessionId ?? this.sessionId,
    roundId: roundId ?? this.roundId,
    phase: phase ?? this.phase,
    nextSeat: nextSeat ?? this.nextSeat,
    speakerId: speakerId ?? this.speakerId,
    candidateId: candidateId.present ? candidateId.value : this.candidateId,
    remainingMs: remainingMs.present ? remainingMs.value : this.remainingMs,
    snapshotVersion: snapshotVersion ?? this.snapshotVersion,
  );
  ActiveRound copyWithCompanion(ActiveRoundsCompanion data) {
    return ActiveRound(
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      roundId: data.roundId.present ? data.roundId.value : this.roundId,
      phase: data.phase.present ? data.phase.value : this.phase,
      nextSeat: data.nextSeat.present ? data.nextSeat.value : this.nextSeat,
      speakerId: data.speakerId.present ? data.speakerId.value : this.speakerId,
      candidateId: data.candidateId.present
          ? data.candidateId.value
          : this.candidateId,
      remainingMs: data.remainingMs.present
          ? data.remainingMs.value
          : this.remainingMs,
      snapshotVersion: data.snapshotVersion.present
          ? data.snapshotVersion.value
          : this.snapshotVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ActiveRound(')
          ..write('sessionId: $sessionId, ')
          ..write('roundId: $roundId, ')
          ..write('phase: $phase, ')
          ..write('nextSeat: $nextSeat, ')
          ..write('speakerId: $speakerId, ')
          ..write('candidateId: $candidateId, ')
          ..write('remainingMs: $remainingMs, ')
          ..write('snapshotVersion: $snapshotVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    sessionId,
    roundId,
    phase,
    nextSeat,
    speakerId,
    candidateId,
    remainingMs,
    snapshotVersion,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ActiveRound &&
          other.sessionId == this.sessionId &&
          other.roundId == this.roundId &&
          other.phase == this.phase &&
          other.nextSeat == this.nextSeat &&
          other.speakerId == this.speakerId &&
          other.candidateId == this.candidateId &&
          other.remainingMs == this.remainingMs &&
          other.snapshotVersion == this.snapshotVersion);
}

class ActiveRoundsCompanion extends UpdateCompanion<ActiveRound> {
  final Value<String> sessionId;
  final Value<String> roundId;
  final Value<String> phase;
  final Value<int> nextSeat;
  final Value<String> speakerId;
  final Value<String?> candidateId;
  final Value<int?> remainingMs;
  final Value<int> snapshotVersion;
  final Value<int> rowid;
  const ActiveRoundsCompanion({
    this.sessionId = const Value.absent(),
    this.roundId = const Value.absent(),
    this.phase = const Value.absent(),
    this.nextSeat = const Value.absent(),
    this.speakerId = const Value.absent(),
    this.candidateId = const Value.absent(),
    this.remainingMs = const Value.absent(),
    this.snapshotVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ActiveRoundsCompanion.insert({
    required String sessionId,
    required String roundId,
    required String phase,
    required int nextSeat,
    required String speakerId,
    this.candidateId = const Value.absent(),
    this.remainingMs = const Value.absent(),
    required int snapshotVersion,
    this.rowid = const Value.absent(),
  }) : sessionId = Value(sessionId),
       roundId = Value(roundId),
       phase = Value(phase),
       nextSeat = Value(nextSeat),
       speakerId = Value(speakerId),
       snapshotVersion = Value(snapshotVersion);
  static Insertable<ActiveRound> custom({
    Expression<String>? sessionId,
    Expression<String>? roundId,
    Expression<String>? phase,
    Expression<int>? nextSeat,
    Expression<String>? speakerId,
    Expression<String>? candidateId,
    Expression<int>? remainingMs,
    Expression<int>? snapshotVersion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sessionId != null) 'session_id': sessionId,
      if (roundId != null) 'round_id': roundId,
      if (phase != null) 'phase': phase,
      if (nextSeat != null) 'next_seat': nextSeat,
      if (speakerId != null) 'speaker_id': speakerId,
      if (candidateId != null) 'candidate_id': candidateId,
      if (remainingMs != null) 'remaining_ms': remainingMs,
      if (snapshotVersion != null) 'snapshot_version': snapshotVersion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ActiveRoundsCompanion copyWith({
    Value<String>? sessionId,
    Value<String>? roundId,
    Value<String>? phase,
    Value<int>? nextSeat,
    Value<String>? speakerId,
    Value<String?>? candidateId,
    Value<int?>? remainingMs,
    Value<int>? snapshotVersion,
    Value<int>? rowid,
  }) {
    return ActiveRoundsCompanion(
      sessionId: sessionId ?? this.sessionId,
      roundId: roundId ?? this.roundId,
      phase: phase ?? this.phase,
      nextSeat: nextSeat ?? this.nextSeat,
      speakerId: speakerId ?? this.speakerId,
      candidateId: candidateId ?? this.candidateId,
      remainingMs: remainingMs ?? this.remainingMs,
      snapshotVersion: snapshotVersion ?? this.snapshotVersion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (roundId.present) {
      map['round_id'] = Variable<String>(roundId.value);
    }
    if (phase.present) {
      map['phase'] = Variable<String>(phase.value);
    }
    if (nextSeat.present) {
      map['next_seat'] = Variable<int>(nextSeat.value);
    }
    if (speakerId.present) {
      map['speaker_id'] = Variable<String>(speakerId.value);
    }
    if (candidateId.present) {
      map['candidate_id'] = Variable<String>(candidateId.value);
    }
    if (remainingMs.present) {
      map['remaining_ms'] = Variable<int>(remainingMs.value);
    }
    if (snapshotVersion.present) {
      map['snapshot_version'] = Variable<int>(snapshotVersion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ActiveRoundsCompanion(')
          ..write('sessionId: $sessionId, ')
          ..write('roundId: $roundId, ')
          ..write('phase: $phase, ')
          ..write('nextSeat: $nextSeat, ')
          ..write('speakerId: $speakerId, ')
          ..write('candidateId: $candidateId, ')
          ..write('remainingMs: $remainingMs, ')
          ..write('snapshotVersion: $snapshotVersion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RoundPlayersTable extends RoundPlayers
    with TableInfo<$RoundPlayersTable, RoundPlayer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoundPlayersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _roundIdMeta = const VerificationMeta(
    'roundId',
  );
  @override
  late final GeneratedColumn<String> roundId = GeneratedColumn<String>(
    'round_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES rounds (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _playerIdMeta = const VerificationMeta(
    'playerId',
  );
  @override
  late final GeneratedColumn<String> playerId = GeneratedColumn<String>(
    'player_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES players (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _seatOrderMeta = const VerificationMeta(
    'seatOrder',
  );
  @override
  late final GeneratedColumn<int> seatOrder = GeneratedColumn<int>(
    'seat_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [roundId, playerId, seatOrder, role];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'round_players';
  @override
  VerificationContext validateIntegrity(
    Insertable<RoundPlayer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('round_id')) {
      context.handle(
        _roundIdMeta,
        roundId.isAcceptableOrUnknown(data['round_id']!, _roundIdMeta),
      );
    } else if (isInserting) {
      context.missing(_roundIdMeta);
    }
    if (data.containsKey('player_id')) {
      context.handle(
        _playerIdMeta,
        playerId.isAcceptableOrUnknown(data['player_id']!, _playerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_playerIdMeta);
    }
    if (data.containsKey('seat_order')) {
      context.handle(
        _seatOrderMeta,
        seatOrder.isAcceptableOrUnknown(data['seat_order']!, _seatOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_seatOrderMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {roundId, playerId};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {roundId, seatOrder},
  ];
  @override
  RoundPlayer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RoundPlayer(
      roundId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}round_id'],
      )!,
      playerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}player_id'],
      )!,
      seatOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seat_order'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
    );
  }

  @override
  $RoundPlayersTable createAlias(String alias) {
    return $RoundPlayersTable(attachedDatabase, alias);
  }
}

class RoundPlayer extends DataClass implements Insertable<RoundPlayer> {
  final String roundId;
  final String playerId;
  final int seatOrder;
  final String role;
  const RoundPlayer({
    required this.roundId,
    required this.playerId,
    required this.seatOrder,
    required this.role,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['round_id'] = Variable<String>(roundId);
    map['player_id'] = Variable<String>(playerId);
    map['seat_order'] = Variable<int>(seatOrder);
    map['role'] = Variable<String>(role);
    return map;
  }

  RoundPlayersCompanion toCompanion(bool nullToAbsent) {
    return RoundPlayersCompanion(
      roundId: Value(roundId),
      playerId: Value(playerId),
      seatOrder: Value(seatOrder),
      role: Value(role),
    );
  }

  factory RoundPlayer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RoundPlayer(
      roundId: serializer.fromJson<String>(json['roundId']),
      playerId: serializer.fromJson<String>(json['playerId']),
      seatOrder: serializer.fromJson<int>(json['seatOrder']),
      role: serializer.fromJson<String>(json['role']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'roundId': serializer.toJson<String>(roundId),
      'playerId': serializer.toJson<String>(playerId),
      'seatOrder': serializer.toJson<int>(seatOrder),
      'role': serializer.toJson<String>(role),
    };
  }

  RoundPlayer copyWith({
    String? roundId,
    String? playerId,
    int? seatOrder,
    String? role,
  }) => RoundPlayer(
    roundId: roundId ?? this.roundId,
    playerId: playerId ?? this.playerId,
    seatOrder: seatOrder ?? this.seatOrder,
    role: role ?? this.role,
  );
  RoundPlayer copyWithCompanion(RoundPlayersCompanion data) {
    return RoundPlayer(
      roundId: data.roundId.present ? data.roundId.value : this.roundId,
      playerId: data.playerId.present ? data.playerId.value : this.playerId,
      seatOrder: data.seatOrder.present ? data.seatOrder.value : this.seatOrder,
      role: data.role.present ? data.role.value : this.role,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RoundPlayer(')
          ..write('roundId: $roundId, ')
          ..write('playerId: $playerId, ')
          ..write('seatOrder: $seatOrder, ')
          ..write('role: $role')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(roundId, playerId, seatOrder, role);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RoundPlayer &&
          other.roundId == this.roundId &&
          other.playerId == this.playerId &&
          other.seatOrder == this.seatOrder &&
          other.role == this.role);
}

class RoundPlayersCompanion extends UpdateCompanion<RoundPlayer> {
  final Value<String> roundId;
  final Value<String> playerId;
  final Value<int> seatOrder;
  final Value<String> role;
  final Value<int> rowid;
  const RoundPlayersCompanion({
    this.roundId = const Value.absent(),
    this.playerId = const Value.absent(),
    this.seatOrder = const Value.absent(),
    this.role = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RoundPlayersCompanion.insert({
    required String roundId,
    required String playerId,
    required int seatOrder,
    required String role,
    this.rowid = const Value.absent(),
  }) : roundId = Value(roundId),
       playerId = Value(playerId),
       seatOrder = Value(seatOrder),
       role = Value(role);
  static Insertable<RoundPlayer> custom({
    Expression<String>? roundId,
    Expression<String>? playerId,
    Expression<int>? seatOrder,
    Expression<String>? role,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (roundId != null) 'round_id': roundId,
      if (playerId != null) 'player_id': playerId,
      if (seatOrder != null) 'seat_order': seatOrder,
      if (role != null) 'role': role,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RoundPlayersCompanion copyWith({
    Value<String>? roundId,
    Value<String>? playerId,
    Value<int>? seatOrder,
    Value<String>? role,
    Value<int>? rowid,
  }) {
    return RoundPlayersCompanion(
      roundId: roundId ?? this.roundId,
      playerId: playerId ?? this.playerId,
      seatOrder: seatOrder ?? this.seatOrder,
      role: role ?? this.role,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (roundId.present) {
      map['round_id'] = Variable<String>(roundId.value);
    }
    if (playerId.present) {
      map['player_id'] = Variable<String>(playerId.value);
    }
    if (seatOrder.present) {
      map['seat_order'] = Variable<int>(seatOrder.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoundPlayersCompanion(')
          ..write('roundId: $roundId, ')
          ..write('playerId: $playerId, ')
          ..write('seatOrder: $seatOrder, ')
          ..write('role: $role, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TurnsTable extends Turns with TableInfo<$TurnsTable, TurnRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TurnsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _roundIdMeta = const VerificationMeta(
    'roundId',
  );
  @override
  late final GeneratedColumn<String> roundId = GeneratedColumn<String>(
    'round_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES rounds (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pickedIdMeta = const VerificationMeta(
    'pickedId',
  );
  @override
  late final GeneratedColumn<String> pickedId = GeneratedColumn<String>(
    'picked_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pulledIdMeta = const VerificationMeta(
    'pulledId',
  );
  @override
  late final GeneratedColumn<String> pulledId = GeneratedColumn<String>(
    'pulled_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [roundId, seq, pickedId, pulledId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'turns';
  @override
  VerificationContext validateIntegrity(
    Insertable<TurnRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('round_id')) {
      context.handle(
        _roundIdMeta,
        roundId.isAcceptableOrUnknown(data['round_id']!, _roundIdMeta),
      );
    } else if (isInserting) {
      context.missing(_roundIdMeta);
    }
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    } else if (isInserting) {
      context.missing(_seqMeta);
    }
    if (data.containsKey('picked_id')) {
      context.handle(
        _pickedIdMeta,
        pickedId.isAcceptableOrUnknown(data['picked_id']!, _pickedIdMeta),
      );
    } else if (isInserting) {
      context.missing(_pickedIdMeta);
    }
    if (data.containsKey('pulled_id')) {
      context.handle(
        _pulledIdMeta,
        pulledId.isAcceptableOrUnknown(data['pulled_id']!, _pulledIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {roundId, seq};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {roundId, pickedId},
  ];
  @override
  TurnRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TurnRow(
      roundId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}round_id'],
      )!,
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      pickedId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}picked_id'],
      )!,
      pulledId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pulled_id'],
      ),
    );
  }

  @override
  $TurnsTable createAlias(String alias) {
    return $TurnsTable(attachedDatabase, alias);
  }
}

class TurnRow extends DataClass implements Insertable<TurnRow> {
  final String roundId;
  final int seq;
  final String pickedId;
  final String? pulledId;
  const TurnRow({
    required this.roundId,
    required this.seq,
    required this.pickedId,
    this.pulledId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['round_id'] = Variable<String>(roundId);
    map['seq'] = Variable<int>(seq);
    map['picked_id'] = Variable<String>(pickedId);
    if (!nullToAbsent || pulledId != null) {
      map['pulled_id'] = Variable<String>(pulledId);
    }
    return map;
  }

  TurnsCompanion toCompanion(bool nullToAbsent) {
    return TurnsCompanion(
      roundId: Value(roundId),
      seq: Value(seq),
      pickedId: Value(pickedId),
      pulledId: pulledId == null && nullToAbsent
          ? const Value.absent()
          : Value(pulledId),
    );
  }

  factory TurnRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TurnRow(
      roundId: serializer.fromJson<String>(json['roundId']),
      seq: serializer.fromJson<int>(json['seq']),
      pickedId: serializer.fromJson<String>(json['pickedId']),
      pulledId: serializer.fromJson<String?>(json['pulledId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'roundId': serializer.toJson<String>(roundId),
      'seq': serializer.toJson<int>(seq),
      'pickedId': serializer.toJson<String>(pickedId),
      'pulledId': serializer.toJson<String?>(pulledId),
    };
  }

  TurnRow copyWith({
    String? roundId,
    int? seq,
    String? pickedId,
    Value<String?> pulledId = const Value.absent(),
  }) => TurnRow(
    roundId: roundId ?? this.roundId,
    seq: seq ?? this.seq,
    pickedId: pickedId ?? this.pickedId,
    pulledId: pulledId.present ? pulledId.value : this.pulledId,
  );
  TurnRow copyWithCompanion(TurnsCompanion data) {
    return TurnRow(
      roundId: data.roundId.present ? data.roundId.value : this.roundId,
      seq: data.seq.present ? data.seq.value : this.seq,
      pickedId: data.pickedId.present ? data.pickedId.value : this.pickedId,
      pulledId: data.pulledId.present ? data.pulledId.value : this.pulledId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TurnRow(')
          ..write('roundId: $roundId, ')
          ..write('seq: $seq, ')
          ..write('pickedId: $pickedId, ')
          ..write('pulledId: $pulledId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(roundId, seq, pickedId, pulledId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TurnRow &&
          other.roundId == this.roundId &&
          other.seq == this.seq &&
          other.pickedId == this.pickedId &&
          other.pulledId == this.pulledId);
}

class TurnsCompanion extends UpdateCompanion<TurnRow> {
  final Value<String> roundId;
  final Value<int> seq;
  final Value<String> pickedId;
  final Value<String?> pulledId;
  final Value<int> rowid;
  const TurnsCompanion({
    this.roundId = const Value.absent(),
    this.seq = const Value.absent(),
    this.pickedId = const Value.absent(),
    this.pulledId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TurnsCompanion.insert({
    required String roundId,
    required int seq,
    required String pickedId,
    this.pulledId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : roundId = Value(roundId),
       seq = Value(seq),
       pickedId = Value(pickedId);
  static Insertable<TurnRow> custom({
    Expression<String>? roundId,
    Expression<int>? seq,
    Expression<String>? pickedId,
    Expression<String>? pulledId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (roundId != null) 'round_id': roundId,
      if (seq != null) 'seq': seq,
      if (pickedId != null) 'picked_id': pickedId,
      if (pulledId != null) 'pulled_id': pulledId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TurnsCompanion copyWith({
    Value<String>? roundId,
    Value<int>? seq,
    Value<String>? pickedId,
    Value<String?>? pulledId,
    Value<int>? rowid,
  }) {
    return TurnsCompanion(
      roundId: roundId ?? this.roundId,
      seq: seq ?? this.seq,
      pickedId: pickedId ?? this.pickedId,
      pulledId: pulledId ?? this.pulledId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (roundId.present) {
      map['round_id'] = Variable<String>(roundId.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (pickedId.present) {
      map['picked_id'] = Variable<String>(pickedId.value);
    }
    if (pulledId.present) {
      map['pulled_id'] = Variable<String>(pulledId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TurnsCompanion(')
          ..write('roundId: $roundId, ')
          ..write('seq: $seq, ')
          ..write('pickedId: $pickedId, ')
          ..write('pulledId: $pulledId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RoundScoresTable extends RoundScores
    with TableInfo<$RoundScoresTable, RoundScore> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoundScoresTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _roundIdMeta = const VerificationMeta(
    'roundId',
  );
  @override
  late final GeneratedColumn<String> roundId = GeneratedColumn<String>(
    'round_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _playerIdMeta = const VerificationMeta(
    'playerId',
  );
  @override
  late final GeneratedColumn<String> playerId = GeneratedColumn<String>(
    'player_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wonMeta = const VerificationMeta('won');
  @override
  late final GeneratedColumn<bool> won = GeneratedColumn<bool>(
    'won',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("won" IN (0, 1))',
    ),
  );
  static const VerificationMeta _baseMeta = const VerificationMeta('base');
  @override
  late final GeneratedColumn<int> base = GeneratedColumn<int>(
    'base',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _survivalMeta = const VerificationMeta(
    'survival',
  );
  @override
  late final GeneratedColumn<int> survival = GeneratedColumn<int>(
    'survival',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cleanMeta = const VerificationMeta('clean');
  @override
  late final GeneratedColumn<int> clean = GeneratedColumn<int>(
    'clean',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pullMeta = const VerificationMeta('pull');
  @override
  late final GeneratedColumn<int> pull = GeneratedColumn<int>(
    'pull',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    roundId,
    playerId,
    won,
    base,
    survival,
    clean,
    pull,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'round_scores';
  @override
  VerificationContext validateIntegrity(
    Insertable<RoundScore> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('round_id')) {
      context.handle(
        _roundIdMeta,
        roundId.isAcceptableOrUnknown(data['round_id']!, _roundIdMeta),
      );
    } else if (isInserting) {
      context.missing(_roundIdMeta);
    }
    if (data.containsKey('player_id')) {
      context.handle(
        _playerIdMeta,
        playerId.isAcceptableOrUnknown(data['player_id']!, _playerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_playerIdMeta);
    }
    if (data.containsKey('won')) {
      context.handle(
        _wonMeta,
        won.isAcceptableOrUnknown(data['won']!, _wonMeta),
      );
    } else if (isInserting) {
      context.missing(_wonMeta);
    }
    if (data.containsKey('base')) {
      context.handle(
        _baseMeta,
        base.isAcceptableOrUnknown(data['base']!, _baseMeta),
      );
    } else if (isInserting) {
      context.missing(_baseMeta);
    }
    if (data.containsKey('survival')) {
      context.handle(
        _survivalMeta,
        survival.isAcceptableOrUnknown(data['survival']!, _survivalMeta),
      );
    } else if (isInserting) {
      context.missing(_survivalMeta);
    }
    if (data.containsKey('clean')) {
      context.handle(
        _cleanMeta,
        clean.isAcceptableOrUnknown(data['clean']!, _cleanMeta),
      );
    } else if (isInserting) {
      context.missing(_cleanMeta);
    }
    if (data.containsKey('pull')) {
      context.handle(
        _pullMeta,
        pull.isAcceptableOrUnknown(data['pull']!, _pullMeta),
      );
    } else if (isInserting) {
      context.missing(_pullMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {roundId, playerId};
  @override
  RoundScore map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RoundScore(
      roundId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}round_id'],
      )!,
      playerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}player_id'],
      )!,
      won: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}won'],
      )!,
      base: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}base'],
      )!,
      survival: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}survival'],
      )!,
      clean: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}clean'],
      )!,
      pull: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pull'],
      )!,
    );
  }

  @override
  $RoundScoresTable createAlias(String alias) {
    return $RoundScoresTable(attachedDatabase, alias);
  }
}

class RoundScore extends DataClass implements Insertable<RoundScore> {
  final String roundId;
  final String playerId;
  final bool won;
  final int base;
  final int survival;
  final int clean;
  final int pull;
  const RoundScore({
    required this.roundId,
    required this.playerId,
    required this.won,
    required this.base,
    required this.survival,
    required this.clean,
    required this.pull,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['round_id'] = Variable<String>(roundId);
    map['player_id'] = Variable<String>(playerId);
    map['won'] = Variable<bool>(won);
    map['base'] = Variable<int>(base);
    map['survival'] = Variable<int>(survival);
    map['clean'] = Variable<int>(clean);
    map['pull'] = Variable<int>(pull);
    return map;
  }

  RoundScoresCompanion toCompanion(bool nullToAbsent) {
    return RoundScoresCompanion(
      roundId: Value(roundId),
      playerId: Value(playerId),
      won: Value(won),
      base: Value(base),
      survival: Value(survival),
      clean: Value(clean),
      pull: Value(pull),
    );
  }

  factory RoundScore.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RoundScore(
      roundId: serializer.fromJson<String>(json['roundId']),
      playerId: serializer.fromJson<String>(json['playerId']),
      won: serializer.fromJson<bool>(json['won']),
      base: serializer.fromJson<int>(json['base']),
      survival: serializer.fromJson<int>(json['survival']),
      clean: serializer.fromJson<int>(json['clean']),
      pull: serializer.fromJson<int>(json['pull']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'roundId': serializer.toJson<String>(roundId),
      'playerId': serializer.toJson<String>(playerId),
      'won': serializer.toJson<bool>(won),
      'base': serializer.toJson<int>(base),
      'survival': serializer.toJson<int>(survival),
      'clean': serializer.toJson<int>(clean),
      'pull': serializer.toJson<int>(pull),
    };
  }

  RoundScore copyWith({
    String? roundId,
    String? playerId,
    bool? won,
    int? base,
    int? survival,
    int? clean,
    int? pull,
  }) => RoundScore(
    roundId: roundId ?? this.roundId,
    playerId: playerId ?? this.playerId,
    won: won ?? this.won,
    base: base ?? this.base,
    survival: survival ?? this.survival,
    clean: clean ?? this.clean,
    pull: pull ?? this.pull,
  );
  RoundScore copyWithCompanion(RoundScoresCompanion data) {
    return RoundScore(
      roundId: data.roundId.present ? data.roundId.value : this.roundId,
      playerId: data.playerId.present ? data.playerId.value : this.playerId,
      won: data.won.present ? data.won.value : this.won,
      base: data.base.present ? data.base.value : this.base,
      survival: data.survival.present ? data.survival.value : this.survival,
      clean: data.clean.present ? data.clean.value : this.clean,
      pull: data.pull.present ? data.pull.value : this.pull,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RoundScore(')
          ..write('roundId: $roundId, ')
          ..write('playerId: $playerId, ')
          ..write('won: $won, ')
          ..write('base: $base, ')
          ..write('survival: $survival, ')
          ..write('clean: $clean, ')
          ..write('pull: $pull')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(roundId, playerId, won, base, survival, clean, pull);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RoundScore &&
          other.roundId == this.roundId &&
          other.playerId == this.playerId &&
          other.won == this.won &&
          other.base == this.base &&
          other.survival == this.survival &&
          other.clean == this.clean &&
          other.pull == this.pull);
}

class RoundScoresCompanion extends UpdateCompanion<RoundScore> {
  final Value<String> roundId;
  final Value<String> playerId;
  final Value<bool> won;
  final Value<int> base;
  final Value<int> survival;
  final Value<int> clean;
  final Value<int> pull;
  final Value<int> rowid;
  const RoundScoresCompanion({
    this.roundId = const Value.absent(),
    this.playerId = const Value.absent(),
    this.won = const Value.absent(),
    this.base = const Value.absent(),
    this.survival = const Value.absent(),
    this.clean = const Value.absent(),
    this.pull = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RoundScoresCompanion.insert({
    required String roundId,
    required String playerId,
    required bool won,
    required int base,
    required int survival,
    required int clean,
    required int pull,
    this.rowid = const Value.absent(),
  }) : roundId = Value(roundId),
       playerId = Value(playerId),
       won = Value(won),
       base = Value(base),
       survival = Value(survival),
       clean = Value(clean),
       pull = Value(pull);
  static Insertable<RoundScore> custom({
    Expression<String>? roundId,
    Expression<String>? playerId,
    Expression<bool>? won,
    Expression<int>? base,
    Expression<int>? survival,
    Expression<int>? clean,
    Expression<int>? pull,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (roundId != null) 'round_id': roundId,
      if (playerId != null) 'player_id': playerId,
      if (won != null) 'won': won,
      if (base != null) 'base': base,
      if (survival != null) 'survival': survival,
      if (clean != null) 'clean': clean,
      if (pull != null) 'pull': pull,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RoundScoresCompanion copyWith({
    Value<String>? roundId,
    Value<String>? playerId,
    Value<bool>? won,
    Value<int>? base,
    Value<int>? survival,
    Value<int>? clean,
    Value<int>? pull,
    Value<int>? rowid,
  }) {
    return RoundScoresCompanion(
      roundId: roundId ?? this.roundId,
      playerId: playerId ?? this.playerId,
      won: won ?? this.won,
      base: base ?? this.base,
      survival: survival ?? this.survival,
      clean: clean ?? this.clean,
      pull: pull ?? this.pull,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (roundId.present) {
      map['round_id'] = Variable<String>(roundId.value);
    }
    if (playerId.present) {
      map['player_id'] = Variable<String>(playerId.value);
    }
    if (won.present) {
      map['won'] = Variable<bool>(won.value);
    }
    if (base.present) {
      map['base'] = Variable<int>(base.value);
    }
    if (survival.present) {
      map['survival'] = Variable<int>(survival.value);
    }
    if (clean.present) {
      map['clean'] = Variable<int>(clean.value);
    }
    if (pull.present) {
      map['pull'] = Variable<int>(pull.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoundScoresCompanion(')
          ..write('roundId: $roundId, ')
          ..write('playerId: $playerId, ')
          ..write('won: $won, ')
          ..write('base: $base, ')
          ..write('survival: $survival, ')
          ..write('clean: $clean, ')
          ..write('pull: $pull, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UsedWordPairsTable extends UsedWordPairs
    with TableInfo<$UsedWordPairsTable, UsedWordPair> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsedWordPairsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sessions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _pairIdMeta = const VerificationMeta('pairId');
  @override
  late final GeneratedColumn<String> pairId = GeneratedColumn<String>(
    'pair_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES word_pairs (id) ON DELETE RESTRICT',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [sessionId, pairId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'used_word_pairs';
  @override
  VerificationContext validateIntegrity(
    Insertable<UsedWordPair> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('pair_id')) {
      context.handle(
        _pairIdMeta,
        pairId.isAcceptableOrUnknown(data['pair_id']!, _pairIdMeta),
      );
    } else if (isInserting) {
      context.missing(_pairIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sessionId, pairId};
  @override
  UsedWordPair map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UsedWordPair(
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      pairId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pair_id'],
      )!,
    );
  }

  @override
  $UsedWordPairsTable createAlias(String alias) {
    return $UsedWordPairsTable(attachedDatabase, alias);
  }
}

class UsedWordPair extends DataClass implements Insertable<UsedWordPair> {
  final String sessionId;
  final String pairId;
  const UsedWordPair({required this.sessionId, required this.pairId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['session_id'] = Variable<String>(sessionId);
    map['pair_id'] = Variable<String>(pairId);
    return map;
  }

  UsedWordPairsCompanion toCompanion(bool nullToAbsent) {
    return UsedWordPairsCompanion(
      sessionId: Value(sessionId),
      pairId: Value(pairId),
    );
  }

  factory UsedWordPair.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UsedWordPair(
      sessionId: serializer.fromJson<String>(json['sessionId']),
      pairId: serializer.fromJson<String>(json['pairId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sessionId': serializer.toJson<String>(sessionId),
      'pairId': serializer.toJson<String>(pairId),
    };
  }

  UsedWordPair copyWith({String? sessionId, String? pairId}) => UsedWordPair(
    sessionId: sessionId ?? this.sessionId,
    pairId: pairId ?? this.pairId,
  );
  UsedWordPair copyWithCompanion(UsedWordPairsCompanion data) {
    return UsedWordPair(
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      pairId: data.pairId.present ? data.pairId.value : this.pairId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UsedWordPair(')
          ..write('sessionId: $sessionId, ')
          ..write('pairId: $pairId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(sessionId, pairId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UsedWordPair &&
          other.sessionId == this.sessionId &&
          other.pairId == this.pairId);
}

class UsedWordPairsCompanion extends UpdateCompanion<UsedWordPair> {
  final Value<String> sessionId;
  final Value<String> pairId;
  final Value<int> rowid;
  const UsedWordPairsCompanion({
    this.sessionId = const Value.absent(),
    this.pairId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UsedWordPairsCompanion.insert({
    required String sessionId,
    required String pairId,
    this.rowid = const Value.absent(),
  }) : sessionId = Value(sessionId),
       pairId = Value(pairId);
  static Insertable<UsedWordPair> custom({
    Expression<String>? sessionId,
    Expression<String>? pairId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sessionId != null) 'session_id': sessionId,
      if (pairId != null) 'pair_id': pairId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UsedWordPairsCompanion copyWith({
    Value<String>? sessionId,
    Value<String>? pairId,
    Value<int>? rowid,
  }) {
    return UsedWordPairsCompanion(
      sessionId: sessionId ?? this.sessionId,
      pairId: pairId ?? this.pairId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (pairId.present) {
      map['pair_id'] = Variable<String>(pairId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsedWordPairsCompanion(')
          ..write('sessionId: $sessionId, ')
          ..write('pairId: $pairId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$HayoooDatabase extends GeneratedDatabase {
  _$HayoooDatabase(QueryExecutor e) : super(e);
  $HayoooDatabaseManager get managers => $HayoooDatabaseManager(this);
  late final $BankMetaTable bankMeta = $BankMetaTable(this);
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $WordPairsTable wordPairs = $WordPairsTable(this);
  late final $PlayersTable players = $PlayersTable(this);
  late final $SessionsTable sessions = $SessionsTable(this);
  late final $SessionCategoriesTable sessionCategories =
      $SessionCategoriesTable(this);
  late final $SessionPlayersTable sessionPlayers = $SessionPlayersTable(this);
  late final $RoundsTable rounds = $RoundsTable(this);
  late final $ActiveRoundsTable activeRounds = $ActiveRoundsTable(this);
  late final $RoundPlayersTable roundPlayers = $RoundPlayersTable(this);
  late final $TurnsTable turns = $TurnsTable(this);
  late final $RoundScoresTable roundScores = $RoundScoresTable(this);
  late final $UsedWordPairsTable usedWordPairs = $UsedWordPairsTable(this);
  late final Index categoryAccess = Index(
    'category_access',
    'CREATE INDEX category_access ON categories (enabled, access, position)',
  );
  late final Index categoryPairs = Index(
    'category_pairs',
    'CREATE INDEX category_pairs ON word_pairs (category_id, enabled)',
  );
  late final Index sessionStatus = Index(
    'session_status',
    'CREATE INDEX session_status ON rounds (session_id, status)',
  );
  late final Index playerScores = Index(
    'player_scores',
    'CREATE INDEX player_scores ON round_scores (player_id, round_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    bankMeta,
    categories,
    wordPairs,
    players,
    sessions,
    sessionCategories,
    sessionPlayers,
    rounds,
    activeRounds,
    roundPlayers,
    turns,
    roundScores,
    usedWordPairs,
    categoryAccess,
    categoryPairs,
    sessionStatus,
    playerScores,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('session_categories', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('session_players', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('rounds', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('active_rounds', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'rounds',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('round_players', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'rounds',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('turns', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('used_word_pairs', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$BankMetaTableCreateCompanionBuilder = BankMetaCompanion Function({
  Value<int> id,
  required int version,
});
typedef $$BankMetaTableUpdateCompanionBuilder = BankMetaCompanion Function({
  Value<int> id,
  Value<int> version,
});

class $$BankMetaTableFilterComposer
    extends Composer<_$HayoooDatabase, $BankMetaTable> {
  $$BankMetaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BankMetaTableOrderingComposer
    extends Composer<_$HayoooDatabase, $BankMetaTable> {
  $$BankMetaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BankMetaTableAnnotationComposer
    extends Composer<_$HayoooDatabase, $BankMetaTable> {
  $$BankMetaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);
}

class $$BankMetaTableTableManager
    extends
        RootTableManager<
          _$HayoooDatabase,
          $BankMetaTable,
          BankVersion,
          $$BankMetaTableFilterComposer,
          $$BankMetaTableOrderingComposer,
          $$BankMetaTableAnnotationComposer,
          $$BankMetaTableCreateCompanionBuilder,
          $$BankMetaTableUpdateCompanionBuilder,
          (
            BankVersion,
            BaseReferences<_$HayoooDatabase, $BankMetaTable, BankVersion>,
          ),
          BankVersion,
          PrefetchHooks Function()
        > {
  $$BankMetaTableTableManager(_$HayoooDatabase db, $BankMetaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BankMetaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BankMetaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BankMetaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> version = const Value.absent(),
          }) => BankMetaCompanion(id: id, version: version),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int version,
          }) => BankMetaCompanion.insert(id: id, version: version),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BankMetaTable, BankVersion>(table),
                  BaseReferences<_$HayoooDatabase, $BankMetaTable, BankVersion>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BankMetaTableProcessedTableManager =
    ProcessedTableManager<
      _$HayoooDatabase,
      $BankMetaTable,
      BankVersion,
      $$BankMetaTableFilterComposer,
      $$BankMetaTableOrderingComposer,
      $$BankMetaTableAnnotationComposer,
      $$BankMetaTableCreateCompanionBuilder,
      $$BankMetaTableUpdateCompanionBuilder,
      (
        BankVersion,
        BaseReferences<_$HayoooDatabase, $BankMetaTable, BankVersion>,
      ),
      BankVersion,
      PrefetchHooks Function()
    >;
typedef $$CategoriesTableCreateCompanionBuilder = CategoriesCompanion Function({
  required String id,
  required String name,
  required int position,
  required String access,
  required bool enabled,
  Value<int> rowid,
});
typedef $$CategoriesTableUpdateCompanionBuilder = CategoriesCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<int> position,
  Value<String> access,
  Value<bool> enabled,
  Value<int> rowid,
});

final class $$CategoriesTableReferences
    extends BaseReferences<_$HayoooDatabase, $CategoriesTable, CategoryRow> {
  $$CategoriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$WordPairsTable, List<PairRow>>
  _wordPairsRefsTable(_$HayoooDatabase db) => MultiTypedResultKey.fromTable(
    db.wordPairs,
    aliasName: 'categories__id__word_pairs__category_id',
  );

  $$WordPairsTableProcessedTableManager get wordPairsRefs {
    final manager = $$WordPairsTableTableManager(
      $_db,
      $_db.wordPairs,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_wordPairsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SessionCategoriesTable, List<SessionCategory>>
  _sessionCategoriesRefsTable(_$HayoooDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.sessionCategories,
        aliasName: 'categories__id__session_categories__category_id',
      );

  $$SessionCategoriesTableProcessedTableManager get sessionCategoriesRefs {
    final manager = $$SessionCategoriesTableTableManager(
      $_db,
      $_db.sessionCategories,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _sessionCategoriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CategoriesTableFilterComposer
    extends Composer<_$HayoooDatabase, $CategoriesTable> {
  $$CategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get access => $composableBuilder(
    column: $table.access,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> wordPairsRefs(
    Expression<bool> Function($$WordPairsTableFilterComposer f) f,
  ) {
    final $$WordPairsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wordPairs,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordPairsTableFilterComposer(
            $db: $db,
            $table: $db.wordPairs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> sessionCategoriesRefs(
    Expression<bool> Function($$SessionCategoriesTableFilterComposer f) f,
  ) {
    final $$SessionCategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionCategories,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionCategoriesTableFilterComposer(
            $db: $db,
            $table: $db.sessionCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriesTableOrderingComposer
    extends Composer<_$HayoooDatabase, $CategoriesTable> {
  $$CategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get access => $composableBuilder(
    column: $table.access,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoriesTableAnnotationComposer
    extends Composer<_$HayoooDatabase, $CategoriesTable> {
  $$CategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get access =>
      $composableBuilder(column: $table.access, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  Expression<T> wordPairsRefs<T extends Object>(
    Expression<T> Function($$WordPairsTableAnnotationComposer a) f,
  ) {
    final $$WordPairsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wordPairs,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordPairsTableAnnotationComposer(
            $db: $db,
            $table: $db.wordPairs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> sessionCategoriesRefs<T extends Object>(
    Expression<T> Function($$SessionCategoriesTableAnnotationComposer a) f,
  ) {
    final $$SessionCategoriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.sessionCategories,
          getReferencedColumn: (t) => t.categoryId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$SessionCategoriesTableAnnotationComposer(
                $db: $db,
                $table: $db.sessionCategories,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$CategoriesTableTableManager
    extends
        RootTableManager<
          _$HayoooDatabase,
          $CategoriesTable,
          CategoryRow,
          $$CategoriesTableFilterComposer,
          $$CategoriesTableOrderingComposer,
          $$CategoriesTableAnnotationComposer,
          $$CategoriesTableCreateCompanionBuilder,
          $$CategoriesTableUpdateCompanionBuilder,
          (CategoryRow, $$CategoriesTableReferences),
          CategoryRow,
          PrefetchHooks Function({
            bool wordPairsRefs,
            bool sessionCategoriesRefs,
          })
        > {
  $$CategoriesTableTableManager(_$HayoooDatabase db, $CategoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> access = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion(
                id: id,
                name: name,
                position: position,
                access: access,
                enabled: enabled,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required int position,
                required String access,
                required bool enabled,
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion.insert(
                id: id,
                name: name,
                position: position,
                access: access,
                enabled: enabled,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoriesTable, CategoryRow>(table),
                  $$CategoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({wordPairsRefs = false, sessionCategoriesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (wordPairsRefs) db.wordPairs,
                    if (sessionCategoriesRefs) db.sessionCategories,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (wordPairsRefs)
                        await $_getPrefetchedDataByColumns<
                          CategoryRow,
                          $CategoriesTable,
                          PairRow,
                          $WordPairsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CategoriesTableReferences
                              ._wordPairsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).wordPairsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'category_id',
                          typedResults: items,
                        ),
                      if (sessionCategoriesRefs)
                        await $_getPrefetchedDataByColumns<
                          CategoryRow,
                          $CategoriesTable,
                          SessionCategory,
                          $SessionCategoriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$CategoriesTableReferences
                              ._sessionCategoriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).sessionCategoriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'category_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$HayoooDatabase,
      $CategoriesTable,
      CategoryRow,
      $$CategoriesTableFilterComposer,
      $$CategoriesTableOrderingComposer,
      $$CategoriesTableAnnotationComposer,
      $$CategoriesTableCreateCompanionBuilder,
      $$CategoriesTableUpdateCompanionBuilder,
      (CategoryRow, $$CategoriesTableReferences),
      CategoryRow,
      PrefetchHooks Function({bool wordPairsRefs, bool sessionCategoriesRefs})
    >;
typedef $$WordPairsTableCreateCompanionBuilder = WordPairsCompanion Function({
  required String id,
  required String categoryId,
  required String wordA,
  required String wordB,
  required String difficulty,
  required bool enabled,
  Value<int> rowid,
});
typedef $$WordPairsTableUpdateCompanionBuilder = WordPairsCompanion Function({
  Value<String> id,
  Value<String> categoryId,
  Value<String> wordA,
  Value<String> wordB,
  Value<String> difficulty,
  Value<bool> enabled,
  Value<int> rowid,
});

final class $$WordPairsTableReferences
    extends BaseReferences<_$HayoooDatabase, $WordPairsTable, PairRow> {
  $$WordPairsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CategoriesTable _categoryIdTable(_$HayoooDatabase db) =>
      db.categories.createAlias('word_pairs__category_id__categories__id');

  $$CategoriesTableProcessedTableManager get categoryId {
    final $_column = $_itemColumn<String>('category_id')!;

    final manager = $$CategoriesTableTableManager(
      $_db,
      $_db.categories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$RoundsTable, List<Round>> _roundsRefsTable(
    _$HayoooDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.rounds,
    aliasName: 'word_pairs__id__rounds__pair_id',
  );

  $$RoundsTableProcessedTableManager get roundsRefs {
    final manager = $$RoundsTableTableManager(
      $_db,
      $_db.rounds,
    ).filter((f) => f.pairId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_roundsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$UsedWordPairsTable, List<UsedWordPair>>
  _usedWordPairsRefsTable(_$HayoooDatabase db) => MultiTypedResultKey.fromTable(
    db.usedWordPairs,
    aliasName: 'word_pairs__id__used_word_pairs__pair_id',
  );

  $$UsedWordPairsTableProcessedTableManager get usedWordPairsRefs {
    final manager = $$UsedWordPairsTableTableManager(
      $_db,
      $_db.usedWordPairs,
    ).filter((f) => f.pairId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_usedWordPairsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WordPairsTableFilterComposer
    extends Composer<_$HayoooDatabase, $WordPairsTable> {
  $$WordPairsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wordA => $composableBuilder(
    column: $table.wordA,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wordB => $composableBuilder(
    column: $table.wordB,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  $$CategoriesTableFilterComposer get categoryId {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableFilterComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> roundsRefs(
    Expression<bool> Function($$RoundsTableFilterComposer f) f,
  ) {
    final $$RoundsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.rounds,
      getReferencedColumn: (t) => t.pairId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoundsTableFilterComposer(
            $db: $db,
            $table: $db.rounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> usedWordPairsRefs(
    Expression<bool> Function($$UsedWordPairsTableFilterComposer f) f,
  ) {
    final $$UsedWordPairsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.usedWordPairs,
      getReferencedColumn: (t) => t.pairId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsedWordPairsTableFilterComposer(
            $db: $db,
            $table: $db.usedWordPairs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WordPairsTableOrderingComposer
    extends Composer<_$HayoooDatabase, $WordPairsTable> {
  $$WordPairsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wordA => $composableBuilder(
    column: $table.wordA,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wordB => $composableBuilder(
    column: $table.wordB,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  $$CategoriesTableOrderingComposer get categoryId {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WordPairsTableAnnotationComposer
    extends Composer<_$HayoooDatabase, $WordPairsTable> {
  $$WordPairsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get wordA =>
      $composableBuilder(column: $table.wordA, builder: (column) => column);

  GeneratedColumn<String> get wordB =>
      $composableBuilder(column: $table.wordB, builder: (column) => column);

  GeneratedColumn<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  $$CategoriesTableAnnotationComposer get categoryId {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> roundsRefs<T extends Object>(
    Expression<T> Function($$RoundsTableAnnotationComposer a) f,
  ) {
    final $$RoundsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.rounds,
      getReferencedColumn: (t) => t.pairId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoundsTableAnnotationComposer(
            $db: $db,
            $table: $db.rounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> usedWordPairsRefs<T extends Object>(
    Expression<T> Function($$UsedWordPairsTableAnnotationComposer a) f,
  ) {
    final $$UsedWordPairsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.usedWordPairs,
      getReferencedColumn: (t) => t.pairId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsedWordPairsTableAnnotationComposer(
            $db: $db,
            $table: $db.usedWordPairs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WordPairsTableTableManager
    extends
        RootTableManager<
          _$HayoooDatabase,
          $WordPairsTable,
          PairRow,
          $$WordPairsTableFilterComposer,
          $$WordPairsTableOrderingComposer,
          $$WordPairsTableAnnotationComposer,
          $$WordPairsTableCreateCompanionBuilder,
          $$WordPairsTableUpdateCompanionBuilder,
          (PairRow, $$WordPairsTableReferences),
          PairRow,
          PrefetchHooks Function({
            bool categoryId,
            bool roundsRefs,
            bool usedWordPairsRefs,
          })
        > {
  $$WordPairsTableTableManager(_$HayoooDatabase db, $WordPairsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WordPairsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WordPairsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WordPairsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> categoryId = const Value.absent(),
                Value<String> wordA = const Value.absent(),
                Value<String> wordB = const Value.absent(),
                Value<String> difficulty = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WordPairsCompanion(
                id: id,
                categoryId: categoryId,
                wordA: wordA,
                wordB: wordB,
                difficulty: difficulty,
                enabled: enabled,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String categoryId,
                required String wordA,
                required String wordB,
                required String difficulty,
                required bool enabled,
                Value<int> rowid = const Value.absent(),
              }) => WordPairsCompanion.insert(
                id: id,
                categoryId: categoryId,
                wordA: wordA,
                wordB: wordB,
                difficulty: difficulty,
                enabled: enabled,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WordPairsTable, PairRow>(table),
                  $$WordPairsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                categoryId = false,
                roundsRefs = false,
                usedWordPairsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (roundsRefs) db.rounds,
                    if (usedWordPairsRefs) db.usedWordPairs,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (categoryId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.categoryId,
                            referencedTable: $$WordPairsTableReferences
                                ._categoryIdTable(db),
                            referencedColumn: $$WordPairsTableReferences
                                ._categoryIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (roundsRefs)
                        await $_getPrefetchedDataByColumns<
                          PairRow,
                          $WordPairsTable,
                          Round,
                          $RoundsTable
                        >(
                          currentTable: table,
                          referencedTable: $$WordPairsTableReferences
                              ._roundsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WordPairsTableReferences(
                                db,
                                table,
                                p0,
                              ).roundsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pair_id',
                          typedResults: items,
                        ),
                      if (usedWordPairsRefs)
                        await $_getPrefetchedDataByColumns<
                          PairRow,
                          $WordPairsTable,
                          UsedWordPair,
                          $UsedWordPairsTable
                        >(
                          currentTable: table,
                          referencedTable: $$WordPairsTableReferences
                              ._usedWordPairsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WordPairsTableReferences(
                                db,
                                table,
                                p0,
                              ).usedWordPairsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pair_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$WordPairsTableProcessedTableManager =
    ProcessedTableManager<
      _$HayoooDatabase,
      $WordPairsTable,
      PairRow,
      $$WordPairsTableFilterComposer,
      $$WordPairsTableOrderingComposer,
      $$WordPairsTableAnnotationComposer,
      $$WordPairsTableCreateCompanionBuilder,
      $$WordPairsTableUpdateCompanionBuilder,
      (PairRow, $$WordPairsTableReferences),
      PairRow,
      PrefetchHooks Function({
        bool categoryId,
        bool roundsRefs,
        bool usedWordPairsRefs,
      })
    >;
typedef $$PlayersTableCreateCompanionBuilder = PlayersCompanion Function({
  required String id,
  required String name,
  Value<int?> seatOrder,
  Value<int> rowid,
});
typedef $$PlayersTableUpdateCompanionBuilder = PlayersCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<int?> seatOrder,
  Value<int> rowid,
});

final class $$PlayersTableReferences
    extends BaseReferences<_$HayoooDatabase, $PlayersTable, PlayerRow> {
  $$PlayersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SessionPlayersTable, List<SessionPlayer>>
  _sessionPlayersRefsTable(_$HayoooDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.sessionPlayers,
        aliasName: 'players__id__session_players__player_id',
      );

  $$SessionPlayersTableProcessedTableManager get sessionPlayersRefs {
    final manager = $$SessionPlayersTableTableManager(
      $_db,
      $_db.sessionPlayers,
    ).filter((f) => f.playerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_sessionPlayersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ActiveRoundsTable, List<ActiveRound>>
  _asSpeakerTable(_$HayoooDatabase db) => MultiTypedResultKey.fromTable(
    db.activeRounds,
    aliasName: 'players__id__active_rounds__speaker_id',
  );

  $$ActiveRoundsTableProcessedTableManager get asSpeaker {
    final manager = $$ActiveRoundsTableTableManager(
      $_db,
      $_db.activeRounds,
    ).filter((f) => f.speakerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_asSpeakerTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ActiveRoundsTable, List<ActiveRound>>
  _asCandidateTable(_$HayoooDatabase db) => MultiTypedResultKey.fromTable(
    db.activeRounds,
    aliasName: 'players__id__active_rounds__candidate_id',
  );

  $$ActiveRoundsTableProcessedTableManager get asCandidate {
    final manager = $$ActiveRoundsTableTableManager(
      $_db,
      $_db.activeRounds,
    ).filter((f) => f.candidateId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_asCandidateTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RoundPlayersTable, List<RoundPlayer>>
  _roundPlayersRefsTable(_$HayoooDatabase db) => MultiTypedResultKey.fromTable(
    db.roundPlayers,
    aliasName: 'players__id__round_players__player_id',
  );

  $$RoundPlayersTableProcessedTableManager get roundPlayersRefs {
    final manager = $$RoundPlayersTableTableManager(
      $_db,
      $_db.roundPlayers,
    ).filter((f) => f.playerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_roundPlayersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PlayersTableFilterComposer
    extends Composer<_$HayoooDatabase, $PlayersTable> {
  $$PlayersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seatOrder => $composableBuilder(
    column: $table.seatOrder,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> sessionPlayersRefs(
    Expression<bool> Function($$SessionPlayersTableFilterComposer f) f,
  ) {
    final $$SessionPlayersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionPlayers,
      getReferencedColumn: (t) => t.playerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionPlayersTableFilterComposer(
            $db: $db,
            $table: $db.sessionPlayers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> asSpeaker(
    Expression<bool> Function($$ActiveRoundsTableFilterComposer f) f,
  ) {
    final $$ActiveRoundsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.activeRounds,
      getReferencedColumn: (t) => t.speakerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActiveRoundsTableFilterComposer(
            $db: $db,
            $table: $db.activeRounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> asCandidate(
    Expression<bool> Function($$ActiveRoundsTableFilterComposer f) f,
  ) {
    final $$ActiveRoundsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.activeRounds,
      getReferencedColumn: (t) => t.candidateId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActiveRoundsTableFilterComposer(
            $db: $db,
            $table: $db.activeRounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> roundPlayersRefs(
    Expression<bool> Function($$RoundPlayersTableFilterComposer f) f,
  ) {
    final $$RoundPlayersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.roundPlayers,
      getReferencedColumn: (t) => t.playerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoundPlayersTableFilterComposer(
            $db: $db,
            $table: $db.roundPlayers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlayersTableOrderingComposer
    extends Composer<_$HayoooDatabase, $PlayersTable> {
  $$PlayersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seatOrder => $composableBuilder(
    column: $table.seatOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlayersTableAnnotationComposer
    extends Composer<_$HayoooDatabase, $PlayersTable> {
  $$PlayersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get seatOrder =>
      $composableBuilder(column: $table.seatOrder, builder: (column) => column);

  Expression<T> sessionPlayersRefs<T extends Object>(
    Expression<T> Function($$SessionPlayersTableAnnotationComposer a) f,
  ) {
    final $$SessionPlayersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionPlayers,
      getReferencedColumn: (t) => t.playerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionPlayersTableAnnotationComposer(
            $db: $db,
            $table: $db.sessionPlayers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> asSpeaker<T extends Object>(
    Expression<T> Function($$ActiveRoundsTableAnnotationComposer a) f,
  ) {
    final $$ActiveRoundsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.activeRounds,
      getReferencedColumn: (t) => t.speakerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActiveRoundsTableAnnotationComposer(
            $db: $db,
            $table: $db.activeRounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> asCandidate<T extends Object>(
    Expression<T> Function($$ActiveRoundsTableAnnotationComposer a) f,
  ) {
    final $$ActiveRoundsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.activeRounds,
      getReferencedColumn: (t) => t.candidateId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActiveRoundsTableAnnotationComposer(
            $db: $db,
            $table: $db.activeRounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> roundPlayersRefs<T extends Object>(
    Expression<T> Function($$RoundPlayersTableAnnotationComposer a) f,
  ) {
    final $$RoundPlayersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.roundPlayers,
      getReferencedColumn: (t) => t.playerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoundPlayersTableAnnotationComposer(
            $db: $db,
            $table: $db.roundPlayers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlayersTableTableManager
    extends
        RootTableManager<
          _$HayoooDatabase,
          $PlayersTable,
          PlayerRow,
          $$PlayersTableFilterComposer,
          $$PlayersTableOrderingComposer,
          $$PlayersTableAnnotationComposer,
          $$PlayersTableCreateCompanionBuilder,
          $$PlayersTableUpdateCompanionBuilder,
          (PlayerRow, $$PlayersTableReferences),
          PlayerRow,
          PrefetchHooks Function({
            bool sessionPlayersRefs,
            bool asSpeaker,
            bool asCandidate,
            bool roundPlayersRefs,
          })
        > {
  $$PlayersTableTableManager(_$HayoooDatabase db, $PlayersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlayersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlayersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlayersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int?> seatOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlayersCompanion(
                id: id,
                name: name,
                seatOrder: seatOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<int?> seatOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlayersCompanion.insert(
                id: id,
                name: name,
                seatOrder: seatOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlayersTable, PlayerRow>(table),
                  $$PlayersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                sessionPlayersRefs = false,
                asSpeaker = false,
                asCandidate = false,
                roundPlayersRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (sessionPlayersRefs) db.sessionPlayers,
                    if (asSpeaker) db.activeRounds,
                    if (asCandidate) db.activeRounds,
                    if (roundPlayersRefs) db.roundPlayers,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (sessionPlayersRefs)
                        await $_getPrefetchedDataByColumns<
                          PlayerRow,
                          $PlayersTable,
                          SessionPlayer,
                          $SessionPlayersTable
                        >(
                          currentTable: table,
                          referencedTable: $$PlayersTableReferences
                              ._sessionPlayersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PlayersTableReferences(
                                db,
                                table,
                                p0,
                              ).sessionPlayersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'player_id',
                          typedResults: items,
                        ),
                      if (asSpeaker)
                        await $_getPrefetchedDataByColumns<
                          PlayerRow,
                          $PlayersTable,
                          ActiveRound,
                          $ActiveRoundsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PlayersTableReferences
                              ._asSpeakerTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PlayersTableReferences(db, table, p0).asSpeaker,
                          currentColumn: 'id',
                          referencedColumn: 'speaker_id',
                          typedResults: items,
                        ),
                      if (asCandidate)
                        await $_getPrefetchedDataByColumns<
                          PlayerRow,
                          $PlayersTable,
                          ActiveRound,
                          $ActiveRoundsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PlayersTableReferences
                              ._asCandidateTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PlayersTableReferences(
                                db,
                                table,
                                p0,
                              ).asCandidate,
                          currentColumn: 'id',
                          referencedColumn: 'candidate_id',
                          typedResults: items,
                        ),
                      if (roundPlayersRefs)
                        await $_getPrefetchedDataByColumns<
                          PlayerRow,
                          $PlayersTable,
                          RoundPlayer,
                          $RoundPlayersTable
                        >(
                          currentTable: table,
                          referencedTable: $$PlayersTableReferences
                              ._roundPlayersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PlayersTableReferences(
                                db,
                                table,
                                p0,
                              ).roundPlayersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'player_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PlayersTableProcessedTableManager =
    ProcessedTableManager<
      _$HayoooDatabase,
      $PlayersTable,
      PlayerRow,
      $$PlayersTableFilterComposer,
      $$PlayersTableOrderingComposer,
      $$PlayersTableAnnotationComposer,
      $$PlayersTableCreateCompanionBuilder,
      $$PlayersTableUpdateCompanionBuilder,
      (PlayerRow, $$PlayersTableReferences),
      PlayerRow,
      PrefetchHooks Function({
        bool sessionPlayersRefs,
        bool asSpeaker,
        bool asCandidate,
        bool roundPlayersRefs,
      })
    >;
typedef $$SessionsTableCreateCompanionBuilder = SessionsCompanion Function({
  required String id,
  Value<int?> singleton,
  Value<String> title,
  required int revision,
  required String setupStep,
  required String configJson,
  required int timerSeconds,
  required String categoryMode,
  required int completedRounds,
  Value<int> rowid,
});
typedef $$SessionsTableUpdateCompanionBuilder = SessionsCompanion Function({
  Value<String> id,
  Value<int?> singleton,
  Value<String> title,
  Value<int> revision,
  Value<String> setupStep,
  Value<String> configJson,
  Value<int> timerSeconds,
  Value<String> categoryMode,
  Value<int> completedRounds,
  Value<int> rowid,
});

final class $$SessionsTableReferences
    extends BaseReferences<_$HayoooDatabase, $SessionsTable, Session> {
  $$SessionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SessionCategoriesTable, List<SessionCategory>>
  _sessionCategoriesRefsTable(_$HayoooDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.sessionCategories,
        aliasName: 'sessions__id__session_categories__session_id',
      );

  $$SessionCategoriesTableProcessedTableManager get sessionCategoriesRefs {
    final manager = $$SessionCategoriesTableTableManager(
      $_db,
      $_db.sessionCategories,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _sessionCategoriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SessionPlayersTable, List<SessionPlayer>>
  _sessionPlayersRefsTable(_$HayoooDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.sessionPlayers,
        aliasName: 'sessions__id__session_players__session_id',
      );

  $$SessionPlayersTableProcessedTableManager get sessionPlayersRefs {
    final manager = $$SessionPlayersTableTableManager(
      $_db,
      $_db.sessionPlayers,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_sessionPlayersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RoundsTable, List<Round>> _roundsRefsTable(
    _$HayoooDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.rounds,
    aliasName: 'sessions__id__rounds__session_id',
  );

  $$RoundsTableProcessedTableManager get roundsRefs {
    final manager = $$RoundsTableTableManager(
      $_db,
      $_db.rounds,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_roundsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ActiveRoundsTable, List<ActiveRound>>
  _activeRoundsRefsTable(_$HayoooDatabase db) => MultiTypedResultKey.fromTable(
    db.activeRounds,
    aliasName: 'sessions__id__active_rounds__session_id',
  );

  $$ActiveRoundsTableProcessedTableManager get activeRoundsRefs {
    final manager = $$ActiveRoundsTableTableManager(
      $_db,
      $_db.activeRounds,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_activeRoundsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$UsedWordPairsTable, List<UsedWordPair>>
  _usedWordPairsRefsTable(_$HayoooDatabase db) => MultiTypedResultKey.fromTable(
    db.usedWordPairs,
    aliasName: 'sessions__id__used_word_pairs__session_id',
  );

  $$UsedWordPairsTableProcessedTableManager get usedWordPairsRefs {
    final manager = $$UsedWordPairsTableTableManager(
      $_db,
      $_db.usedWordPairs,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_usedWordPairsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SessionsTableFilterComposer
    extends Composer<_$HayoooDatabase, $SessionsTable> {
  $$SessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get singleton => $composableBuilder(
    column: $table.singleton,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get setupStep => $composableBuilder(
    column: $table.setupStep,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get configJson => $composableBuilder(
    column: $table.configJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get timerSeconds => $composableBuilder(
    column: $table.timerSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryMode => $composableBuilder(
    column: $table.categoryMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completedRounds => $composableBuilder(
    column: $table.completedRounds,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> sessionCategoriesRefs(
    Expression<bool> Function($$SessionCategoriesTableFilterComposer f) f,
  ) {
    final $$SessionCategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionCategories,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionCategoriesTableFilterComposer(
            $db: $db,
            $table: $db.sessionCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> sessionPlayersRefs(
    Expression<bool> Function($$SessionPlayersTableFilterComposer f) f,
  ) {
    final $$SessionPlayersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionPlayers,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionPlayersTableFilterComposer(
            $db: $db,
            $table: $db.sessionPlayers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> roundsRefs(
    Expression<bool> Function($$RoundsTableFilterComposer f) f,
  ) {
    final $$RoundsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.rounds,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoundsTableFilterComposer(
            $db: $db,
            $table: $db.rounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> activeRoundsRefs(
    Expression<bool> Function($$ActiveRoundsTableFilterComposer f) f,
  ) {
    final $$ActiveRoundsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.activeRounds,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActiveRoundsTableFilterComposer(
            $db: $db,
            $table: $db.activeRounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> usedWordPairsRefs(
    Expression<bool> Function($$UsedWordPairsTableFilterComposer f) f,
  ) {
    final $$UsedWordPairsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.usedWordPairs,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsedWordPairsTableFilterComposer(
            $db: $db,
            $table: $db.usedWordPairs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SessionsTableOrderingComposer
    extends Composer<_$HayoooDatabase, $SessionsTable> {
  $$SessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get singleton => $composableBuilder(
    column: $table.singleton,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get setupStep => $composableBuilder(
    column: $table.setupStep,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get configJson => $composableBuilder(
    column: $table.configJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get timerSeconds => $composableBuilder(
    column: $table.timerSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryMode => $composableBuilder(
    column: $table.categoryMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completedRounds => $composableBuilder(
    column: $table.completedRounds,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SessionsTableAnnotationComposer
    extends Composer<_$HayoooDatabase, $SessionsTable> {
  $$SessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get singleton =>
      $composableBuilder(column: $table.singleton, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<String> get setupStep =>
      $composableBuilder(column: $table.setupStep, builder: (column) => column);

  GeneratedColumn<String> get configJson => $composableBuilder(
    column: $table.configJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get timerSeconds => $composableBuilder(
    column: $table.timerSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoryMode => $composableBuilder(
    column: $table.categoryMode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get completedRounds => $composableBuilder(
    column: $table.completedRounds,
    builder: (column) => column,
  );

  Expression<T> sessionCategoriesRefs<T extends Object>(
    Expression<T> Function($$SessionCategoriesTableAnnotationComposer a) f,
  ) {
    final $$SessionCategoriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.sessionCategories,
          getReferencedColumn: (t) => t.sessionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$SessionCategoriesTableAnnotationComposer(
                $db: $db,
                $table: $db.sessionCategories,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> sessionPlayersRefs<T extends Object>(
    Expression<T> Function($$SessionPlayersTableAnnotationComposer a) f,
  ) {
    final $$SessionPlayersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionPlayers,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionPlayersTableAnnotationComposer(
            $db: $db,
            $table: $db.sessionPlayers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> roundsRefs<T extends Object>(
    Expression<T> Function($$RoundsTableAnnotationComposer a) f,
  ) {
    final $$RoundsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.rounds,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoundsTableAnnotationComposer(
            $db: $db,
            $table: $db.rounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> activeRoundsRefs<T extends Object>(
    Expression<T> Function($$ActiveRoundsTableAnnotationComposer a) f,
  ) {
    final $$ActiveRoundsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.activeRounds,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActiveRoundsTableAnnotationComposer(
            $db: $db,
            $table: $db.activeRounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> usedWordPairsRefs<T extends Object>(
    Expression<T> Function($$UsedWordPairsTableAnnotationComposer a) f,
  ) {
    final $$UsedWordPairsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.usedWordPairs,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsedWordPairsTableAnnotationComposer(
            $db: $db,
            $table: $db.usedWordPairs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SessionsTableTableManager
    extends
        RootTableManager<
          _$HayoooDatabase,
          $SessionsTable,
          Session,
          $$SessionsTableFilterComposer,
          $$SessionsTableOrderingComposer,
          $$SessionsTableAnnotationComposer,
          $$SessionsTableCreateCompanionBuilder,
          $$SessionsTableUpdateCompanionBuilder,
          (Session, $$SessionsTableReferences),
          Session,
          PrefetchHooks Function({
            bool sessionCategoriesRefs,
            bool sessionPlayersRefs,
            bool roundsRefs,
            bool activeRoundsRefs,
            bool usedWordPairsRefs,
          })
        > {
  $$SessionsTableTableManager(_$HayoooDatabase db, $SessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int?> singleton = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<String> setupStep = const Value.absent(),
                Value<String> configJson = const Value.absent(),
                Value<int> timerSeconds = const Value.absent(),
                Value<String> categoryMode = const Value.absent(),
                Value<int> completedRounds = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SessionsCompanion(
                id: id,
                singleton: singleton,
                title: title,
                revision: revision,
                setupStep: setupStep,
                configJson: configJson,
                timerSeconds: timerSeconds,
                categoryMode: categoryMode,
                completedRounds: completedRounds,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<int?> singleton = const Value.absent(),
                Value<String> title = const Value.absent(),
                required int revision,
                required String setupStep,
                required String configJson,
                required int timerSeconds,
                required String categoryMode,
                required int completedRounds,
                Value<int> rowid = const Value.absent(),
              }) => SessionsCompanion.insert(
                id: id,
                singleton: singleton,
                title: title,
                revision: revision,
                setupStep: setupStep,
                configJson: configJson,
                timerSeconds: timerSeconds,
                categoryMode: categoryMode,
                completedRounds: completedRounds,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SessionsTable, Session>(table),
                  $$SessionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                sessionCategoriesRefs = false,
                sessionPlayersRefs = false,
                roundsRefs = false,
                activeRoundsRefs = false,
                usedWordPairsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (sessionCategoriesRefs) db.sessionCategories,
                    if (sessionPlayersRefs) db.sessionPlayers,
                    if (roundsRefs) db.rounds,
                    if (activeRoundsRefs) db.activeRounds,
                    if (usedWordPairsRefs) db.usedWordPairs,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (sessionCategoriesRefs)
                        await $_getPrefetchedDataByColumns<
                          Session,
                          $SessionsTable,
                          SessionCategory,
                          $SessionCategoriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$SessionsTableReferences
                              ._sessionCategoriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).sessionCategoriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'session_id',
                          typedResults: items,
                        ),
                      if (sessionPlayersRefs)
                        await $_getPrefetchedDataByColumns<
                          Session,
                          $SessionsTable,
                          SessionPlayer,
                          $SessionPlayersTable
                        >(
                          currentTable: table,
                          referencedTable: $$SessionsTableReferences
                              ._sessionPlayersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).sessionPlayersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'session_id',
                          typedResults: items,
                        ),
                      if (roundsRefs)
                        await $_getPrefetchedDataByColumns<
                          Session,
                          $SessionsTable,
                          Round,
                          $RoundsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SessionsTableReferences
                              ._roundsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).roundsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'session_id',
                          typedResults: items,
                        ),
                      if (activeRoundsRefs)
                        await $_getPrefetchedDataByColumns<
                          Session,
                          $SessionsTable,
                          ActiveRound,
                          $ActiveRoundsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SessionsTableReferences
                              ._activeRoundsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).activeRoundsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'session_id',
                          typedResults: items,
                        ),
                      if (usedWordPairsRefs)
                        await $_getPrefetchedDataByColumns<
                          Session,
                          $SessionsTable,
                          UsedWordPair,
                          $UsedWordPairsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SessionsTableReferences
                              ._usedWordPairsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).usedWordPairsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'session_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$HayoooDatabase,
      $SessionsTable,
      Session,
      $$SessionsTableFilterComposer,
      $$SessionsTableOrderingComposer,
      $$SessionsTableAnnotationComposer,
      $$SessionsTableCreateCompanionBuilder,
      $$SessionsTableUpdateCompanionBuilder,
      (Session, $$SessionsTableReferences),
      Session,
      PrefetchHooks Function({
        bool sessionCategoriesRefs,
        bool sessionPlayersRefs,
        bool roundsRefs,
        bool activeRoundsRefs,
        bool usedWordPairsRefs,
      })
    >;
typedef $$SessionCategoriesTableCreateCompanionBuilder =
    SessionCategoriesCompanion Function({
      required String sessionId,
      required String categoryId,
      Value<int> rowid,
    });
typedef $$SessionCategoriesTableUpdateCompanionBuilder =
    SessionCategoriesCompanion Function({
      Value<String> sessionId,
      Value<String> categoryId,
      Value<int> rowid,
    });

final class $$SessionCategoriesTableReferences
    extends
        BaseReferences<
          _$HayoooDatabase,
          $SessionCategoriesTable,
          SessionCategory
        > {
  $$SessionCategoriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SessionsTable _sessionIdTable(_$HayoooDatabase db) =>
      db.sessions.createAlias('session_categories__session_id__sessions__id');

  $$SessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<String>('session_id')!;

    final manager = $$SessionsTableTableManager(
      $_db,
      $_db.sessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CategoriesTable _categoryIdTable(_$HayoooDatabase db) => db.categories
      .createAlias('session_categories__category_id__categories__id');

  $$CategoriesTableProcessedTableManager get categoryId {
    final $_column = $_itemColumn<String>('category_id')!;

    final manager = $$CategoriesTableTableManager(
      $_db,
      $_db.categories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SessionCategoriesTableFilterComposer
    extends Composer<_$HayoooDatabase, $SessionCategoriesTable> {
  $$SessionCategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$SessionsTableFilterComposer get sessionId {
    final $$SessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableFilterComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableFilterComposer get categoryId {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableFilterComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionCategoriesTableOrderingComposer
    extends Composer<_$HayoooDatabase, $SessionCategoriesTable> {
  $$SessionCategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$SessionsTableOrderingComposer get sessionId {
    final $$SessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableOrderingComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableOrderingComposer get categoryId {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionCategoriesTableAnnotationComposer
    extends Composer<_$HayoooDatabase, $SessionCategoriesTable> {
  $$SessionCategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$SessionsTableAnnotationComposer get sessionId {
    final $$SessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableAnnotationComposer get categoryId {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionCategoriesTableTableManager
    extends
        RootTableManager<
          _$HayoooDatabase,
          $SessionCategoriesTable,
          SessionCategory,
          $$SessionCategoriesTableFilterComposer,
          $$SessionCategoriesTableOrderingComposer,
          $$SessionCategoriesTableAnnotationComposer,
          $$SessionCategoriesTableCreateCompanionBuilder,
          $$SessionCategoriesTableUpdateCompanionBuilder,
          (SessionCategory, $$SessionCategoriesTableReferences),
          SessionCategory,
          PrefetchHooks Function({bool sessionId, bool categoryId})
        > {
  $$SessionCategoriesTableTableManager(
    _$HayoooDatabase db,
    $SessionCategoriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionCategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionCategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionCategoriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> sessionId = const Value.absent(),
                Value<String> categoryId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SessionCategoriesCompanion(
                sessionId: sessionId,
                categoryId: categoryId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sessionId,
                required String categoryId,
                Value<int> rowid = const Value.absent(),
              }) => SessionCategoriesCompanion.insert(
                sessionId: sessionId,
                categoryId: categoryId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SessionCategoriesTable, SessionCategory>(table),
                  $$SessionCategoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionId = false, categoryId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (sessionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sessionId,
                        referencedTable: $$SessionCategoriesTableReferences
                            ._sessionIdTable(db),
                        referencedColumn: $$SessionCategoriesTableReferences
                            ._sessionIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (categoryId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.categoryId,
                        referencedTable: $$SessionCategoriesTableReferences
                            ._categoryIdTable(db),
                        referencedColumn: $$SessionCategoriesTableReferences
                            ._categoryIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SessionCategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$HayoooDatabase,
      $SessionCategoriesTable,
      SessionCategory,
      $$SessionCategoriesTableFilterComposer,
      $$SessionCategoriesTableOrderingComposer,
      $$SessionCategoriesTableAnnotationComposer,
      $$SessionCategoriesTableCreateCompanionBuilder,
      $$SessionCategoriesTableUpdateCompanionBuilder,
      (SessionCategory, $$SessionCategoriesTableReferences),
      SessionCategory,
      PrefetchHooks Function({bool sessionId, bool categoryId})
    >;
typedef $$SessionPlayersTableCreateCompanionBuilder =
    SessionPlayersCompanion Function({
      required String sessionId,
      required String playerId,
      Value<int?> seatOrder,
      Value<int> total,
      Value<int> wins,
      Value<int> bonus,
      Value<int> rowid,
    });
typedef $$SessionPlayersTableUpdateCompanionBuilder =
    SessionPlayersCompanion Function({
      Value<String> sessionId,
      Value<String> playerId,
      Value<int?> seatOrder,
      Value<int> total,
      Value<int> wins,
      Value<int> bonus,
      Value<int> rowid,
    });

final class $$SessionPlayersTableReferences
    extends
        BaseReferences<_$HayoooDatabase, $SessionPlayersTable, SessionPlayer> {
  $$SessionPlayersTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SessionsTable _sessionIdTable(_$HayoooDatabase db) =>
      db.sessions.createAlias('session_players__session_id__sessions__id');

  $$SessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<String>('session_id')!;

    final manager = $$SessionsTableTableManager(
      $_db,
      $_db.sessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PlayersTable _playerIdTable(_$HayoooDatabase db) =>
      db.players.createAlias('session_players__player_id__players__id');

  $$PlayersTableProcessedTableManager get playerId {
    final $_column = $_itemColumn<String>('player_id')!;

    final manager = $$PlayersTableTableManager(
      $_db,
      $_db.players,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_playerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SessionPlayersTableFilterComposer
    extends Composer<_$HayoooDatabase, $SessionPlayersTable> {
  $$SessionPlayersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get seatOrder => $composableBuilder(
    column: $table.seatOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wins => $composableBuilder(
    column: $table.wins,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bonus => $composableBuilder(
    column: $table.bonus,
    builder: (column) => ColumnFilters(column),
  );

  $$SessionsTableFilterComposer get sessionId {
    final $$SessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableFilterComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlayersTableFilterComposer get playerId {
    final $$PlayersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableFilterComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionPlayersTableOrderingComposer
    extends Composer<_$HayoooDatabase, $SessionPlayersTable> {
  $$SessionPlayersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get seatOrder => $composableBuilder(
    column: $table.seatOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wins => $composableBuilder(
    column: $table.wins,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bonus => $composableBuilder(
    column: $table.bonus,
    builder: (column) => ColumnOrderings(column),
  );

  $$SessionsTableOrderingComposer get sessionId {
    final $$SessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableOrderingComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlayersTableOrderingComposer get playerId {
    final $$PlayersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableOrderingComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionPlayersTableAnnotationComposer
    extends Composer<_$HayoooDatabase, $SessionPlayersTable> {
  $$SessionPlayersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get seatOrder =>
      $composableBuilder(column: $table.seatOrder, builder: (column) => column);

  GeneratedColumn<int> get total =>
      $composableBuilder(column: $table.total, builder: (column) => column);

  GeneratedColumn<int> get wins =>
      $composableBuilder(column: $table.wins, builder: (column) => column);

  GeneratedColumn<int> get bonus =>
      $composableBuilder(column: $table.bonus, builder: (column) => column);

  $$SessionsTableAnnotationComposer get sessionId {
    final $$SessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlayersTableAnnotationComposer get playerId {
    final $$PlayersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableAnnotationComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionPlayersTableTableManager
    extends
        RootTableManager<
          _$HayoooDatabase,
          $SessionPlayersTable,
          SessionPlayer,
          $$SessionPlayersTableFilterComposer,
          $$SessionPlayersTableOrderingComposer,
          $$SessionPlayersTableAnnotationComposer,
          $$SessionPlayersTableCreateCompanionBuilder,
          $$SessionPlayersTableUpdateCompanionBuilder,
          (SessionPlayer, $$SessionPlayersTableReferences),
          SessionPlayer,
          PrefetchHooks Function({bool sessionId, bool playerId})
        > {
  $$SessionPlayersTableTableManager(
    _$HayoooDatabase db,
    $SessionPlayersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionPlayersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionPlayersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionPlayersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> sessionId = const Value.absent(),
                Value<String> playerId = const Value.absent(),
                Value<int?> seatOrder = const Value.absent(),
                Value<int> total = const Value.absent(),
                Value<int> wins = const Value.absent(),
                Value<int> bonus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SessionPlayersCompanion(
                sessionId: sessionId,
                playerId: playerId,
                seatOrder: seatOrder,
                total: total,
                wins: wins,
                bonus: bonus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sessionId,
                required String playerId,
                Value<int?> seatOrder = const Value.absent(),
                Value<int> total = const Value.absent(),
                Value<int> wins = const Value.absent(),
                Value<int> bonus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SessionPlayersCompanion.insert(
                sessionId: sessionId,
                playerId: playerId,
                seatOrder: seatOrder,
                total: total,
                wins: wins,
                bonus: bonus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SessionPlayersTable, SessionPlayer>(table),
                  $$SessionPlayersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionId = false, playerId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (sessionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sessionId,
                        referencedTable: $$SessionPlayersTableReferences
                            ._sessionIdTable(db),
                        referencedColumn: $$SessionPlayersTableReferences
                            ._sessionIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (playerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.playerId,
                        referencedTable: $$SessionPlayersTableReferences
                            ._playerIdTable(db),
                        referencedColumn: $$SessionPlayersTableReferences
                            ._playerIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SessionPlayersTableProcessedTableManager =
    ProcessedTableManager<
      _$HayoooDatabase,
      $SessionPlayersTable,
      SessionPlayer,
      $$SessionPlayersTableFilterComposer,
      $$SessionPlayersTableOrderingComposer,
      $$SessionPlayersTableAnnotationComposer,
      $$SessionPlayersTableCreateCompanionBuilder,
      $$SessionPlayersTableUpdateCompanionBuilder,
      (SessionPlayer, $$SessionPlayersTableReferences),
      SessionPlayer,
      PrefetchHooks Function({bool sessionId, bool playerId})
    >;
typedef $$RoundsTableCreateCompanionBuilder = RoundsCompanion Function({
  required String id,
  required String sessionId,
  required int attempt,
  required String pairId,
  required bool aIsOriginal,
  Value<bool> jesterUsesSimilarWord,
  required String status,
  Value<String?> winner,
  Value<int> rowid,
});
typedef $$RoundsTableUpdateCompanionBuilder = RoundsCompanion Function({
  Value<String> id,
  Value<String> sessionId,
  Value<int> attempt,
  Value<String> pairId,
  Value<bool> aIsOriginal,
  Value<bool> jesterUsesSimilarWord,
  Value<String> status,
  Value<String?> winner,
  Value<int> rowid,
});

final class $$RoundsTableReferences
    extends BaseReferences<_$HayoooDatabase, $RoundsTable, Round> {
  $$RoundsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SessionsTable _sessionIdTable(_$HayoooDatabase db) =>
      db.sessions.createAlias('rounds__session_id__sessions__id');

  $$SessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<String>('session_id')!;

    final manager = $$SessionsTableTableManager(
      $_db,
      $_db.sessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $WordPairsTable _pairIdTable(_$HayoooDatabase db) =>
      db.wordPairs.createAlias('rounds__pair_id__word_pairs__id');

  $$WordPairsTableProcessedTableManager get pairId {
    final $_column = $_itemColumn<String>('pair_id')!;

    final manager = $$WordPairsTableTableManager(
      $_db,
      $_db.wordPairs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_pairIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$RoundPlayersTable, List<RoundPlayer>>
  _roundPlayersRefsTable(_$HayoooDatabase db) => MultiTypedResultKey.fromTable(
    db.roundPlayers,
    aliasName: 'rounds__id__round_players__round_id',
  );

  $$RoundPlayersTableProcessedTableManager get roundPlayersRefs {
    final manager = $$RoundPlayersTableTableManager(
      $_db,
      $_db.roundPlayers,
    ).filter((f) => f.roundId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_roundPlayersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TurnsTable, List<TurnRow>> _turnsRefsTable(
    _$HayoooDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.turns,
    aliasName: 'rounds__id__turns__round_id',
  );

  $$TurnsTableProcessedTableManager get turnsRefs {
    final manager = $$TurnsTableTableManager(
      $_db,
      $_db.turns,
    ).filter((f) => f.roundId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_turnsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RoundsTableFilterComposer
    extends Composer<_$HayoooDatabase, $RoundsTable> {
  $$RoundsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempt => $composableBuilder(
    column: $table.attempt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get aIsOriginal => $composableBuilder(
    column: $table.aIsOriginal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get jesterUsesSimilarWord => $composableBuilder(
    column: $table.jesterUsesSimilarWord,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get winner => $composableBuilder(
    column: $table.winner,
    builder: (column) => ColumnFilters(column),
  );

  $$SessionsTableFilterComposer get sessionId {
    final $$SessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableFilterComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WordPairsTableFilterComposer get pairId {
    final $$WordPairsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pairId,
      referencedTable: $db.wordPairs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordPairsTableFilterComposer(
            $db: $db,
            $table: $db.wordPairs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> roundPlayersRefs(
    Expression<bool> Function($$RoundPlayersTableFilterComposer f) f,
  ) {
    final $$RoundPlayersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.roundPlayers,
      getReferencedColumn: (t) => t.roundId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoundPlayersTableFilterComposer(
            $db: $db,
            $table: $db.roundPlayers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> turnsRefs(
    Expression<bool> Function($$TurnsTableFilterComposer f) f,
  ) {
    final $$TurnsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.turns,
      getReferencedColumn: (t) => t.roundId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TurnsTableFilterComposer(
            $db: $db,
            $table: $db.turns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RoundsTableOrderingComposer
    extends Composer<_$HayoooDatabase, $RoundsTable> {
  $$RoundsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempt => $composableBuilder(
    column: $table.attempt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get aIsOriginal => $composableBuilder(
    column: $table.aIsOriginal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get jesterUsesSimilarWord => $composableBuilder(
    column: $table.jesterUsesSimilarWord,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get winner => $composableBuilder(
    column: $table.winner,
    builder: (column) => ColumnOrderings(column),
  );

  $$SessionsTableOrderingComposer get sessionId {
    final $$SessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableOrderingComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WordPairsTableOrderingComposer get pairId {
    final $$WordPairsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pairId,
      referencedTable: $db.wordPairs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordPairsTableOrderingComposer(
            $db: $db,
            $table: $db.wordPairs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RoundsTableAnnotationComposer
    extends Composer<_$HayoooDatabase, $RoundsTable> {
  $$RoundsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get attempt =>
      $composableBuilder(column: $table.attempt, builder: (column) => column);

  GeneratedColumn<bool> get aIsOriginal => $composableBuilder(
    column: $table.aIsOriginal,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get jesterUsesSimilarWord => $composableBuilder(
    column: $table.jesterUsesSimilarWord,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get winner =>
      $composableBuilder(column: $table.winner, builder: (column) => column);

  $$SessionsTableAnnotationComposer get sessionId {
    final $$SessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WordPairsTableAnnotationComposer get pairId {
    final $$WordPairsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pairId,
      referencedTable: $db.wordPairs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordPairsTableAnnotationComposer(
            $db: $db,
            $table: $db.wordPairs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> roundPlayersRefs<T extends Object>(
    Expression<T> Function($$RoundPlayersTableAnnotationComposer a) f,
  ) {
    final $$RoundPlayersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.roundPlayers,
      getReferencedColumn: (t) => t.roundId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoundPlayersTableAnnotationComposer(
            $db: $db,
            $table: $db.roundPlayers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> turnsRefs<T extends Object>(
    Expression<T> Function($$TurnsTableAnnotationComposer a) f,
  ) {
    final $$TurnsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.turns,
      getReferencedColumn: (t) => t.roundId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TurnsTableAnnotationComposer(
            $db: $db,
            $table: $db.turns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RoundsTableTableManager
    extends
        RootTableManager<
          _$HayoooDatabase,
          $RoundsTable,
          Round,
          $$RoundsTableFilterComposer,
          $$RoundsTableOrderingComposer,
          $$RoundsTableAnnotationComposer,
          $$RoundsTableCreateCompanionBuilder,
          $$RoundsTableUpdateCompanionBuilder,
          (Round, $$RoundsTableReferences),
          Round,
          PrefetchHooks Function({
            bool sessionId,
            bool pairId,
            bool roundPlayersRefs,
            bool turnsRefs,
          })
        > {
  $$RoundsTableTableManager(_$HayoooDatabase db, $RoundsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RoundsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RoundsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RoundsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<int> attempt = const Value.absent(),
                Value<String> pairId = const Value.absent(),
                Value<bool> aIsOriginal = const Value.absent(),
                Value<bool> jesterUsesSimilarWord = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> winner = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoundsCompanion(
                id: id,
                sessionId: sessionId,
                attempt: attempt,
                pairId: pairId,
                aIsOriginal: aIsOriginal,
                jesterUsesSimilarWord: jesterUsesSimilarWord,
                status: status,
                winner: winner,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sessionId,
                required int attempt,
                required String pairId,
                required bool aIsOriginal,
                Value<bool> jesterUsesSimilarWord = const Value.absent(),
                required String status,
                Value<String?> winner = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoundsCompanion.insert(
                id: id,
                sessionId: sessionId,
                attempt: attempt,
                pairId: pairId,
                aIsOriginal: aIsOriginal,
                jesterUsesSimilarWord: jesterUsesSimilarWord,
                status: status,
                winner: winner,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RoundsTable, Round>(table),
                  $$RoundsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                sessionId = false,
                pairId = false,
                roundPlayersRefs = false,
                turnsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (roundPlayersRefs) db.roundPlayers,
                    if (turnsRefs) db.turns,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (sessionId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.sessionId,
                            referencedTable: $$RoundsTableReferences
                                ._sessionIdTable(db),
                            referencedColumn: $$RoundsTableReferences
                                ._sessionIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (pairId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.pairId,
                            referencedTable: $$RoundsTableReferences
                                ._pairIdTable(db),
                            referencedColumn: $$RoundsTableReferences
                                ._pairIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (roundPlayersRefs)
                        await $_getPrefetchedDataByColumns<
                          Round,
                          $RoundsTable,
                          RoundPlayer,
                          $RoundPlayersTable
                        >(
                          currentTable: table,
                          referencedTable: $$RoundsTableReferences
                              ._roundPlayersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RoundsTableReferences(
                                db,
                                table,
                                p0,
                              ).roundPlayersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'round_id',
                          typedResults: items,
                        ),
                      if (turnsRefs)
                        await $_getPrefetchedDataByColumns<
                          Round,
                          $RoundsTable,
                          TurnRow,
                          $TurnsTable
                        >(
                          currentTable: table,
                          referencedTable: $$RoundsTableReferences
                              ._turnsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RoundsTableReferences(db, table, p0).turnsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'round_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$RoundsTableProcessedTableManager =
    ProcessedTableManager<
      _$HayoooDatabase,
      $RoundsTable,
      Round,
      $$RoundsTableFilterComposer,
      $$RoundsTableOrderingComposer,
      $$RoundsTableAnnotationComposer,
      $$RoundsTableCreateCompanionBuilder,
      $$RoundsTableUpdateCompanionBuilder,
      (Round, $$RoundsTableReferences),
      Round,
      PrefetchHooks Function({
        bool sessionId,
        bool pairId,
        bool roundPlayersRefs,
        bool turnsRefs,
      })
    >;
typedef $$ActiveRoundsTableCreateCompanionBuilder =
    ActiveRoundsCompanion Function({
      required String sessionId,
      required String roundId,
      required String phase,
      required int nextSeat,
      required String speakerId,
      Value<String?> candidateId,
      Value<int?> remainingMs,
      required int snapshotVersion,
      Value<int> rowid,
    });
typedef $$ActiveRoundsTableUpdateCompanionBuilder =
    ActiveRoundsCompanion Function({
      Value<String> sessionId,
      Value<String> roundId,
      Value<String> phase,
      Value<int> nextSeat,
      Value<String> speakerId,
      Value<String?> candidateId,
      Value<int?> remainingMs,
      Value<int> snapshotVersion,
      Value<int> rowid,
    });

final class $$ActiveRoundsTableReferences
    extends BaseReferences<_$HayoooDatabase, $ActiveRoundsTable, ActiveRound> {
  $$ActiveRoundsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SessionsTable _sessionIdTable(_$HayoooDatabase db) =>
      db.sessions.createAlias('active_rounds__session_id__sessions__id');

  $$SessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<String>('session_id')!;

    final manager = $$SessionsTableTableManager(
      $_db,
      $_db.sessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PlayersTable _speakerIdTable(_$HayoooDatabase db) =>
      db.players.createAlias('active_rounds__speaker_id__players__id');

  $$PlayersTableProcessedTableManager get speakerId {
    final $_column = $_itemColumn<String>('speaker_id')!;

    final manager = $$PlayersTableTableManager(
      $_db,
      $_db.players,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_speakerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PlayersTable _candidateIdTable(_$HayoooDatabase db) =>
      db.players.createAlias('active_rounds__candidate_id__players__id');

  $$PlayersTableProcessedTableManager? get candidateId {
    final $_column = $_itemColumn<String>('candidate_id');
    if ($_column == null) return null;
    final manager = $$PlayersTableTableManager(
      $_db,
      $_db.players,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_candidateIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ActiveRoundsTableFilterComposer
    extends Composer<_$HayoooDatabase, $ActiveRoundsTable> {
  $$ActiveRoundsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get roundId => $composableBuilder(
    column: $table.roundId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phase => $composableBuilder(
    column: $table.phase,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nextSeat => $composableBuilder(
    column: $table.nextSeat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get remainingMs => $composableBuilder(
    column: $table.remainingMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get snapshotVersion => $composableBuilder(
    column: $table.snapshotVersion,
    builder: (column) => ColumnFilters(column),
  );

  $$SessionsTableFilterComposer get sessionId {
    final $$SessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableFilterComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlayersTableFilterComposer get speakerId {
    final $$PlayersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.speakerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableFilterComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlayersTableFilterComposer get candidateId {
    final $$PlayersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.candidateId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableFilterComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ActiveRoundsTableOrderingComposer
    extends Composer<_$HayoooDatabase, $ActiveRoundsTable> {
  $$ActiveRoundsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get roundId => $composableBuilder(
    column: $table.roundId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phase => $composableBuilder(
    column: $table.phase,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nextSeat => $composableBuilder(
    column: $table.nextSeat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get remainingMs => $composableBuilder(
    column: $table.remainingMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get snapshotVersion => $composableBuilder(
    column: $table.snapshotVersion,
    builder: (column) => ColumnOrderings(column),
  );

  $$SessionsTableOrderingComposer get sessionId {
    final $$SessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableOrderingComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlayersTableOrderingComposer get speakerId {
    final $$PlayersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.speakerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableOrderingComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlayersTableOrderingComposer get candidateId {
    final $$PlayersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.candidateId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableOrderingComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ActiveRoundsTableAnnotationComposer
    extends Composer<_$HayoooDatabase, $ActiveRoundsTable> {
  $$ActiveRoundsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get roundId =>
      $composableBuilder(column: $table.roundId, builder: (column) => column);

  GeneratedColumn<String> get phase =>
      $composableBuilder(column: $table.phase, builder: (column) => column);

  GeneratedColumn<int> get nextSeat =>
      $composableBuilder(column: $table.nextSeat, builder: (column) => column);

  GeneratedColumn<int> get remainingMs => $composableBuilder(
    column: $table.remainingMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get snapshotVersion => $composableBuilder(
    column: $table.snapshotVersion,
    builder: (column) => column,
  );

  $$SessionsTableAnnotationComposer get sessionId {
    final $$SessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlayersTableAnnotationComposer get speakerId {
    final $$PlayersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.speakerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableAnnotationComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlayersTableAnnotationComposer get candidateId {
    final $$PlayersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.candidateId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableAnnotationComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ActiveRoundsTableTableManager
    extends
        RootTableManager<
          _$HayoooDatabase,
          $ActiveRoundsTable,
          ActiveRound,
          $$ActiveRoundsTableFilterComposer,
          $$ActiveRoundsTableOrderingComposer,
          $$ActiveRoundsTableAnnotationComposer,
          $$ActiveRoundsTableCreateCompanionBuilder,
          $$ActiveRoundsTableUpdateCompanionBuilder,
          (ActiveRound, $$ActiveRoundsTableReferences),
          ActiveRound,
          PrefetchHooks Function({
            bool sessionId,
            bool speakerId,
            bool candidateId,
          })
        > {
  $$ActiveRoundsTableTableManager(_$HayoooDatabase db, $ActiveRoundsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ActiveRoundsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ActiveRoundsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ActiveRoundsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> sessionId = const Value.absent(),
                Value<String> roundId = const Value.absent(),
                Value<String> phase = const Value.absent(),
                Value<int> nextSeat = const Value.absent(),
                Value<String> speakerId = const Value.absent(),
                Value<String?> candidateId = const Value.absent(),
                Value<int?> remainingMs = const Value.absent(),
                Value<int> snapshotVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ActiveRoundsCompanion(
                sessionId: sessionId,
                roundId: roundId,
                phase: phase,
                nextSeat: nextSeat,
                speakerId: speakerId,
                candidateId: candidateId,
                remainingMs: remainingMs,
                snapshotVersion: snapshotVersion,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sessionId,
                required String roundId,
                required String phase,
                required int nextSeat,
                required String speakerId,
                Value<String?> candidateId = const Value.absent(),
                Value<int?> remainingMs = const Value.absent(),
                required int snapshotVersion,
                Value<int> rowid = const Value.absent(),
              }) => ActiveRoundsCompanion.insert(
                sessionId: sessionId,
                roundId: roundId,
                phase: phase,
                nextSeat: nextSeat,
                speakerId: speakerId,
                candidateId: candidateId,
                remainingMs: remainingMs,
                snapshotVersion: snapshotVersion,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ActiveRoundsTable, ActiveRound>(table),
                  $$ActiveRoundsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({sessionId = false, speakerId = false, candidateId = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (sessionId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.sessionId,
                            referencedTable: $$ActiveRoundsTableReferences
                                ._sessionIdTable(db),
                            referencedColumn: $$ActiveRoundsTableReferences
                                ._sessionIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (speakerId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.speakerId,
                            referencedTable: $$ActiveRoundsTableReferences
                                ._speakerIdTable(db),
                            referencedColumn: $$ActiveRoundsTableReferences
                                ._speakerIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (candidateId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.candidateId,
                            referencedTable: $$ActiveRoundsTableReferences
                                ._candidateIdTable(db),
                            referencedColumn: $$ActiveRoundsTableReferences
                                ._candidateIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$ActiveRoundsTableProcessedTableManager =
    ProcessedTableManager<
      _$HayoooDatabase,
      $ActiveRoundsTable,
      ActiveRound,
      $$ActiveRoundsTableFilterComposer,
      $$ActiveRoundsTableOrderingComposer,
      $$ActiveRoundsTableAnnotationComposer,
      $$ActiveRoundsTableCreateCompanionBuilder,
      $$ActiveRoundsTableUpdateCompanionBuilder,
      (ActiveRound, $$ActiveRoundsTableReferences),
      ActiveRound,
      PrefetchHooks Function({bool sessionId, bool speakerId, bool candidateId})
    >;
typedef $$RoundPlayersTableCreateCompanionBuilder =
    RoundPlayersCompanion Function({
      required String roundId,
      required String playerId,
      required int seatOrder,
      required String role,
      Value<int> rowid,
    });
typedef $$RoundPlayersTableUpdateCompanionBuilder =
    RoundPlayersCompanion Function({
      Value<String> roundId,
      Value<String> playerId,
      Value<int> seatOrder,
      Value<String> role,
      Value<int> rowid,
    });

final class $$RoundPlayersTableReferences
    extends BaseReferences<_$HayoooDatabase, $RoundPlayersTable, RoundPlayer> {
  $$RoundPlayersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RoundsTable _roundIdTable(_$HayoooDatabase db) =>
      db.rounds.createAlias('round_players__round_id__rounds__id');

  $$RoundsTableProcessedTableManager get roundId {
    final $_column = $_itemColumn<String>('round_id')!;

    final manager = $$RoundsTableTableManager(
      $_db,
      $_db.rounds,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_roundIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PlayersTable _playerIdTable(_$HayoooDatabase db) =>
      db.players.createAlias('round_players__player_id__players__id');

  $$PlayersTableProcessedTableManager get playerId {
    final $_column = $_itemColumn<String>('player_id')!;

    final manager = $$PlayersTableTableManager(
      $_db,
      $_db.players,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_playerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RoundPlayersTableFilterComposer
    extends Composer<_$HayoooDatabase, $RoundPlayersTable> {
  $$RoundPlayersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get seatOrder => $composableBuilder(
    column: $table.seatOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  $$RoundsTableFilterComposer get roundId {
    final $$RoundsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.roundId,
      referencedTable: $db.rounds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoundsTableFilterComposer(
            $db: $db,
            $table: $db.rounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlayersTableFilterComposer get playerId {
    final $$PlayersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableFilterComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RoundPlayersTableOrderingComposer
    extends Composer<_$HayoooDatabase, $RoundPlayersTable> {
  $$RoundPlayersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get seatOrder => $composableBuilder(
    column: $table.seatOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  $$RoundsTableOrderingComposer get roundId {
    final $$RoundsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.roundId,
      referencedTable: $db.rounds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoundsTableOrderingComposer(
            $db: $db,
            $table: $db.rounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlayersTableOrderingComposer get playerId {
    final $$PlayersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableOrderingComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RoundPlayersTableAnnotationComposer
    extends Composer<_$HayoooDatabase, $RoundPlayersTable> {
  $$RoundPlayersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get seatOrder =>
      $composableBuilder(column: $table.seatOrder, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  $$RoundsTableAnnotationComposer get roundId {
    final $$RoundsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.roundId,
      referencedTable: $db.rounds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoundsTableAnnotationComposer(
            $db: $db,
            $table: $db.rounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlayersTableAnnotationComposer get playerId {
    final $$PlayersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableAnnotationComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RoundPlayersTableTableManager
    extends
        RootTableManager<
          _$HayoooDatabase,
          $RoundPlayersTable,
          RoundPlayer,
          $$RoundPlayersTableFilterComposer,
          $$RoundPlayersTableOrderingComposer,
          $$RoundPlayersTableAnnotationComposer,
          $$RoundPlayersTableCreateCompanionBuilder,
          $$RoundPlayersTableUpdateCompanionBuilder,
          (RoundPlayer, $$RoundPlayersTableReferences),
          RoundPlayer,
          PrefetchHooks Function({bool roundId, bool playerId})
        > {
  $$RoundPlayersTableTableManager(_$HayoooDatabase db, $RoundPlayersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RoundPlayersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RoundPlayersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RoundPlayersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> roundId = const Value.absent(),
                Value<String> playerId = const Value.absent(),
                Value<int> seatOrder = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoundPlayersCompanion(
                roundId: roundId,
                playerId: playerId,
                seatOrder: seatOrder,
                role: role,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String roundId,
                required String playerId,
                required int seatOrder,
                required String role,
                Value<int> rowid = const Value.absent(),
              }) => RoundPlayersCompanion.insert(
                roundId: roundId,
                playerId: playerId,
                seatOrder: seatOrder,
                role: role,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RoundPlayersTable, RoundPlayer>(table),
                  $$RoundPlayersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({roundId = false, playerId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (roundId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.roundId,
                        referencedTable: $$RoundPlayersTableReferences
                            ._roundIdTable(db),
                        referencedColumn: $$RoundPlayersTableReferences
                            ._roundIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (playerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.playerId,
                        referencedTable: $$RoundPlayersTableReferences
                            ._playerIdTable(db),
                        referencedColumn: $$RoundPlayersTableReferences
                            ._playerIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$RoundPlayersTableProcessedTableManager =
    ProcessedTableManager<
      _$HayoooDatabase,
      $RoundPlayersTable,
      RoundPlayer,
      $$RoundPlayersTableFilterComposer,
      $$RoundPlayersTableOrderingComposer,
      $$RoundPlayersTableAnnotationComposer,
      $$RoundPlayersTableCreateCompanionBuilder,
      $$RoundPlayersTableUpdateCompanionBuilder,
      (RoundPlayer, $$RoundPlayersTableReferences),
      RoundPlayer,
      PrefetchHooks Function({bool roundId, bool playerId})
    >;
typedef $$TurnsTableCreateCompanionBuilder = TurnsCompanion Function({
  required String roundId,
  required int seq,
  required String pickedId,
  Value<String?> pulledId,
  Value<int> rowid,
});
typedef $$TurnsTableUpdateCompanionBuilder = TurnsCompanion Function({
  Value<String> roundId,
  Value<int> seq,
  Value<String> pickedId,
  Value<String?> pulledId,
  Value<int> rowid,
});

final class $$TurnsTableReferences
    extends BaseReferences<_$HayoooDatabase, $TurnsTable, TurnRow> {
  $$TurnsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RoundsTable _roundIdTable(_$HayoooDatabase db) =>
      db.rounds.createAlias('turns__round_id__rounds__id');

  $$RoundsTableProcessedTableManager get roundId {
    final $_column = $_itemColumn<String>('round_id')!;

    final manager = $$RoundsTableTableManager(
      $_db,
      $_db.rounds,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_roundIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TurnsTableFilterComposer
    extends Composer<_$HayoooDatabase, $TurnsTable> {
  $$TurnsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pickedId => $composableBuilder(
    column: $table.pickedId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pulledId => $composableBuilder(
    column: $table.pulledId,
    builder: (column) => ColumnFilters(column),
  );

  $$RoundsTableFilterComposer get roundId {
    final $$RoundsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.roundId,
      referencedTable: $db.rounds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoundsTableFilterComposer(
            $db: $db,
            $table: $db.rounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TurnsTableOrderingComposer
    extends Composer<_$HayoooDatabase, $TurnsTable> {
  $$TurnsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pickedId => $composableBuilder(
    column: $table.pickedId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pulledId => $composableBuilder(
    column: $table.pulledId,
    builder: (column) => ColumnOrderings(column),
  );

  $$RoundsTableOrderingComposer get roundId {
    final $$RoundsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.roundId,
      referencedTable: $db.rounds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoundsTableOrderingComposer(
            $db: $db,
            $table: $db.rounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TurnsTableAnnotationComposer
    extends Composer<_$HayoooDatabase, $TurnsTable> {
  $$TurnsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get pickedId =>
      $composableBuilder(column: $table.pickedId, builder: (column) => column);

  GeneratedColumn<String> get pulledId =>
      $composableBuilder(column: $table.pulledId, builder: (column) => column);

  $$RoundsTableAnnotationComposer get roundId {
    final $$RoundsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.roundId,
      referencedTable: $db.rounds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoundsTableAnnotationComposer(
            $db: $db,
            $table: $db.rounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TurnsTableTableManager
    extends
        RootTableManager<
          _$HayoooDatabase,
          $TurnsTable,
          TurnRow,
          $$TurnsTableFilterComposer,
          $$TurnsTableOrderingComposer,
          $$TurnsTableAnnotationComposer,
          $$TurnsTableCreateCompanionBuilder,
          $$TurnsTableUpdateCompanionBuilder,
          (TurnRow, $$TurnsTableReferences),
          TurnRow,
          PrefetchHooks Function({bool roundId})
        > {
  $$TurnsTableTableManager(_$HayoooDatabase db, $TurnsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TurnsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TurnsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TurnsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> roundId = const Value.absent(),
                Value<int> seq = const Value.absent(),
                Value<String> pickedId = const Value.absent(),
                Value<String?> pulledId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TurnsCompanion(
                roundId: roundId,
                seq: seq,
                pickedId: pickedId,
                pulledId: pulledId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String roundId,
                required int seq,
                required String pickedId,
                Value<String?> pulledId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TurnsCompanion.insert(
                roundId: roundId,
                seq: seq,
                pickedId: pickedId,
                pulledId: pulledId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TurnsTable, TurnRow>(table),
                  $$TurnsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({roundId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (roundId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.roundId,
                        referencedTable: $$TurnsTableReferences._roundIdTable(
                          db,
                        ),
                        referencedColumn: $$TurnsTableReferences
                            ._roundIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$TurnsTableProcessedTableManager =
    ProcessedTableManager<
      _$HayoooDatabase,
      $TurnsTable,
      TurnRow,
      $$TurnsTableFilterComposer,
      $$TurnsTableOrderingComposer,
      $$TurnsTableAnnotationComposer,
      $$TurnsTableCreateCompanionBuilder,
      $$TurnsTableUpdateCompanionBuilder,
      (TurnRow, $$TurnsTableReferences),
      TurnRow,
      PrefetchHooks Function({bool roundId})
    >;
typedef $$RoundScoresTableCreateCompanionBuilder =
    RoundScoresCompanion Function({
      required String roundId,
      required String playerId,
      required bool won,
      required int base,
      required int survival,
      required int clean,
      required int pull,
      Value<int> rowid,
    });
typedef $$RoundScoresTableUpdateCompanionBuilder =
    RoundScoresCompanion Function({
      Value<String> roundId,
      Value<String> playerId,
      Value<bool> won,
      Value<int> base,
      Value<int> survival,
      Value<int> clean,
      Value<int> pull,
      Value<int> rowid,
    });

class $$RoundScoresTableFilterComposer
    extends Composer<_$HayoooDatabase, $RoundScoresTable> {
  $$RoundScoresTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get roundId => $composableBuilder(
    column: $table.roundId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get playerId => $composableBuilder(
    column: $table.playerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get won => $composableBuilder(
    column: $table.won,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get base => $composableBuilder(
    column: $table.base,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get survival => $composableBuilder(
    column: $table.survival,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get clean => $composableBuilder(
    column: $table.clean,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pull => $composableBuilder(
    column: $table.pull,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RoundScoresTableOrderingComposer
    extends Composer<_$HayoooDatabase, $RoundScoresTable> {
  $$RoundScoresTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get roundId => $composableBuilder(
    column: $table.roundId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get playerId => $composableBuilder(
    column: $table.playerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get won => $composableBuilder(
    column: $table.won,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get base => $composableBuilder(
    column: $table.base,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get survival => $composableBuilder(
    column: $table.survival,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get clean => $composableBuilder(
    column: $table.clean,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pull => $composableBuilder(
    column: $table.pull,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RoundScoresTableAnnotationComposer
    extends Composer<_$HayoooDatabase, $RoundScoresTable> {
  $$RoundScoresTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get roundId =>
      $composableBuilder(column: $table.roundId, builder: (column) => column);

  GeneratedColumn<String> get playerId =>
      $composableBuilder(column: $table.playerId, builder: (column) => column);

  GeneratedColumn<bool> get won =>
      $composableBuilder(column: $table.won, builder: (column) => column);

  GeneratedColumn<int> get base =>
      $composableBuilder(column: $table.base, builder: (column) => column);

  GeneratedColumn<int> get survival =>
      $composableBuilder(column: $table.survival, builder: (column) => column);

  GeneratedColumn<int> get clean =>
      $composableBuilder(column: $table.clean, builder: (column) => column);

  GeneratedColumn<int> get pull =>
      $composableBuilder(column: $table.pull, builder: (column) => column);
}

class $$RoundScoresTableTableManager
    extends
        RootTableManager<
          _$HayoooDatabase,
          $RoundScoresTable,
          RoundScore,
          $$RoundScoresTableFilterComposer,
          $$RoundScoresTableOrderingComposer,
          $$RoundScoresTableAnnotationComposer,
          $$RoundScoresTableCreateCompanionBuilder,
          $$RoundScoresTableUpdateCompanionBuilder,
          (
            RoundScore,
            BaseReferences<_$HayoooDatabase, $RoundScoresTable, RoundScore>,
          ),
          RoundScore,
          PrefetchHooks Function()
        > {
  $$RoundScoresTableTableManager(_$HayoooDatabase db, $RoundScoresTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RoundScoresTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RoundScoresTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RoundScoresTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> roundId = const Value.absent(),
                Value<String> playerId = const Value.absent(),
                Value<bool> won = const Value.absent(),
                Value<int> base = const Value.absent(),
                Value<int> survival = const Value.absent(),
                Value<int> clean = const Value.absent(),
                Value<int> pull = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoundScoresCompanion(
                roundId: roundId,
                playerId: playerId,
                won: won,
                base: base,
                survival: survival,
                clean: clean,
                pull: pull,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String roundId,
                required String playerId,
                required bool won,
                required int base,
                required int survival,
                required int clean,
                required int pull,
                Value<int> rowid = const Value.absent(),
              }) => RoundScoresCompanion.insert(
                roundId: roundId,
                playerId: playerId,
                won: won,
                base: base,
                survival: survival,
                clean: clean,
                pull: pull,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RoundScoresTable, RoundScore>(table),
                  BaseReferences<
                    _$HayoooDatabase,
                    $RoundScoresTable,
                    RoundScore
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RoundScoresTableProcessedTableManager =
    ProcessedTableManager<
      _$HayoooDatabase,
      $RoundScoresTable,
      RoundScore,
      $$RoundScoresTableFilterComposer,
      $$RoundScoresTableOrderingComposer,
      $$RoundScoresTableAnnotationComposer,
      $$RoundScoresTableCreateCompanionBuilder,
      $$RoundScoresTableUpdateCompanionBuilder,
      (
        RoundScore,
        BaseReferences<_$HayoooDatabase, $RoundScoresTable, RoundScore>,
      ),
      RoundScore,
      PrefetchHooks Function()
    >;
typedef $$UsedWordPairsTableCreateCompanionBuilder =
    UsedWordPairsCompanion Function({
      required String sessionId,
      required String pairId,
      Value<int> rowid,
    });
typedef $$UsedWordPairsTableUpdateCompanionBuilder =
    UsedWordPairsCompanion Function({
      Value<String> sessionId,
      Value<String> pairId,
      Value<int> rowid,
    });

final class $$UsedWordPairsTableReferences
    extends
        BaseReferences<_$HayoooDatabase, $UsedWordPairsTable, UsedWordPair> {
  $$UsedWordPairsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SessionsTable _sessionIdTable(_$HayoooDatabase db) =>
      db.sessions.createAlias('used_word_pairs__session_id__sessions__id');

  $$SessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<String>('session_id')!;

    final manager = $$SessionsTableTableManager(
      $_db,
      $_db.sessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $WordPairsTable _pairIdTable(_$HayoooDatabase db) =>
      db.wordPairs.createAlias('used_word_pairs__pair_id__word_pairs__id');

  $$WordPairsTableProcessedTableManager get pairId {
    final $_column = $_itemColumn<String>('pair_id')!;

    final manager = $$WordPairsTableTableManager(
      $_db,
      $_db.wordPairs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_pairIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$UsedWordPairsTableFilterComposer
    extends Composer<_$HayoooDatabase, $UsedWordPairsTable> {
  $$UsedWordPairsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$SessionsTableFilterComposer get sessionId {
    final $$SessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableFilterComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WordPairsTableFilterComposer get pairId {
    final $$WordPairsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pairId,
      referencedTable: $db.wordPairs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordPairsTableFilterComposer(
            $db: $db,
            $table: $db.wordPairs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UsedWordPairsTableOrderingComposer
    extends Composer<_$HayoooDatabase, $UsedWordPairsTable> {
  $$UsedWordPairsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$SessionsTableOrderingComposer get sessionId {
    final $$SessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableOrderingComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WordPairsTableOrderingComposer get pairId {
    final $$WordPairsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pairId,
      referencedTable: $db.wordPairs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordPairsTableOrderingComposer(
            $db: $db,
            $table: $db.wordPairs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UsedWordPairsTableAnnotationComposer
    extends Composer<_$HayoooDatabase, $UsedWordPairsTable> {
  $$UsedWordPairsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$SessionsTableAnnotationComposer get sessionId {
    final $$SessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WordPairsTableAnnotationComposer get pairId {
    final $$WordPairsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pairId,
      referencedTable: $db.wordPairs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordPairsTableAnnotationComposer(
            $db: $db,
            $table: $db.wordPairs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UsedWordPairsTableTableManager
    extends
        RootTableManager<
          _$HayoooDatabase,
          $UsedWordPairsTable,
          UsedWordPair,
          $$UsedWordPairsTableFilterComposer,
          $$UsedWordPairsTableOrderingComposer,
          $$UsedWordPairsTableAnnotationComposer,
          $$UsedWordPairsTableCreateCompanionBuilder,
          $$UsedWordPairsTableUpdateCompanionBuilder,
          (UsedWordPair, $$UsedWordPairsTableReferences),
          UsedWordPair,
          PrefetchHooks Function({bool sessionId, bool pairId})
        > {
  $$UsedWordPairsTableTableManager(
    _$HayoooDatabase db,
    $UsedWordPairsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsedWordPairsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsedWordPairsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsedWordPairsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> sessionId = const Value.absent(),
                Value<String> pairId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UsedWordPairsCompanion(
                sessionId: sessionId,
                pairId: pairId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sessionId,
                required String pairId,
                Value<int> rowid = const Value.absent(),
              }) => UsedWordPairsCompanion.insert(
                sessionId: sessionId,
                pairId: pairId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UsedWordPairsTable, UsedWordPair>(table),
                  $$UsedWordPairsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionId = false, pairId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (sessionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sessionId,
                        referencedTable: $$UsedWordPairsTableReferences
                            ._sessionIdTable(db),
                        referencedColumn: $$UsedWordPairsTableReferences
                            ._sessionIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (pairId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.pairId,
                        referencedTable: $$UsedWordPairsTableReferences
                            ._pairIdTable(db),
                        referencedColumn: $$UsedWordPairsTableReferences
                            ._pairIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$UsedWordPairsTableProcessedTableManager =
    ProcessedTableManager<
      _$HayoooDatabase,
      $UsedWordPairsTable,
      UsedWordPair,
      $$UsedWordPairsTableFilterComposer,
      $$UsedWordPairsTableOrderingComposer,
      $$UsedWordPairsTableAnnotationComposer,
      $$UsedWordPairsTableCreateCompanionBuilder,
      $$UsedWordPairsTableUpdateCompanionBuilder,
      (UsedWordPair, $$UsedWordPairsTableReferences),
      UsedWordPair,
      PrefetchHooks Function({bool sessionId, bool pairId})
    >;

class $HayoooDatabaseManager {
  final _$HayoooDatabase _db;
  $HayoooDatabaseManager(this._db);
  $$BankMetaTableTableManager get bankMeta =>
      $$BankMetaTableTableManager(_db, _db.bankMeta);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db, _db.categories);
  $$WordPairsTableTableManager get wordPairs =>
      $$WordPairsTableTableManager(_db, _db.wordPairs);
  $$PlayersTableTableManager get players =>
      $$PlayersTableTableManager(_db, _db.players);
  $$SessionsTableTableManager get sessions =>
      $$SessionsTableTableManager(_db, _db.sessions);
  $$SessionCategoriesTableTableManager get sessionCategories =>
      $$SessionCategoriesTableTableManager(_db, _db.sessionCategories);
  $$SessionPlayersTableTableManager get sessionPlayers =>
      $$SessionPlayersTableTableManager(_db, _db.sessionPlayers);
  $$RoundsTableTableManager get rounds =>
      $$RoundsTableTableManager(_db, _db.rounds);
  $$ActiveRoundsTableTableManager get activeRounds =>
      $$ActiveRoundsTableTableManager(_db, _db.activeRounds);
  $$RoundPlayersTableTableManager get roundPlayers =>
      $$RoundPlayersTableTableManager(_db, _db.roundPlayers);
  $$TurnsTableTableManager get turns =>
      $$TurnsTableTableManager(_db, _db.turns);
  $$RoundScoresTableTableManager get roundScores =>
      $$RoundScoresTableTableManager(_db, _db.roundScores);
  $$UsedWordPairsTableTableManager get usedWordPairs =>
      $$UsedWordPairsTableTableManager(_db, _db.usedWordPairs);
}
