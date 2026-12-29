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
  /// `root` or the slug of a neighbour company.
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

abstract class _$AuthorityDatabase extends GeneratedDatabase {
  _$AuthorityDatabase(QueryExecutor e) : super(e);
  $AuthorityDatabaseManager get managers => $AuthorityDatabaseManager(this);
  late final $AuthorityTableTable authorityTable = $AuthorityTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [authorityTable];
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

class $AuthorityDatabaseManager {
  final _$AuthorityDatabase _db;
  $AuthorityDatabaseManager(this._db);
  $$AuthorityTableTableTableManager get authorityTable =>
      $$AuthorityTableTableTableManager(_db, _db.authorityTable);
}
