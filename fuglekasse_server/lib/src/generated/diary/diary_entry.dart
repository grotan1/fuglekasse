/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_null_comparison

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _ida;
import 'package:fuglekasse_server/src/generated/protocol.dart' as _iydbflsq;
import 'package:serverpod/serverpod.dart' as _is;
import '../birdhouses/birdhouse.dart' as _ixysaedd;
import '../clips/clip.dart' as _iu21cpkq;
import '../diary/diary_kind.dart' as _ijtt5r4z;
import '../pictures/snapshot.dart' as _iirwei5a;

/// Something the admin has noted about a box. Its picture or clip is not
/// deleted when it gets old.
abstract class DiaryEntry
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  DiaryEntry._({
    this.id,
    required this.birdhouseId,
    this.birdhouse,
    required this.kind,
    required this.happenedAt,
    this.note,
    this.snapshotId,
    this.snapshot,
    this.clipId,
    this.clip,
  });

  factory DiaryEntry({
    int? id,
    required int birdhouseId,
    _ixysaedd.Birdhouse? birdhouse,
    required _ijtt5r4z.DiaryKind kind,
    required DateTime happenedAt,
    String? note,
    int? snapshotId,
    _iirwei5a.Snapshot? snapshot,
    int? clipId,
    _iu21cpkq.Clip? clip,
  }) = _DiaryEntryImpl;

  factory DiaryEntry.fromJson(Map<String, dynamic> jsonSerialization) {
    return DiaryEntry(
      id: jsonSerialization['id'] as int?,
      birdhouseId: jsonSerialization['birdhouseId'] as int,
      birdhouse: jsonSerialization['birdhouse'] == null
          ? null
          : _iydbflsq.Protocol().deserialize<_ixysaedd.Birdhouse>(
              jsonSerialization['birdhouse'],
            ),
      kind: _ijtt5r4z.DiaryKind.fromJson((jsonSerialization['kind'] as String)),
      happenedAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['happenedAt'],
      ),
      note: jsonSerialization['note'] as String?,
      snapshotId: jsonSerialization['snapshotId'] as int?,
      snapshot: jsonSerialization['snapshot'] == null
          ? null
          : _iydbflsq.Protocol().deserialize<_iirwei5a.Snapshot>(
              jsonSerialization['snapshot'],
            ),
      clipId: jsonSerialization['clipId'] as int?,
      clip: jsonSerialization['clip'] == null
          ? null
          : _iydbflsq.Protocol().deserialize<_iu21cpkq.Clip>(
              jsonSerialization['clip'],
            ),
    );
  }

  static final t = DiaryEntryTable();

  static const db = DiaryEntryRepository._();

  @override
  int? id;

  int birdhouseId;

  _ixysaedd.Birdhouse? birdhouse;

  _ijtt5r4z.DiaryKind kind;

  /// When the picture was taken, or the clip started.
  DateTime happenedAt;

  String? note;

  int? snapshotId;

  /// Only one of these is set, and none if it has been deleted.
  _iirwei5a.Snapshot? snapshot;

  int? clipId;

  _iu21cpkq.Clip? clip;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [DiaryEntry]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  DiaryEntry copyWith({
    int? id,
    int? birdhouseId,
    _ixysaedd.Birdhouse? birdhouse = const _UndefinedDiaryEntry$birdhouse(),
    _ijtt5r4z.DiaryKind? kind,
    DateTime? happenedAt,
    String? note,
    int? snapshotId,
    _iirwei5a.Snapshot? snapshot = const _UndefinedDiaryEntry$snapshot(),
    int? clipId,
    _iu21cpkq.Clip? clip = const _UndefinedDiaryEntry$clip(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'DiaryEntry',
      if (id != null) 'id': id,
      'birdhouseId': birdhouseId,
      if (birdhouse != null) 'birdhouse': birdhouse?.toJson(),
      'kind': kind.toJson(),
      'happenedAt': happenedAt.toJson(),
      if (note != null) 'note': note,
      if (snapshotId != null) 'snapshotId': snapshotId,
      if (snapshot != null) 'snapshot': snapshot?.toJson(),
      if (clipId != null) 'clipId': clipId,
      if (clip != null) 'clip': clip?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static DiaryEntryInclude include({
    _ixysaedd.BirdhouseInclude? birdhouse,
    _iirwei5a.SnapshotInclude? snapshot,
    _iu21cpkq.ClipInclude? clip,
  }) {
    return DiaryEntryInclude._(
      birdhouse: birdhouse,
      snapshot: snapshot,
      clip: clip,
    );
  }

  static DiaryEntryIncludeList includeList({
    _is.WhereExpressionBuilder<DiaryEntryTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<DiaryEntryTable>? orderBy,
    _is.OrderByListBuilder<DiaryEntryTable>? orderByList,
    DiaryEntryInclude? include,
  }) {
    return DiaryEntryIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(DiaryEntry.t),
      orderByList: orderByList?.call(DiaryEntry.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedDiaryEntry$birdhouse extends _is.UndefinedSentinel
    implements _ixysaedd.Birdhouse {
  const _UndefinedDiaryEntry$birdhouse();
}

class _UndefinedDiaryEntry$snapshot extends _is.UndefinedSentinel
    implements _iirwei5a.Snapshot {
  const _UndefinedDiaryEntry$snapshot();
}

class _UndefinedDiaryEntry$clip extends _is.UndefinedSentinel
    implements _iu21cpkq.Clip {
  const _UndefinedDiaryEntry$clip();
}

class _DiaryEntryImpl extends DiaryEntry {
  _DiaryEntryImpl({
    int? id,
    required int birdhouseId,
    _ixysaedd.Birdhouse? birdhouse,
    required _ijtt5r4z.DiaryKind kind,
    required DateTime happenedAt,
    String? note,
    int? snapshotId,
    _iirwei5a.Snapshot? snapshot,
    int? clipId,
    _iu21cpkq.Clip? clip,
  }) : super._(
         id: id,
         birdhouseId: birdhouseId,
         birdhouse: birdhouse,
         kind: kind,
         happenedAt: happenedAt,
         note: note,
         snapshotId: snapshotId,
         snapshot: snapshot,
         clipId: clipId,
         clip: clip,
       );

  /// Returns a shallow copy of this [DiaryEntry]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  DiaryEntry copyWith({
    Object? id = _Undefined,
    int? birdhouseId,
    _ixysaedd.Birdhouse? birdhouse = const _UndefinedDiaryEntry$birdhouse(),
    _ijtt5r4z.DiaryKind? kind,
    DateTime? happenedAt,
    Object? note = _Undefined,
    Object? snapshotId = _Undefined,
    _iirwei5a.Snapshot? snapshot = const _UndefinedDiaryEntry$snapshot(),
    Object? clipId = _Undefined,
    _iu21cpkq.Clip? clip = const _UndefinedDiaryEntry$clip(),
  }) {
    return DiaryEntry(
      id: id is int? ? id : this.id,
      birdhouseId: birdhouseId ?? this.birdhouseId,
      birdhouse: birdhouse is _is.UndefinedSentinel
          ? this.birdhouse?.copyWith()
          : birdhouse,
      kind: kind ?? this.kind,
      happenedAt: happenedAt ?? this.happenedAt,
      note: note is String? ? note : this.note,
      snapshotId: snapshotId is int? ? snapshotId : this.snapshotId,
      snapshot: snapshot is _is.UndefinedSentinel
          ? this.snapshot?.copyWith()
          : snapshot,
      clipId: clipId is int? ? clipId : this.clipId,
      clip: clip is _is.UndefinedSentinel ? this.clip?.copyWith() : clip,
    );
  }
}

class DiaryEntryUpdateTable extends _is.UpdateTable<DiaryEntryTable> {
  DiaryEntryUpdateTable(super.table);

  _is.ColumnValue<int, int> birdhouseId(int value) => _is.ColumnValue(
    table.birdhouseId,
    value,
  );

  _is.ColumnValue<_ijtt5r4z.DiaryKind, _ijtt5r4z.DiaryKind> kind(
    _ijtt5r4z.DiaryKind value,
  ) => _is.ColumnValue(
    table.kind,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> happenedAt(DateTime value) =>
      _is.ColumnValue(
        table.happenedAt,
        value,
      );

  _is.ColumnValue<String, String> note(String? value) => _is.ColumnValue(
    table.note,
    value,
  );

  _is.ColumnValue<int, int> snapshotId(int? value) => _is.ColumnValue(
    table.snapshotId,
    value,
  );

  _is.ColumnValue<int, int> clipId(int? value) => _is.ColumnValue(
    table.clipId,
    value,
  );
}

class DiaryEntryTable extends _is.Table<int?> {
  DiaryEntryTable({super.tableRelation}) : super(tableName: 'diary_entry') {
    updateTable = DiaryEntryUpdateTable(this);
    birdhouseId = _is.ColumnInt(
      'birdhouseId',
      this,
    );
    kind = _is.ColumnEnum(
      'kind',
      this,
      _is.EnumSerialization.byName,
    );
    happenedAt = _is.ColumnDateTime(
      'happenedAt',
      this,
    );
    note = _is.ColumnString(
      'note',
      this,
    );
    snapshotId = _is.ColumnInt(
      'snapshotId',
      this,
    );
    clipId = _is.ColumnInt(
      'clipId',
      this,
    );
  }

  late final DiaryEntryUpdateTable updateTable;

  late final _is.ColumnInt birdhouseId;

  _ixysaedd.BirdhouseTable? _birdhouse;

  late final _is.ColumnEnum<_ijtt5r4z.DiaryKind> kind;

  /// When the picture was taken, or the clip started.
  late final _is.ColumnDateTime happenedAt;

  late final _is.ColumnString note;

  late final _is.ColumnInt snapshotId;

  /// Only one of these is set, and none if it has been deleted.
  _iirwei5a.SnapshotTable? _snapshot;

  late final _is.ColumnInt clipId;

  _iu21cpkq.ClipTable? _clip;

  _ixysaedd.BirdhouseTable get birdhouse {
    if (_birdhouse != null) return _birdhouse!;
    _birdhouse = _is.createRelationTable(
      relationFieldName: 'birdhouse',
      field: DiaryEntry.t.birdhouseId,
      foreignField: _ixysaedd.Birdhouse.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _ixysaedd.BirdhouseTable(tableRelation: foreignTableRelation),
    );
    return _birdhouse!;
  }

  _iirwei5a.SnapshotTable get snapshot {
    if (_snapshot != null) return _snapshot!;
    _snapshot = _is.createRelationTable(
      relationFieldName: 'snapshot',
      field: DiaryEntry.t.snapshotId,
      foreignField: _iirwei5a.Snapshot.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iirwei5a.SnapshotTable(tableRelation: foreignTableRelation),
    );
    return _snapshot!;
  }

  _iu21cpkq.ClipTable get clip {
    if (_clip != null) return _clip!;
    _clip = _is.createRelationTable(
      relationFieldName: 'clip',
      field: DiaryEntry.t.clipId,
      foreignField: _iu21cpkq.Clip.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iu21cpkq.ClipTable(tableRelation: foreignTableRelation),
    );
    return _clip!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    birdhouseId,
    kind,
    happenedAt,
    note,
    snapshotId,
    clipId,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'birdhouse') {
      return birdhouse;
    }
    if (relationField == 'snapshot') {
      return snapshot;
    }
    if (relationField == 'clip') {
      return clip;
    }
    return null;
  }
}

class DiaryEntryInclude extends _is.IncludeObject {
  DiaryEntryInclude._({
    _ixysaedd.BirdhouseInclude? birdhouse,
    _iirwei5a.SnapshotInclude? snapshot,
    _iu21cpkq.ClipInclude? clip,
  }) {
    _birdhouse = birdhouse;
    _snapshot = snapshot;
    _clip = clip;
  }

  _ixysaedd.BirdhouseInclude? _birdhouse;

  _iirwei5a.SnapshotInclude? _snapshot;

  _iu21cpkq.ClipInclude? _clip;

  @override
  Map<String, _is.Include?> get includes => {
    'birdhouse': _birdhouse,
    'snapshot': _snapshot,
    'clip': _clip,
  };

  @override
  _is.Table<int?> get table => DiaryEntry.t;
}

class DiaryEntryIncludeList extends _is.IncludeList {
  DiaryEntryIncludeList._({
    _is.WhereExpressionBuilder<DiaryEntryTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(DiaryEntry.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => DiaryEntry.t;
}

class DiaryEntryRepository {
  const DiaryEntryRepository._();

  final attachRow = const DiaryEntryAttachRowRepository._();

  final detachRow = const DiaryEntryDetachRowRepository._();

  /// Returns a list of [DiaryEntry]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<DiaryEntry>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<DiaryEntryTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<DiaryEntryTable>? orderBy,
    _is.OrderByListBuilder<DiaryEntryTable>? orderByList,
    _is.Transaction? transaction,
    DiaryEntryInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<DiaryEntry>(
      where: where?.call(DiaryEntry.t),
      orderBy: orderBy?.call(DiaryEntry.t),
      orderByList: orderByList?.call(DiaryEntry.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [DiaryEntry]s matching the given query parameters every time the
  /// source tables are modified.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// Use [throttle] to specify the minimum interval between queries. It can
  /// also be set to `null`, in which case the stream will only be throttled
  /// when its subscription is paused.
  ///
  /// Source tables are collected from the queried table, [where], [orderBy],
  /// [orderByList], and the [include] graph. [alsoTriggerOnTables] is added
  /// to that set. Pass [Table] instances such as `DiaryEntry.t`.
  ///
  /// Raw [Expression] SQL is not inspected. Tables referenced only in raw
  /// SQL must be passed via [alsoTriggerOnTables].
  ///
  /// The stream always reads committed state and never joins an ambient
  /// [Transaction]. Emissions for a write fire after that write commits.
  ///
  /// Currently only supported on SQLite. Calling this method on PostgreSQL
  /// throws an [UnsupportedError].
  ///
  /// ```dart
  /// var subscription = Persons.db.watch(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// ).listen((persons) {
  ///   // Handle the latest matching rows.
  /// });
  /// ```
  _ida.Stream<List<DiaryEntry>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<DiaryEntryTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<DiaryEntryTable>? orderBy,
    _is.OrderByListBuilder<DiaryEntryTable>? orderByList,
    DiaryEntryInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<DiaryEntry>(
      where: where?.call(DiaryEntry.t),
      orderBy: orderBy?.call(DiaryEntry.t),
      orderByList: orderByList?.call(DiaryEntry.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [DiaryEntry] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<DiaryEntry?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<DiaryEntryTable>? where,
    int? offset,
    _is.OrderByBuilder<DiaryEntryTable>? orderBy,
    _is.OrderByListBuilder<DiaryEntryTable>? orderByList,
    _is.Transaction? transaction,
    DiaryEntryInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<DiaryEntry>(
      where: where?.call(DiaryEntry.t),
      orderBy: orderBy?.call(DiaryEntry.t),
      orderByList: orderByList?.call(DiaryEntry.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [DiaryEntry] by its [id] or null if no such row exists.
  Future<DiaryEntry?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    DiaryEntryInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<DiaryEntry>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [DiaryEntry]s in the list and returns the inserted rows.
  ///
  /// The returned [DiaryEntry]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  ///
  /// If [noReturn] is set to `true`, the inserted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<DiaryEntry>> insert(
    _is.DatabaseSession session,
    List<DiaryEntry> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<DiaryEntry>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [DiaryEntry] and returns the inserted row.
  ///
  /// The returned [DiaryEntry] will have its `id` field set.
  Future<DiaryEntry> insertRow(
    _is.DatabaseSession session,
    DiaryEntry row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<DiaryEntry>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [DiaryEntry]s in the list and returns the resulting rows.
  ///
  /// If a row conflicts on the given [conflictColumns], the existing row is
  /// updated with the new values. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies to rows matching the
  /// given expression. Conflicting rows that don't match are skipped and not
  /// returned, so the resulting list may be shorter than [rows].
  ///
  /// The returned [DiaryEntry]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<DiaryEntry>> upsert(
    _is.DatabaseSession session,
    List<DiaryEntry> rows, {
    required _is.ColumnSelections<DiaryEntryTable> conflictColumns,
    _is.ColumnSelections<DiaryEntryTable>? updateColumns,
    _is.WhereExpressionBuilder<DiaryEntryTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<DiaryEntry>(
      rows,
      conflictColumns: conflictColumns(DiaryEntry.t),
      updateColumns: updateColumns?.call(DiaryEntry.t),
      updateWhere: updateWhere?.call(DiaryEntry.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [DiaryEntry] and returns the resulting row.
  ///
  /// If the row conflicts on the given [conflictColumns], the existing row is
  /// updated. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies when the existing
  /// row matches the expression. Returns `null` if no row was affected — for
  /// example when [updateWhere] does not match the conflicting row.
  ///
  /// The returned [DiaryEntry] will have its `id` field set.
  Future<DiaryEntry?> upsertRow(
    _is.DatabaseSession session,
    DiaryEntry row, {
    required _is.ColumnSelections<DiaryEntryTable> conflictColumns,
    _is.ColumnSelections<DiaryEntryTable>? updateColumns,
    _is.WhereExpressionBuilder<DiaryEntryTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<DiaryEntry>(
      row,
      conflictColumns: conflictColumns(DiaryEntry.t),
      updateColumns: updateColumns?.call(DiaryEntry.t),
      updateWhere: updateWhere?.call(DiaryEntry.t),
      transaction: transaction,
    );
  }

  /// Updates all [DiaryEntry]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<DiaryEntry>> update(
    _is.DatabaseSession session,
    List<DiaryEntry> rows, {
    _is.ColumnSelections<DiaryEntryTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<DiaryEntry>(
      rows,
      columns: columns?.call(DiaryEntry.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [DiaryEntry]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<DiaryEntry> updateRow(
    _is.DatabaseSession session,
    DiaryEntry row, {
    _is.ColumnSelections<DiaryEntryTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<DiaryEntry>(
      row,
      columns: columns?.call(DiaryEntry.t),
      transaction: transaction,
    );
  }

  /// Updates a single [DiaryEntry] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<DiaryEntry?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<DiaryEntryUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<DiaryEntry>(
      id,
      columnValues: columnValues(DiaryEntry.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [DiaryEntry]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<DiaryEntry>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<DiaryEntryUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<DiaryEntryTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<DiaryEntryTable>? orderBy,
    _is.OrderByListBuilder<DiaryEntryTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<DiaryEntry>(
      columnValues: columnValues(DiaryEntry.t.updateTable),
      where: where(DiaryEntry.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(DiaryEntry.t),
      orderByList: orderByList?.call(DiaryEntry.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [DiaryEntry]s in the list and returns the deleted rows.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<DiaryEntry>> delete(
    _is.DatabaseSession session,
    List<DiaryEntry> rows, {
    _is.OrderByBuilder<DiaryEntryTable>? orderBy,
    _is.OrderByListBuilder<DiaryEntryTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<DiaryEntry>(
      rows,
      orderBy: orderBy?.call(DiaryEntry.t),
      orderByList: orderByList?.call(DiaryEntry.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [DiaryEntry].
  Future<DiaryEntry> deleteRow(
    _is.DatabaseSession session,
    DiaryEntry row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<DiaryEntry>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<DiaryEntry>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<DiaryEntryTable> where,
    _is.OrderByBuilder<DiaryEntryTable>? orderBy,
    _is.OrderByListBuilder<DiaryEntryTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<DiaryEntry>(
      where: where(DiaryEntry.t),
      orderBy: orderBy?.call(DiaryEntry.t),
      orderByList: orderByList?.call(DiaryEntry.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<DiaryEntryTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<DiaryEntry>(
      where: where?.call(DiaryEntry.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [DiaryEntry] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<DiaryEntryTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<DiaryEntry>(
      where: where(DiaryEntry.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class DiaryEntryAttachRowRepository {
  const DiaryEntryAttachRowRepository._();

  /// Creates a relation between the given [DiaryEntry] and [Birdhouse]
  /// by setting the [DiaryEntry]'s foreign key `birdhouseId` to refer to the [Birdhouse].
  Future<void> birdhouse(
    _is.DatabaseSession session,
    DiaryEntry diaryEntry,
    _ixysaedd.Birdhouse birdhouse, {
    _is.Transaction? transaction,
  }) async {
    if (diaryEntry.id == null) {
      throw ArgumentError.notNull('diaryEntry.id');
    }
    if (birdhouse.id == null) {
      throw ArgumentError.notNull('birdhouse.id');
    }

    var $diaryEntry = diaryEntry.copyWith(birdhouseId: birdhouse.id);
    await session.db.updateRow<DiaryEntry>(
      $diaryEntry,
      columns: [DiaryEntry.t.birdhouseId],
      transaction: transaction,
    );
  }

  /// Creates a relation between the given [DiaryEntry] and [Snapshot]
  /// by setting the [DiaryEntry]'s foreign key `snapshotId` to refer to the [Snapshot].
  Future<void> snapshot(
    _is.DatabaseSession session,
    DiaryEntry diaryEntry,
    _iirwei5a.Snapshot snapshot, {
    _is.Transaction? transaction,
  }) async {
    if (diaryEntry.id == null) {
      throw ArgumentError.notNull('diaryEntry.id');
    }
    if (snapshot.id == null) {
      throw ArgumentError.notNull('snapshot.id');
    }

    var $diaryEntry = diaryEntry.copyWith(snapshotId: snapshot.id);
    await session.db.updateRow<DiaryEntry>(
      $diaryEntry,
      columns: [DiaryEntry.t.snapshotId],
      transaction: transaction,
    );
  }

  /// Creates a relation between the given [DiaryEntry] and [Clip]
  /// by setting the [DiaryEntry]'s foreign key `clipId` to refer to the [Clip].
  Future<void> clip(
    _is.DatabaseSession session,
    DiaryEntry diaryEntry,
    _iu21cpkq.Clip clip, {
    _is.Transaction? transaction,
  }) async {
    if (diaryEntry.id == null) {
      throw ArgumentError.notNull('diaryEntry.id');
    }
    if (clip.id == null) {
      throw ArgumentError.notNull('clip.id');
    }

    var $diaryEntry = diaryEntry.copyWith(clipId: clip.id);
    await session.db.updateRow<DiaryEntry>(
      $diaryEntry,
      columns: [DiaryEntry.t.clipId],
      transaction: transaction,
    );
  }
}

class DiaryEntryDetachRowRepository {
  const DiaryEntryDetachRowRepository._();

  /// Detaches the relation between this [DiaryEntry] and the [Snapshot] set in `snapshot`
  /// by setting the [DiaryEntry]'s foreign key `snapshotId` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> snapshot(
    _is.DatabaseSession session,
    DiaryEntry diaryEntry, {
    _is.Transaction? transaction,
  }) async {
    if (diaryEntry.id == null) {
      throw ArgumentError.notNull('diaryEntry.id');
    }

    var $diaryEntry = diaryEntry.copyWith(snapshotId: null);
    await session.db.updateRow<DiaryEntry>(
      $diaryEntry,
      columns: [DiaryEntry.t.snapshotId],
      transaction: transaction,
    );
  }

  /// Detaches the relation between this [DiaryEntry] and the [Clip] set in `clip`
  /// by setting the [DiaryEntry]'s foreign key `clipId` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> clip(
    _is.DatabaseSession session,
    DiaryEntry diaryEntry, {
    _is.Transaction? transaction,
  }) async {
    if (diaryEntry.id == null) {
      throw ArgumentError.notNull('diaryEntry.id');
    }

    var $diaryEntry = diaryEntry.copyWith(clipId: null);
    await session.db.updateRow<DiaryEntry>(
      $diaryEntry,
      columns: [DiaryEntry.t.clipId],
      transaction: transaction,
    );
  }
}
