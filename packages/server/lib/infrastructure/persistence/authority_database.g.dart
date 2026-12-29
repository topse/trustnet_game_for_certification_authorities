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

abstract class _$AuthorityDatabase extends GeneratedDatabase {
  _$AuthorityDatabase(QueryExecutor e) : super(e);
  $AuthorityDatabaseManager get managers => $AuthorityDatabaseManager(this);
  late final $AuthorityTableTable authorityTable = $AuthorityTableTable(this);
  late final $SideTaskDrawTableTable sideTaskDrawTable =
      $SideTaskDrawTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    authorityTable,
    sideTaskDrawTable,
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

class $AuthorityDatabaseManager {
  final _$AuthorityDatabase _db;
  $AuthorityDatabaseManager(this._db);
  $$AuthorityTableTableTableManager get authorityTable =>
      $$AuthorityTableTableTableManager(_db, _db.authorityTable);
  $$SideTaskDrawTableTableTableManager get sideTaskDrawTable =>
      $$SideTaskDrawTableTableTableManager(_db, _db.sideTaskDrawTable);
}
