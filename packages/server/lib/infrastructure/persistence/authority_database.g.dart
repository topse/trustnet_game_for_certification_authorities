// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'authority_database.dart';

// ignore_for_file: type=lint
class $AuthorityTableTable extends AuthorityTable
    with TableInfo<$AuthorityTableTable, AuthorityRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AuthorityTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _privateKeyMeta = const VerificationMeta(
    'privateKey',
  );
  @override
  late final GeneratedColumn<Uint8List> privateKey = GeneratedColumn<Uint8List>(
    'private_key',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _certificateMeta = const VerificationMeta(
    'certificate',
  );
  @override
  late final GeneratedColumn<Uint8List> certificate =
      GeneratedColumn<Uint8List>(
        'certificate',
        aliasedName,
        false,
        type: DriftSqlType.blob,
        requiredDuringInsert: true,
      );
  @override
  List<GeneratedColumn> get $columns => [id, privateKey, certificate];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'authorities';
  @override
  VerificationContext validateIntegrity(
    Insertable<AuthorityRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('private_key')) {
      context.handle(
        _privateKeyMeta,
        privateKey.isAcceptableOrUnknown(data['private_key']!, _privateKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_privateKeyMeta);
    }
    if (data.containsKey('certificate')) {
      context.handle(
        _certificateMeta,
        certificate.isAcceptableOrUnknown(
          data['certificate']!,
          _certificateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_certificateMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AuthorityRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AuthorityRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      privateKey: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}private_key'],
      )!,
      certificate: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}certificate'],
      )!,
    );
  }

  @override
  $AuthorityTableTable createAlias(String alias) {
    return $AuthorityTableTable(attachedDatabase, alias);
  }
}

class AuthorityRow extends DataClass implements Insertable<AuthorityRow> {
  /// `root`, the slug of a neighbour company, `foreign_root` or `foreign_ca`.
  final String id;

  /// PKCS#8, unencrypted (Architektur.md §5).
  final Uint8List privateKey;
  final Uint8List certificate;
  const AuthorityRow({
    required this.id,
    required this.privateKey,
    required this.certificate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['private_key'] = Variable<Uint8List>(privateKey);
    map['certificate'] = Variable<Uint8List>(certificate);
    return map;
  }

  AuthorityTableCompanion toCompanion(bool nullToAbsent) {
    return AuthorityTableCompanion(
      id: Value(id),
      privateKey: Value(privateKey),
      certificate: Value(certificate),
    );
  }

  factory AuthorityRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AuthorityRow(
      id: serializer.fromJson<String>(json['id']),
      privateKey: serializer.fromJson<Uint8List>(json['privateKey']),
      certificate: serializer.fromJson<Uint8List>(json['certificate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'privateKey': serializer.toJson<Uint8List>(privateKey),
      'certificate': serializer.toJson<Uint8List>(certificate),
    };
  }

  AuthorityRow copyWith({
    String? id,
    Uint8List? privateKey,
    Uint8List? certificate,
  }) => AuthorityRow(
    id: id ?? this.id,
    privateKey: privateKey ?? this.privateKey,
    certificate: certificate ?? this.certificate,
  );
  AuthorityRow copyWithCompanion(AuthorityTableCompanion data) {
    return AuthorityRow(
      id: data.id.present ? data.id.value : this.id,
      privateKey: data.privateKey.present
          ? data.privateKey.value
          : this.privateKey,
      certificate: data.certificate.present
          ? data.certificate.value
          : this.certificate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AuthorityRow(')
          ..write('id: $id, ')
          ..write('privateKey: $privateKey, ')
          ..write('certificate: $certificate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    $driftBlobEquality.hash(privateKey),
    $driftBlobEquality.hash(certificate),
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AuthorityRow &&
          other.id == this.id &&
          $driftBlobEquality.equals(other.privateKey, this.privateKey) &&
          $driftBlobEquality.equals(other.certificate, this.certificate));
}

class AuthorityTableCompanion extends UpdateCompanion<AuthorityRow> {
  final Value<String> id;
  final Value<Uint8List> privateKey;
  final Value<Uint8List> certificate;
  final Value<int> rowid;
  const AuthorityTableCompanion({
    this.id = const Value.absent(),
    this.privateKey = const Value.absent(),
    this.certificate = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AuthorityTableCompanion.insert({
    required String id,
    required Uint8List privateKey,
    required Uint8List certificate,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       privateKey = Value(privateKey),
       certificate = Value(certificate);
  static Insertable<AuthorityRow> custom({
    Expression<String>? id,
    Expression<Uint8List>? privateKey,
    Expression<Uint8List>? certificate,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (privateKey != null) 'private_key': privateKey,
      if (certificate != null) 'certificate': certificate,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AuthorityTableCompanion copyWith({
    Value<String>? id,
    Value<Uint8List>? privateKey,
    Value<Uint8List>? certificate,
    Value<int>? rowid,
  }) {
    return AuthorityTableCompanion(
      id: id ?? this.id,
      privateKey: privateKey ?? this.privateKey,
      certificate: certificate ?? this.certificate,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (privateKey.present) {
      map['private_key'] = Variable<Uint8List>(privateKey.value);
    }
    if (certificate.present) {
      map['certificate'] = Variable<Uint8List>(certificate.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AuthorityTableCompanion(')
          ..write('id: $id, ')
          ..write('privateKey: $privateKey, ')
          ..write('certificate: $certificate, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SideTaskDrawTableTable extends SideTaskDrawTable
    with TableInfo<$SideTaskDrawTableTable, SideTaskDrawRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SideTaskDrawTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _countMeta = const VerificationMeta('count');
  @override
  late final GeneratedColumn<int> count = GeneratedColumn<int>(
    'count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [kind, count];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'side_task_draws';
  @override
  VerificationContext validateIntegrity(
    Insertable<SideTaskDrawRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('count')) {
      context.handle(
        _countMeta,
        count.isAcceptableOrUnknown(data['count']!, _countMeta),
      );
    } else if (isInserting) {
      context.missing(_countMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {kind};
  @override
  SideTaskDrawRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SideTaskDrawRow(
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      count: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}count'],
      )!,
    );
  }

  @override
  $SideTaskDrawTableTable createAlias(String alias) {
    return $SideTaskDrawTableTable(attachedDatabase, alias);
  }
}

class SideTaskDrawRow extends DataClass implements Insertable<SideTaskDrawRow> {
  /// The name of the `SideTaskKind`.
  final String kind;
  final int count;
  const SideTaskDrawRow({required this.kind, required this.count});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['kind'] = Variable<String>(kind);
    map['count'] = Variable<int>(count);
    return map;
  }

  SideTaskDrawTableCompanion toCompanion(bool nullToAbsent) {
    return SideTaskDrawTableCompanion(kind: Value(kind), count: Value(count));
  }

  factory SideTaskDrawRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SideTaskDrawRow(
      kind: serializer.fromJson<String>(json['kind']),
      count: serializer.fromJson<int>(json['count']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'kind': serializer.toJson<String>(kind),
      'count': serializer.toJson<int>(count),
    };
  }

  SideTaskDrawRow copyWith({String? kind, int? count}) =>
      SideTaskDrawRow(kind: kind ?? this.kind, count: count ?? this.count);
  SideTaskDrawRow copyWithCompanion(SideTaskDrawTableCompanion data) {
    return SideTaskDrawRow(
      kind: data.kind.present ? data.kind.value : this.kind,
      count: data.count.present ? data.count.value : this.count,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SideTaskDrawRow(')
          ..write('kind: $kind, ')
          ..write('count: $count')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(kind, count);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SideTaskDrawRow &&
          other.kind == this.kind &&
          other.count == this.count);
}

class SideTaskDrawTableCompanion extends UpdateCompanion<SideTaskDrawRow> {
  final Value<String> kind;
  final Value<int> count;
  final Value<int> rowid;
  const SideTaskDrawTableCompanion({
    this.kind = const Value.absent(),
    this.count = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SideTaskDrawTableCompanion.insert({
    required String kind,
    required int count,
    this.rowid = const Value.absent(),
  }) : kind = Value(kind),
       count = Value(count);
  static Insertable<SideTaskDrawRow> custom({
    Expression<String>? kind,
    Expression<int>? count,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (kind != null) 'kind': kind,
      if (count != null) 'count': count,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SideTaskDrawTableCompanion copyWith({
    Value<String>? kind,
    Value<int>? count,
    Value<int>? rowid,
  }) {
    return SideTaskDrawTableCompanion(
      kind: kind ?? this.kind,
      count: count ?? this.count,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (count.present) {
      map['count'] = Variable<int>(count.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SideTaskDrawTableCompanion(')
          ..write('kind: $kind, ')
          ..write('count: $count, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GameTableTable extends GameTable
    with TableInfo<$GameTableTable, GameRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GameTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _headerMeta = const VerificationMeta('header');
  @override
  late final GeneratedColumn<String> header = GeneratedColumn<String>(
    'header',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, header];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'games';
  @override
  VerificationContext validateIntegrity(
    Insertable<GameRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('header')) {
      context.handle(
        _headerMeta,
        header.isAcceptableOrUnknown(data['header']!, _headerMeta),
      );
    } else if (isInserting) {
      context.missing(_headerMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GameRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GameRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      header: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}header'],
      )!,
    );
  }

  @override
  $GameTableTable createAlias(String alias) {
    return $GameTableTable(attachedDatabase, alias);
  }
}

class GameRow extends DataClass implements Insertable<GameRow> {
  final int id;

  /// See `StoredGame.header`.
  final String header;
  const GameRow({required this.id, required this.header});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['header'] = Variable<String>(header);
    return map;
  }

  GameTableCompanion toCompanion(bool nullToAbsent) {
    return GameTableCompanion(id: Value(id), header: Value(header));
  }

  factory GameRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GameRow(
      id: serializer.fromJson<int>(json['id']),
      header: serializer.fromJson<String>(json['header']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'header': serializer.toJson<String>(header),
    };
  }

  GameRow copyWith({int? id, String? header}) =>
      GameRow(id: id ?? this.id, header: header ?? this.header);
  GameRow copyWithCompanion(GameTableCompanion data) {
    return GameRow(
      id: data.id.present ? data.id.value : this.id,
      header: data.header.present ? data.header.value : this.header,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GameRow(')
          ..write('id: $id, ')
          ..write('header: $header')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, header);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GameRow && other.id == this.id && other.header == this.header);
}

class GameTableCompanion extends UpdateCompanion<GameRow> {
  final Value<int> id;
  final Value<String> header;
  const GameTableCompanion({
    this.id = const Value.absent(),
    this.header = const Value.absent(),
  });
  GameTableCompanion.insert({
    this.id = const Value.absent(),
    required String header,
  }) : header = Value(header);
  static Insertable<GameRow> custom({
    Expression<int>? id,
    Expression<String>? header,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (header != null) 'header': header,
    });
  }

  GameTableCompanion copyWith({Value<int>? id, Value<String>? header}) {
    return GameTableCompanion(id: id ?? this.id, header: header ?? this.header);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (header.present) {
      map['header'] = Variable<String>(header.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GameTableCompanion(')
          ..write('id: $id, ')
          ..write('header: $header')
          ..write(')'))
        .toString();
  }
}

class $GameStepTableTable extends GameStepTable
    with TableInfo<$GameStepTableTable, GameStepRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GameStepTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _gameMeta = const VerificationMeta('game');
  @override
  late final GeneratedColumn<int> game = GeneratedColumn<int>(
    'game',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<int> at = GeneratedColumn<int>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seedMeta = const VerificationMeta('seed');
  @override
  late final GeneratedColumn<Uint8List> seed = GeneratedColumn<Uint8List>(
    'seed',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _argumentsMeta = const VerificationMeta(
    'arguments',
  );
  @override
  late final GeneratedColumn<String> arguments = GeneratedColumn<String>(
    'arguments',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _inputsMeta = const VerificationMeta('inputs');
  @override
  late final GeneratedColumn<String> inputs = GeneratedColumn<String>(
    'inputs',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _checkValueMeta = const VerificationMeta(
    'checkValue',
  );
  @override
  late final GeneratedColumn<String> checkValue = GeneratedColumn<String>(
    'check_value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    game,
    number,
    at,
    seed,
    kind,
    arguments,
    inputs,
    checkValue,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'game_steps';
  @override
  VerificationContext validateIntegrity(
    Insertable<GameStepRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('game')) {
      context.handle(
        _gameMeta,
        game.isAcceptableOrUnknown(data['game']!, _gameMeta),
      );
    } else if (isInserting) {
      context.missing(_gameMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('seed')) {
      context.handle(
        _seedMeta,
        seed.isAcceptableOrUnknown(data['seed']!, _seedMeta),
      );
    } else if (isInserting) {
      context.missing(_seedMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('arguments')) {
      context.handle(
        _argumentsMeta,
        arguments.isAcceptableOrUnknown(data['arguments']!, _argumentsMeta),
      );
    } else if (isInserting) {
      context.missing(_argumentsMeta);
    }
    if (data.containsKey('inputs')) {
      context.handle(
        _inputsMeta,
        inputs.isAcceptableOrUnknown(data['inputs']!, _inputsMeta),
      );
    } else if (isInserting) {
      context.missing(_inputsMeta);
    }
    if (data.containsKey('check_value')) {
      context.handle(
        _checkValueMeta,
        checkValue.isAcceptableOrUnknown(data['check_value']!, _checkValueMeta),
      );
    } else if (isInserting) {
      context.missing(_checkValueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {game, number};
  @override
  GameStepRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GameStepRow(
      game: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}game'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}number'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}at'],
      )!,
      seed: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}seed'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      arguments: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}arguments'],
      )!,
      inputs: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}inputs'],
      )!,
      checkValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}check_value'],
      )!,
    );
  }

  @override
  $GameStepTableTable createAlias(String alias) {
    return $GameStepTableTable(attachedDatabase, alias);
  }
}

class GameStepRow extends DataClass implements Insertable<GameStepRow> {
  final int game;

  /// Counts from 1.
  final int number;

  /// In microseconds since 1970, UTC.
  final int at;
  final Uint8List seed;
  final String kind;
  final String arguments;

  /// With private keys of customers, unencrypted like those of the
  /// [AuthorityTable].
  final String inputs;
  final String checkValue;
  const GameStepRow({
    required this.game,
    required this.number,
    required this.at,
    required this.seed,
    required this.kind,
    required this.arguments,
    required this.inputs,
    required this.checkValue,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['game'] = Variable<int>(game);
    map['number'] = Variable<int>(number);
    map['at'] = Variable<int>(at);
    map['seed'] = Variable<Uint8List>(seed);
    map['kind'] = Variable<String>(kind);
    map['arguments'] = Variable<String>(arguments);
    map['inputs'] = Variable<String>(inputs);
    map['check_value'] = Variable<String>(checkValue);
    return map;
  }

  GameStepTableCompanion toCompanion(bool nullToAbsent) {
    return GameStepTableCompanion(
      game: Value(game),
      number: Value(number),
      at: Value(at),
      seed: Value(seed),
      kind: Value(kind),
      arguments: Value(arguments),
      inputs: Value(inputs),
      checkValue: Value(checkValue),
    );
  }

  factory GameStepRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GameStepRow(
      game: serializer.fromJson<int>(json['game']),
      number: serializer.fromJson<int>(json['number']),
      at: serializer.fromJson<int>(json['at']),
      seed: serializer.fromJson<Uint8List>(json['seed']),
      kind: serializer.fromJson<String>(json['kind']),
      arguments: serializer.fromJson<String>(json['arguments']),
      inputs: serializer.fromJson<String>(json['inputs']),
      checkValue: serializer.fromJson<String>(json['checkValue']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'game': serializer.toJson<int>(game),
      'number': serializer.toJson<int>(number),
      'at': serializer.toJson<int>(at),
      'seed': serializer.toJson<Uint8List>(seed),
      'kind': serializer.toJson<String>(kind),
      'arguments': serializer.toJson<String>(arguments),
      'inputs': serializer.toJson<String>(inputs),
      'checkValue': serializer.toJson<String>(checkValue),
    };
  }

  GameStepRow copyWith({
    int? game,
    int? number,
    int? at,
    Uint8List? seed,
    String? kind,
    String? arguments,
    String? inputs,
    String? checkValue,
  }) => GameStepRow(
    game: game ?? this.game,
    number: number ?? this.number,
    at: at ?? this.at,
    seed: seed ?? this.seed,
    kind: kind ?? this.kind,
    arguments: arguments ?? this.arguments,
    inputs: inputs ?? this.inputs,
    checkValue: checkValue ?? this.checkValue,
  );
  GameStepRow copyWithCompanion(GameStepTableCompanion data) {
    return GameStepRow(
      game: data.game.present ? data.game.value : this.game,
      number: data.number.present ? data.number.value : this.number,
      at: data.at.present ? data.at.value : this.at,
      seed: data.seed.present ? data.seed.value : this.seed,
      kind: data.kind.present ? data.kind.value : this.kind,
      arguments: data.arguments.present ? data.arguments.value : this.arguments,
      inputs: data.inputs.present ? data.inputs.value : this.inputs,
      checkValue: data.checkValue.present
          ? data.checkValue.value
          : this.checkValue,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GameStepRow(')
          ..write('game: $game, ')
          ..write('number: $number, ')
          ..write('at: $at, ')
          ..write('seed: $seed, ')
          ..write('kind: $kind, ')
          ..write('arguments: $arguments, ')
          ..write('inputs: $inputs, ')
          ..write('checkValue: $checkValue')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    game,
    number,
    at,
    $driftBlobEquality.hash(seed),
    kind,
    arguments,
    inputs,
    checkValue,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GameStepRow &&
          other.game == this.game &&
          other.number == this.number &&
          other.at == this.at &&
          $driftBlobEquality.equals(other.seed, this.seed) &&
          other.kind == this.kind &&
          other.arguments == this.arguments &&
          other.inputs == this.inputs &&
          other.checkValue == this.checkValue);
}

class GameStepTableCompanion extends UpdateCompanion<GameStepRow> {
  final Value<int> game;
  final Value<int> number;
  final Value<int> at;
  final Value<Uint8List> seed;
  final Value<String> kind;
  final Value<String> arguments;
  final Value<String> inputs;
  final Value<String> checkValue;
  final Value<int> rowid;
  const GameStepTableCompanion({
    this.game = const Value.absent(),
    this.number = const Value.absent(),
    this.at = const Value.absent(),
    this.seed = const Value.absent(),
    this.kind = const Value.absent(),
    this.arguments = const Value.absent(),
    this.inputs = const Value.absent(),
    this.checkValue = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GameStepTableCompanion.insert({
    required int game,
    required int number,
    required int at,
    required Uint8List seed,
    required String kind,
    required String arguments,
    required String inputs,
    required String checkValue,
    this.rowid = const Value.absent(),
  }) : game = Value(game),
       number = Value(number),
       at = Value(at),
       seed = Value(seed),
       kind = Value(kind),
       arguments = Value(arguments),
       inputs = Value(inputs),
       checkValue = Value(checkValue);
  static Insertable<GameStepRow> custom({
    Expression<int>? game,
    Expression<int>? number,
    Expression<int>? at,
    Expression<Uint8List>? seed,
    Expression<String>? kind,
    Expression<String>? arguments,
    Expression<String>? inputs,
    Expression<String>? checkValue,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (game != null) 'game': game,
      if (number != null) 'number': number,
      if (at != null) 'at': at,
      if (seed != null) 'seed': seed,
      if (kind != null) 'kind': kind,
      if (arguments != null) 'arguments': arguments,
      if (inputs != null) 'inputs': inputs,
      if (checkValue != null) 'check_value': checkValue,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GameStepTableCompanion copyWith({
    Value<int>? game,
    Value<int>? number,
    Value<int>? at,
    Value<Uint8List>? seed,
    Value<String>? kind,
    Value<String>? arguments,
    Value<String>? inputs,
    Value<String>? checkValue,
    Value<int>? rowid,
  }) {
    return GameStepTableCompanion(
      game: game ?? this.game,
      number: number ?? this.number,
      at: at ?? this.at,
      seed: seed ?? this.seed,
      kind: kind ?? this.kind,
      arguments: arguments ?? this.arguments,
      inputs: inputs ?? this.inputs,
      checkValue: checkValue ?? this.checkValue,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (game.present) {
      map['game'] = Variable<int>(game.value);
    }
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (at.present) {
      map['at'] = Variable<int>(at.value);
    }
    if (seed.present) {
      map['seed'] = Variable<Uint8List>(seed.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (arguments.present) {
      map['arguments'] = Variable<String>(arguments.value);
    }
    if (inputs.present) {
      map['inputs'] = Variable<String>(inputs.value);
    }
    if (checkValue.present) {
      map['check_value'] = Variable<String>(checkValue.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GameStepTableCompanion(')
          ..write('game: $game, ')
          ..write('number: $number, ')
          ..write('at: $at, ')
          ..write('seed: $seed, ')
          ..write('kind: $kind, ')
          ..write('arguments: $arguments, ')
          ..write('inputs: $inputs, ')
          ..write('checkValue: $checkValue, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AuthorityDatabase extends GeneratedDatabase {
  _$AuthorityDatabase(QueryExecutor e) : super(e);
  $AuthorityDatabaseManager get managers => $AuthorityDatabaseManager(this);
  late final $AuthorityTableTable authorityTable = $AuthorityTableTable(this);
  late final $SideTaskDrawTableTable sideTaskDrawTable =
      $SideTaskDrawTableTable(this);
  late final $GameTableTable gameTable = $GameTableTable(this);
  late final $GameStepTableTable gameStepTable = $GameStepTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    authorityTable,
    sideTaskDrawTable,
    gameTable,
    gameStepTable,
  ];
}

typedef $$AuthorityTableTableCreateCompanionBuilder =
    AuthorityTableCompanion Function({
      required String id,
      required Uint8List privateKey,
      required Uint8List certificate,
      Value<int> rowid,
    });
typedef $$AuthorityTableTableUpdateCompanionBuilder =
    AuthorityTableCompanion Function({
      Value<String> id,
      Value<Uint8List> privateKey,
      Value<Uint8List> certificate,
      Value<int> rowid,
    });

class $$AuthorityTableTableFilterComposer
    extends Composer<_$AuthorityDatabase, $AuthorityTableTable> {
  $$AuthorityTableTableFilterComposer({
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

  ColumnFilters<Uint8List> get privateKey => $composableBuilder(
    column: $table.privateKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get certificate => $composableBuilder(
    column: $table.certificate,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AuthorityTableTableOrderingComposer
    extends Composer<_$AuthorityDatabase, $AuthorityTableTable> {
  $$AuthorityTableTableOrderingComposer({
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

  ColumnOrderings<Uint8List> get privateKey => $composableBuilder(
    column: $table.privateKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get certificate => $composableBuilder(
    column: $table.certificate,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AuthorityTableTableAnnotationComposer
    extends Composer<_$AuthorityDatabase, $AuthorityTableTable> {
  $$AuthorityTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<Uint8List> get privateKey => $composableBuilder(
    column: $table.privateKey,
    builder: (column) => column,
  );

  GeneratedColumn<Uint8List> get certificate => $composableBuilder(
    column: $table.certificate,
    builder: (column) => column,
  );
}

class $$AuthorityTableTableTableManager
    extends
        RootTableManager<
          _$AuthorityDatabase,
          $AuthorityTableTable,
          AuthorityRow,
          $$AuthorityTableTableFilterComposer,
          $$AuthorityTableTableOrderingComposer,
          $$AuthorityTableTableAnnotationComposer,
          $$AuthorityTableTableCreateCompanionBuilder,
          $$AuthorityTableTableUpdateCompanionBuilder,
          (
            AuthorityRow,
            BaseReferences<
              _$AuthorityDatabase,
              $AuthorityTableTable,
              AuthorityRow
            >,
          ),
          AuthorityRow,
          PrefetchHooks Function()
        > {
  $$AuthorityTableTableTableManager(
    _$AuthorityDatabase db,
    $AuthorityTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AuthorityTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AuthorityTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AuthorityTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<Uint8List> privateKey = const Value.absent(),
                Value<Uint8List> certificate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AuthorityTableCompanion(
                id: id,
                privateKey: privateKey,
                certificate: certificate,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required Uint8List privateKey,
                required Uint8List certificate,
                Value<int> rowid = const Value.absent(),
              }) => AuthorityTableCompanion.insert(
                id: id,
                privateKey: privateKey,
                certificate: certificate,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AuthorityTableTable, AuthorityRow>(table),
                  BaseReferences<
                    _$AuthorityDatabase,
                    $AuthorityTableTable,
                    AuthorityRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AuthorityTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AuthorityDatabase,
      $AuthorityTableTable,
      AuthorityRow,
      $$AuthorityTableTableFilterComposer,
      $$AuthorityTableTableOrderingComposer,
      $$AuthorityTableTableAnnotationComposer,
      $$AuthorityTableTableCreateCompanionBuilder,
      $$AuthorityTableTableUpdateCompanionBuilder,
      (
        AuthorityRow,
        BaseReferences<_$AuthorityDatabase, $AuthorityTableTable, AuthorityRow>,
      ),
      AuthorityRow,
      PrefetchHooks Function()
    >;
typedef $$SideTaskDrawTableTableCreateCompanionBuilder =
    SideTaskDrawTableCompanion Function({
      required String kind,
      required int count,
      Value<int> rowid,
    });
typedef $$SideTaskDrawTableTableUpdateCompanionBuilder =
    SideTaskDrawTableCompanion Function({
      Value<String> kind,
      Value<int> count,
      Value<int> rowid,
    });

class $$SideTaskDrawTableTableFilterComposer
    extends Composer<_$AuthorityDatabase, $SideTaskDrawTableTable> {
  $$SideTaskDrawTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SideTaskDrawTableTableOrderingComposer
    extends Composer<_$AuthorityDatabase, $SideTaskDrawTableTable> {
  $$SideTaskDrawTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SideTaskDrawTableTableAnnotationComposer
    extends Composer<_$AuthorityDatabase, $SideTaskDrawTableTable> {
  $$SideTaskDrawTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get count =>
      $composableBuilder(column: $table.count, builder: (column) => column);
}

class $$SideTaskDrawTableTableTableManager
    extends
        RootTableManager<
          _$AuthorityDatabase,
          $SideTaskDrawTableTable,
          SideTaskDrawRow,
          $$SideTaskDrawTableTableFilterComposer,
          $$SideTaskDrawTableTableOrderingComposer,
          $$SideTaskDrawTableTableAnnotationComposer,
          $$SideTaskDrawTableTableCreateCompanionBuilder,
          $$SideTaskDrawTableTableUpdateCompanionBuilder,
          (
            SideTaskDrawRow,
            BaseReferences<
              _$AuthorityDatabase,
              $SideTaskDrawTableTable,
              SideTaskDrawRow
            >,
          ),
          SideTaskDrawRow,
          PrefetchHooks Function()
        > {
  $$SideTaskDrawTableTableTableManager(
    _$AuthorityDatabase db,
    $SideTaskDrawTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SideTaskDrawTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SideTaskDrawTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SideTaskDrawTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> kind = const Value.absent(),
                Value<int> count = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SideTaskDrawTableCompanion(
                kind: kind,
                count: count,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String kind,
                required int count,
                Value<int> rowid = const Value.absent(),
              }) => SideTaskDrawTableCompanion.insert(
                kind: kind,
                count: count,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SideTaskDrawTableTable, SideTaskDrawRow>(table),
                  BaseReferences<
                    _$AuthorityDatabase,
                    $SideTaskDrawTableTable,
                    SideTaskDrawRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SideTaskDrawTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AuthorityDatabase,
      $SideTaskDrawTableTable,
      SideTaskDrawRow,
      $$SideTaskDrawTableTableFilterComposer,
      $$SideTaskDrawTableTableOrderingComposer,
      $$SideTaskDrawTableTableAnnotationComposer,
      $$SideTaskDrawTableTableCreateCompanionBuilder,
      $$SideTaskDrawTableTableUpdateCompanionBuilder,
      (
        SideTaskDrawRow,
        BaseReferences<
          _$AuthorityDatabase,
          $SideTaskDrawTableTable,
          SideTaskDrawRow
        >,
      ),
      SideTaskDrawRow,
      PrefetchHooks Function()
    >;
typedef $$GameTableTableCreateCompanionBuilder = GameTableCompanion Function({
  Value<int> id,
  required String header,
});
typedef $$GameTableTableUpdateCompanionBuilder = GameTableCompanion Function({
  Value<int> id,
  Value<String> header,
});

class $$GameTableTableFilterComposer
    extends Composer<_$AuthorityDatabase, $GameTableTable> {
  $$GameTableTableFilterComposer({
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

  ColumnFilters<String> get header => $composableBuilder(
    column: $table.header,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GameTableTableOrderingComposer
    extends Composer<_$AuthorityDatabase, $GameTableTable> {
  $$GameTableTableOrderingComposer({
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

  ColumnOrderings<String> get header => $composableBuilder(
    column: $table.header,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GameTableTableAnnotationComposer
    extends Composer<_$AuthorityDatabase, $GameTableTable> {
  $$GameTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get header =>
      $composableBuilder(column: $table.header, builder: (column) => column);
}

class $$GameTableTableTableManager
    extends
        RootTableManager<
          _$AuthorityDatabase,
          $GameTableTable,
          GameRow,
          $$GameTableTableFilterComposer,
          $$GameTableTableOrderingComposer,
          $$GameTableTableAnnotationComposer,
          $$GameTableTableCreateCompanionBuilder,
          $$GameTableTableUpdateCompanionBuilder,
          (
            GameRow,
            BaseReferences<_$AuthorityDatabase, $GameTableTable, GameRow>,
          ),
          GameRow,
          PrefetchHooks Function()
        > {
  $$GameTableTableTableManager(_$AuthorityDatabase db, $GameTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GameTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GameTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GameTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> header = const Value.absent(),
          }) => GameTableCompanion(id: id, header: header),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String header,
          }) => GameTableCompanion.insert(id: id, header: header),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GameTableTable, GameRow>(table),
                  BaseReferences<_$AuthorityDatabase, $GameTableTable, GameRow>(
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

typedef $$GameTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AuthorityDatabase,
      $GameTableTable,
      GameRow,
      $$GameTableTableFilterComposer,
      $$GameTableTableOrderingComposer,
      $$GameTableTableAnnotationComposer,
      $$GameTableTableCreateCompanionBuilder,
      $$GameTableTableUpdateCompanionBuilder,
      (GameRow, BaseReferences<_$AuthorityDatabase, $GameTableTable, GameRow>),
      GameRow,
      PrefetchHooks Function()
    >;
typedef $$GameStepTableTableCreateCompanionBuilder =
    GameStepTableCompanion Function({
      required int game,
      required int number,
      required int at,
      required Uint8List seed,
      required String kind,
      required String arguments,
      required String inputs,
      required String checkValue,
      Value<int> rowid,
    });
typedef $$GameStepTableTableUpdateCompanionBuilder =
    GameStepTableCompanion Function({
      Value<int> game,
      Value<int> number,
      Value<int> at,
      Value<Uint8List> seed,
      Value<String> kind,
      Value<String> arguments,
      Value<String> inputs,
      Value<String> checkValue,
      Value<int> rowid,
    });

class $$GameStepTableTableFilterComposer
    extends Composer<_$AuthorityDatabase, $GameStepTableTable> {
  $$GameStepTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get game => $composableBuilder(
    column: $table.game,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get seed => $composableBuilder(
    column: $table.seed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get arguments => $composableBuilder(
    column: $table.arguments,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get inputs => $composableBuilder(
    column: $table.inputs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get checkValue => $composableBuilder(
    column: $table.checkValue,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GameStepTableTableOrderingComposer
    extends Composer<_$AuthorityDatabase, $GameStepTableTable> {
  $$GameStepTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get game => $composableBuilder(
    column: $table.game,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get seed => $composableBuilder(
    column: $table.seed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get arguments => $composableBuilder(
    column: $table.arguments,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get inputs => $composableBuilder(
    column: $table.inputs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get checkValue => $composableBuilder(
    column: $table.checkValue,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GameStepTableTableAnnotationComposer
    extends Composer<_$AuthorityDatabase, $GameStepTableTable> {
  $$GameStepTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get game =>
      $composableBuilder(column: $table.game, builder: (column) => column);

  GeneratedColumn<int> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<int> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<Uint8List> get seed =>
      $composableBuilder(column: $table.seed, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get arguments =>
      $composableBuilder(column: $table.arguments, builder: (column) => column);

  GeneratedColumn<String> get inputs =>
      $composableBuilder(column: $table.inputs, builder: (column) => column);

  GeneratedColumn<String> get checkValue => $composableBuilder(
    column: $table.checkValue,
    builder: (column) => column,
  );
}

class $$GameStepTableTableTableManager
    extends
        RootTableManager<
          _$AuthorityDatabase,
          $GameStepTableTable,
          GameStepRow,
          $$GameStepTableTableFilterComposer,
          $$GameStepTableTableOrderingComposer,
          $$GameStepTableTableAnnotationComposer,
          $$GameStepTableTableCreateCompanionBuilder,
          $$GameStepTableTableUpdateCompanionBuilder,
          (
            GameStepRow,
            BaseReferences<
              _$AuthorityDatabase,
              $GameStepTableTable,
              GameStepRow
            >,
          ),
          GameStepRow,
          PrefetchHooks Function()
        > {
  $$GameStepTableTableTableManager(
    _$AuthorityDatabase db,
    $GameStepTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GameStepTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GameStepTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GameStepTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> game = const Value.absent(),
                Value<int> number = const Value.absent(),
                Value<int> at = const Value.absent(),
                Value<Uint8List> seed = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> arguments = const Value.absent(),
                Value<String> inputs = const Value.absent(),
                Value<String> checkValue = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GameStepTableCompanion(
                game: game,
                number: number,
                at: at,
                seed: seed,
                kind: kind,
                arguments: arguments,
                inputs: inputs,
                checkValue: checkValue,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int game,
                required int number,
                required int at,
                required Uint8List seed,
                required String kind,
                required String arguments,
                required String inputs,
                required String checkValue,
                Value<int> rowid = const Value.absent(),
              }) => GameStepTableCompanion.insert(
                game: game,
                number: number,
                at: at,
                seed: seed,
                kind: kind,
                arguments: arguments,
                inputs: inputs,
                checkValue: checkValue,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GameStepTableTable, GameStepRow>(table),
                  BaseReferences<
                    _$AuthorityDatabase,
                    $GameStepTableTable,
                    GameStepRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GameStepTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AuthorityDatabase,
      $GameStepTableTable,
      GameStepRow,
      $$GameStepTableTableFilterComposer,
      $$GameStepTableTableOrderingComposer,
      $$GameStepTableTableAnnotationComposer,
      $$GameStepTableTableCreateCompanionBuilder,
      $$GameStepTableTableUpdateCompanionBuilder,
      (
        GameStepRow,
        BaseReferences<_$AuthorityDatabase, $GameStepTableTable, GameStepRow>,
      ),
      GameStepRow,
      PrefetchHooks Function()
    >;

class $AuthorityDatabaseManager {
  final _$AuthorityDatabase _db;
  $AuthorityDatabaseManager(this._db);
  $$AuthorityTableTableTableManager get authorityTable =>
      $$AuthorityTableTableTableManager(_db, _db.authorityTable);
  $$SideTaskDrawTableTableTableManager get sideTaskDrawTable =>
      $$SideTaskDrawTableTableTableManager(_db, _db.sideTaskDrawTable);
  $$GameTableTableTableManager get gameTable =>
      $$GameTableTableTableManager(_db, _db.gameTable);
  $$GameStepTableTableTableManager get gameStepTable =>
      $$GameStepTableTableTableManager(_db, _db.gameStepTable);
}
