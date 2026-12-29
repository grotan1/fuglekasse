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
import '../birdhouses/camera.dart' as _iobnbbbs;
import '../motion/motion_event.dart' as _imh1a9g7;

/// A still picture from a camera. The files are on disk, see PictureStore.
abstract class Snapshot
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  Snapshot._({
    this.id,
    required this.cameraId,
    this.camera,
    required this.takenAt,
    required this.fileKey,
    this.motionEventId,
    this.motionEvent,
  });

  factory Snapshot({
    int? id,
    required int cameraId,
    _iobnbbbs.Camera? camera,
    required DateTime takenAt,
    required _is.UuidValue fileKey,
    int? motionEventId,
    _imh1a9g7.MotionEvent? motionEvent,
  }) = _SnapshotImpl;

  factory Snapshot.fromJson(Map<String, dynamic> jsonSerialization) {
    return Snapshot(
      id: jsonSerialization['id'] as int?,
      cameraId: jsonSerialization['cameraId'] as int,
      camera: jsonSerialization['camera'] == null
          ? null
          : _iydbflsq.Protocol().deserialize<_iobnbbbs.Camera>(
              jsonSerialization['camera'],
            ),
      takenAt: _is.DateTimeJsonExtension.fromJson(jsonSerialization['takenAt']),
      fileKey: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['fileKey'],
      ),
      motionEventId: jsonSerialization['motionEventId'] as int?,
      motionEvent: jsonSerialization['motionEvent'] == null
          ? null
          : _iydbflsq.Protocol().deserialize<_imh1a9g7.MotionEvent>(
              jsonSerialization['motionEvent'],
            ),
    );
  }

  static final t = SnapshotTable();

  static const db = SnapshotRepository._();

  @override
  int? id;

  int cameraId;

  _iobnbbbs.Camera? camera;

  DateTime takenAt;

  /// Name of the files, and used in the address of the picture.
  _is.UuidValue fileKey;

  int? motionEventId;

  /// Set when the picture was taken because something moved.
  _imh1a9g7.MotionEvent? motionEvent;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [Snapshot]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  Snapshot copyWith({
    int? id,
    int? cameraId,
    _iobnbbbs.Camera? camera = const _UndefinedSnapshot$camera(),
    DateTime? takenAt,
    _is.UuidValue? fileKey,
    int? motionEventId,
    _imh1a9g7.MotionEvent? motionEvent = const _UndefinedSnapshot$motionEvent(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Snapshot',
      if (id != null) 'id': id,
      'cameraId': cameraId,
      if (camera != null) 'camera': camera?.toJson(),
      'takenAt': takenAt.toJson(),
      'fileKey': fileKey.toJson(),
      if (motionEventId != null) 'motionEventId': motionEventId,
      if (motionEvent != null) 'motionEvent': motionEvent?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static SnapshotInclude include({
    _iobnbbbs.CameraInclude? camera,
    _imh1a9g7.MotionEventInclude? motionEvent,
  }) {
    return SnapshotInclude._(
      camera: camera,
      motionEvent: motionEvent,
    );
  }

  static SnapshotIncludeList includeList({
    _is.WhereExpressionBuilder<SnapshotTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SnapshotTable>? orderBy,
    _is.OrderByListBuilder<SnapshotTable>? orderByList,
    SnapshotInclude? include,
  }) {
    return SnapshotIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Snapshot.t),
      orderByList: orderByList?.call(Snapshot.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedSnapshot$camera extends _is.UndefinedSentinel
    implements _iobnbbbs.Camera {
  const _UndefinedSnapshot$camera();
}

class _UndefinedSnapshot$motionEvent extends _is.UndefinedSentinel
    implements _imh1a9g7.MotionEvent {
  const _UndefinedSnapshot$motionEvent();
}

class _SnapshotImpl extends Snapshot {
  _SnapshotImpl({
    int? id,
    required int cameraId,
    _iobnbbbs.Camera? camera,
    required DateTime takenAt,
    required _is.UuidValue fileKey,
    int? motionEventId,
    _imh1a9g7.MotionEvent? motionEvent,
  }) : super._(
         id: id,
         cameraId: cameraId,
         camera: camera,
         takenAt: takenAt,
         fileKey: fileKey,
         motionEventId: motionEventId,
         motionEvent: motionEvent,
       );

  /// Returns a shallow copy of this [Snapshot]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  Snapshot copyWith({
    Object? id = _Undefined,
    int? cameraId,
    _iobnbbbs.Camera? camera = const _UndefinedSnapshot$camera(),
    DateTime? takenAt,
    _is.UuidValue? fileKey,
    Object? motionEventId = _Undefined,
    _imh1a9g7.MotionEvent? motionEvent = const _UndefinedSnapshot$motionEvent(),
  }) {
    return Snapshot(
      id: id is int? ? id : this.id,
      cameraId: cameraId ?? this.cameraId,
      camera: camera is _is.UndefinedSentinel
          ? this.camera?.copyWith()
          : camera,
      takenAt: takenAt ?? this.takenAt,
      fileKey: fileKey ?? this.fileKey,
      motionEventId: motionEventId is int? ? motionEventId : this.motionEventId,
      motionEvent: motionEvent is _is.UndefinedSentinel
          ? this.motionEvent?.copyWith()
          : motionEvent,
    );
  }
}

class SnapshotUpdateTable extends _is.UpdateTable<SnapshotTable> {
  SnapshotUpdateTable(super.table);

  _is.ColumnValue<int, int> cameraId(int value) => _is.ColumnValue(
    table.cameraId,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> takenAt(DateTime value) =>
      _is.ColumnValue(
        table.takenAt,
        value,
      );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> fileKey(_is.UuidValue value) =>
      _is.ColumnValue(
        table.fileKey,
        value,
      );

  _is.ColumnValue<int, int> motionEventId(int? value) => _is.ColumnValue(
    table.motionEventId,
    value,
  );
}

class SnapshotTable extends _is.Table<int?> {
  SnapshotTable({super.tableRelation}) : super(tableName: 'snapshot') {
    updateTable = SnapshotUpdateTable(this);
    cameraId = _is.ColumnInt(
      'cameraId',
      this,
    );
    takenAt = _is.ColumnDateTime(
      'takenAt',
      this,
    );
    fileKey = _is.ColumnUuid(
      'fileKey',
      this,
    );
    motionEventId = _is.ColumnInt(
      'motionEventId',
      this,
    );
  }

  late final SnapshotUpdateTable updateTable;

  late final _is.ColumnInt cameraId;

  _iobnbbbs.CameraTable? _camera;

  late final _is.ColumnDateTime takenAt;

  /// Name of the files, and used in the address of the picture.
  late final _is.ColumnUuid fileKey;

  late final _is.ColumnInt motionEventId;

  /// Set when the picture was taken because something moved.
  _imh1a9g7.MotionEventTable? _motionEvent;

  _iobnbbbs.CameraTable get camera {
    if (_camera != null) return _camera!;
    _camera = _is.createRelationTable(
      relationFieldName: 'camera',
      field: Snapshot.t.cameraId,
      foreignField: _iobnbbbs.Camera.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iobnbbbs.CameraTable(tableRelation: foreignTableRelation),
    );
    return _camera!;
  }

  _imh1a9g7.MotionEventTable get motionEvent {
    if (_motionEvent != null) return _motionEvent!;
    _motionEvent = _is.createRelationTable(
      relationFieldName: 'motionEvent',
      field: Snapshot.t.motionEventId,
      foreignField: _imh1a9g7.MotionEvent.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _imh1a9g7.MotionEventTable(tableRelation: foreignTableRelation),
    );
    return _motionEvent!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    cameraId,
    takenAt,
    fileKey,
    motionEventId,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'camera') {
      return camera;
    }
    if (relationField == 'motionEvent') {
      return motionEvent;
    }
    return null;
  }
}

class SnapshotInclude extends _is.IncludeObject {
  SnapshotInclude._({
    _iobnbbbs.CameraInclude? camera,
    _imh1a9g7.MotionEventInclude? motionEvent,
  }) {
    _camera = camera;
    _motionEvent = motionEvent;
  }

  _iobnbbbs.CameraInclude? _camera;

  _imh1a9g7.MotionEventInclude? _motionEvent;

  @override
  Map<String, _is.Include?> get includes => {
    'camera': _camera,
    'motionEvent': _motionEvent,
  };

  @override
  _is.Table<int?> get table => Snapshot.t;
}

class SnapshotIncludeList extends _is.IncludeList {
  SnapshotIncludeList._({
    _is.WhereExpressionBuilder<SnapshotTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Snapshot.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => Snapshot.t;
}

class SnapshotRepository {
  const SnapshotRepository._();

  final attachRow = const SnapshotAttachRowRepository._();

  final detachRow = const SnapshotDetachRowRepository._();

  /// Returns a list of [Snapshot]s matching the given query parameters.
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
  Future<List<Snapshot>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SnapshotTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SnapshotTable>? orderBy,
    _is.OrderByListBuilder<SnapshotTable>? orderByList,
    _is.Transaction? transaction,
    SnapshotInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Snapshot>(
      where: where?.call(Snapshot.t),
      orderBy: orderBy?.call(Snapshot.t),
      orderByList: orderByList?.call(Snapshot.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Snapshot]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Snapshot.t`.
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
  _ida.Stream<List<Snapshot>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SnapshotTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SnapshotTable>? orderBy,
    _is.OrderByListBuilder<SnapshotTable>? orderByList,
    SnapshotInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Snapshot>(
      where: where?.call(Snapshot.t),
      orderBy: orderBy?.call(Snapshot.t),
      orderByList: orderByList?.call(Snapshot.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Snapshot] matching the given query parameters.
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
  Future<Snapshot?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SnapshotTable>? where,
    int? offset,
    _is.OrderByBuilder<SnapshotTable>? orderBy,
    _is.OrderByListBuilder<SnapshotTable>? orderByList,
    _is.Transaction? transaction,
    SnapshotInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Snapshot>(
      where: where?.call(Snapshot.t),
      orderBy: orderBy?.call(Snapshot.t),
      orderByList: orderByList?.call(Snapshot.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Snapshot] by its [id] or null if no such row exists.
  Future<Snapshot?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    SnapshotInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Snapshot>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Snapshot]s in the list and returns the inserted rows.
  ///
  /// The returned [Snapshot]s will have their `id` fields set.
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
  Future<List<Snapshot>> insert(
    _is.DatabaseSession session,
    List<Snapshot> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Snapshot>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Snapshot] and returns the inserted row.
  ///
  /// The returned [Snapshot] will have its `id` field set.
  Future<Snapshot> insertRow(
    _is.DatabaseSession session,
    Snapshot row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Snapshot>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Snapshot]s in the list and returns the resulting rows.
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
  /// The returned [Snapshot]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Snapshot>> upsert(
    _is.DatabaseSession session,
    List<Snapshot> rows, {
    required _is.ColumnSelections<SnapshotTable> conflictColumns,
    _is.ColumnSelections<SnapshotTable>? updateColumns,
    _is.WhereExpressionBuilder<SnapshotTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Snapshot>(
      rows,
      conflictColumns: conflictColumns(Snapshot.t),
      updateColumns: updateColumns?.call(Snapshot.t),
      updateWhere: updateWhere?.call(Snapshot.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Snapshot] and returns the resulting row.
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
  /// The returned [Snapshot] will have its `id` field set.
  Future<Snapshot?> upsertRow(
    _is.DatabaseSession session,
    Snapshot row, {
    required _is.ColumnSelections<SnapshotTable> conflictColumns,
    _is.ColumnSelections<SnapshotTable>? updateColumns,
    _is.WhereExpressionBuilder<SnapshotTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Snapshot>(
      row,
      conflictColumns: conflictColumns(Snapshot.t),
      updateColumns: updateColumns?.call(Snapshot.t),
      updateWhere: updateWhere?.call(Snapshot.t),
      transaction: transaction,
    );
  }

  /// Updates all [Snapshot]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Snapshot>> update(
    _is.DatabaseSession session,
    List<Snapshot> rows, {
    _is.ColumnSelections<SnapshotTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Snapshot>(
      rows,
      columns: columns?.call(Snapshot.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Snapshot]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Snapshot> updateRow(
    _is.DatabaseSession session,
    Snapshot row, {
    _is.ColumnSelections<SnapshotTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Snapshot>(
      row,
      columns: columns?.call(Snapshot.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Snapshot] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Snapshot?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<SnapshotUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Snapshot>(
      id,
      columnValues: columnValues(Snapshot.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Snapshot]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Snapshot>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<SnapshotUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<SnapshotTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SnapshotTable>? orderBy,
    _is.OrderByListBuilder<SnapshotTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Snapshot>(
      columnValues: columnValues(Snapshot.t.updateTable),
      where: where(Snapshot.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Snapshot.t),
      orderByList: orderByList?.call(Snapshot.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Snapshot]s in the list and returns the deleted rows.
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
  Future<List<Snapshot>> delete(
    _is.DatabaseSession session,
    List<Snapshot> rows, {
    _is.OrderByBuilder<SnapshotTable>? orderBy,
    _is.OrderByListBuilder<SnapshotTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Snapshot>(
      rows,
      orderBy: orderBy?.call(Snapshot.t),
      orderByList: orderByList?.call(Snapshot.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Snapshot].
  Future<Snapshot> deleteRow(
    _is.DatabaseSession session,
    Snapshot row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Snapshot>(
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
  Future<List<Snapshot>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<SnapshotTable> where,
    _is.OrderByBuilder<SnapshotTable>? orderBy,
    _is.OrderByListBuilder<SnapshotTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Snapshot>(
      where: where(Snapshot.t),
      orderBy: orderBy?.call(Snapshot.t),
      orderByList: orderByList?.call(Snapshot.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SnapshotTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Snapshot>(
      where: where?.call(Snapshot.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Snapshot] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<SnapshotTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Snapshot>(
      where: where(Snapshot.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class SnapshotAttachRowRepository {
  const SnapshotAttachRowRepository._();

  /// Creates a relation between the given [Snapshot] and [Camera]
  /// by setting the [Snapshot]'s foreign key `cameraId` to refer to the [Camera].
  Future<void> camera(
    _is.DatabaseSession session,
    Snapshot snapshot,
    _iobnbbbs.Camera camera, {
    _is.Transaction? transaction,
  }) async {
    if (snapshot.id == null) {
      throw ArgumentError.notNull('snapshot.id');
    }
    if (camera.id == null) {
      throw ArgumentError.notNull('camera.id');
    }

    var $snapshot = snapshot.copyWith(cameraId: camera.id);
    await session.db.updateRow<Snapshot>(
      $snapshot,
      columns: [Snapshot.t.cameraId],
      transaction: transaction,
    );
  }

  /// Creates a relation between the given [Snapshot] and [MotionEvent]
  /// by setting the [Snapshot]'s foreign key `motionEventId` to refer to the [MotionEvent].
  Future<void> motionEvent(
    _is.DatabaseSession session,
    Snapshot snapshot,
    _imh1a9g7.MotionEvent motionEvent, {
    _is.Transaction? transaction,
  }) async {
    if (snapshot.id == null) {
      throw ArgumentError.notNull('snapshot.id');
    }
    if (motionEvent.id == null) {
      throw ArgumentError.notNull('motionEvent.id');
    }

    var $snapshot = snapshot.copyWith(motionEventId: motionEvent.id);
    await session.db.updateRow<Snapshot>(
      $snapshot,
      columns: [Snapshot.t.motionEventId],
      transaction: transaction,
    );
  }
}

class SnapshotDetachRowRepository {
  const SnapshotDetachRowRepository._();

  /// Detaches the relation between this [Snapshot] and the [MotionEvent] set in `motionEvent`
  /// by setting the [Snapshot]'s foreign key `motionEventId` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> motionEvent(
    _is.DatabaseSession session,
    Snapshot snapshot, {
    _is.Transaction? transaction,
  }) async {
    if (snapshot.id == null) {
      throw ArgumentError.notNull('snapshot.id');
    }

    var $snapshot = snapshot.copyWith(motionEventId: null);
    await session.db.updateRow<Snapshot>(
      $snapshot,
      columns: [Snapshot.t.motionEventId],
      transaction: transaction,
    );
  }
}
