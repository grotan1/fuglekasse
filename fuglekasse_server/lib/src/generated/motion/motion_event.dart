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

/// A period with movement in front of a camera.
abstract class MotionEvent
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  MotionEvent._({
    this.id,
    required this.cameraId,
    this.camera,
    required this.startedAt,
    this.endedAt,
    required this.peakChange,
  });

  factory MotionEvent({
    int? id,
    required int cameraId,
    _iobnbbbs.Camera? camera,
    required DateTime startedAt,
    DateTime? endedAt,
    required double peakChange,
  }) = _MotionEventImpl;

  factory MotionEvent.fromJson(Map<String, dynamic> jsonSerialization) {
    return MotionEvent(
      id: jsonSerialization['id'] as int?,
      cameraId: jsonSerialization['cameraId'] as int,
      camera: jsonSerialization['camera'] == null
          ? null
          : _iydbflsq.Protocol().deserialize<_iobnbbbs.Camera>(
              jsonSerialization['camera'],
            ),
      startedAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['startedAt'],
      ),
      endedAt: jsonSerialization['endedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['endedAt']),
      peakChange: (jsonSerialization['peakChange'] as num).toDouble(),
    );
  }

  static final t = MotionEventTable();

  static const db = MotionEventRepository._();

  @override
  int? id;

  int cameraId;

  _iobnbbbs.Camera? camera;

  DateTime startedAt;

  /// The last movement. Null while it is still going on.
  DateTime? endedAt;

  /// The largest share of the picture that changed at once, in percent.
  double peakChange;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [MotionEvent]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  MotionEvent copyWith({
    int? id,
    int? cameraId,
    _iobnbbbs.Camera? camera = const _UndefinedMotionEvent$camera(),
    DateTime? startedAt,
    DateTime? endedAt = const _is.$UndefinedDateTime(),
    double? peakChange,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MotionEvent',
      if (id != null) 'id': id,
      'cameraId': cameraId,
      if (camera != null) 'camera': camera?.toJson(),
      'startedAt': startedAt.toJson(),
      if (endedAt != null) 'endedAt': endedAt?.toJson(),
      'peakChange': peakChange,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static MotionEventInclude include({_iobnbbbs.CameraInclude? camera}) {
    return MotionEventInclude._(camera: camera);
  }

  static MotionEventIncludeList includeList({
    _is.WhereExpressionBuilder<MotionEventTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<MotionEventTable>? orderBy,
    _is.OrderByListBuilder<MotionEventTable>? orderByList,
    MotionEventInclude? include,
  }) {
    return MotionEventIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(MotionEvent.t),
      orderByList: orderByList?.call(MotionEvent.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedMotionEvent$camera extends _is.UndefinedSentinel
    implements _iobnbbbs.Camera {
  const _UndefinedMotionEvent$camera();
}

class _MotionEventImpl extends MotionEvent {
  _MotionEventImpl({
    int? id,
    required int cameraId,
    _iobnbbbs.Camera? camera,
    required DateTime startedAt,
    DateTime? endedAt,
    required double peakChange,
  }) : super._(
         id: id,
         cameraId: cameraId,
         camera: camera,
         startedAt: startedAt,
         endedAt: endedAt,
         peakChange: peakChange,
       );

  /// Returns a shallow copy of this [MotionEvent]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  MotionEvent copyWith({
    Object? id = _Undefined,
    int? cameraId,
    _iobnbbbs.Camera? camera = const _UndefinedMotionEvent$camera(),
    DateTime? startedAt,
    DateTime? endedAt = const _is.$UndefinedDateTime(),
    double? peakChange,
  }) {
    return MotionEvent(
      id: id is int? ? id : this.id,
      cameraId: cameraId ?? this.cameraId,
      camera: camera is _is.UndefinedSentinel
          ? this.camera?.copyWith()
          : camera,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt is _is.UndefinedSentinel ? this.endedAt : endedAt,
      peakChange: peakChange ?? this.peakChange,
    );
  }
}

class MotionEventUpdateTable extends _is.UpdateTable<MotionEventTable> {
  MotionEventUpdateTable(super.table);

  _is.ColumnValue<int, int> cameraId(int value) => _is.ColumnValue(
    table.cameraId,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> startedAt(DateTime value) =>
      _is.ColumnValue(
        table.startedAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> endedAt(DateTime? value) =>
      _is.ColumnValue(
        table.endedAt,
        value,
      );

  _is.ColumnValue<double, double> peakChange(double value) => _is.ColumnValue(
    table.peakChange,
    value,
  );
}

class MotionEventTable extends _is.Table<int?> {
  MotionEventTable({super.tableRelation}) : super(tableName: 'motion_event') {
    updateTable = MotionEventUpdateTable(this);
    cameraId = _is.ColumnInt(
      'cameraId',
      this,
    );
    startedAt = _is.ColumnDateTime(
      'startedAt',
      this,
    );
    endedAt = _is.ColumnDateTime(
      'endedAt',
      this,
    );
    peakChange = _is.ColumnDouble(
      'peakChange',
      this,
    );
  }

  late final MotionEventUpdateTable updateTable;

  late final _is.ColumnInt cameraId;

  _iobnbbbs.CameraTable? _camera;

  late final _is.ColumnDateTime startedAt;

  /// The last movement. Null while it is still going on.
  late final _is.ColumnDateTime endedAt;

  /// The largest share of the picture that changed at once, in percent.
  late final _is.ColumnDouble peakChange;

  _iobnbbbs.CameraTable get camera {
    if (_camera != null) return _camera!;
    _camera = _is.createRelationTable(
      relationFieldName: 'camera',
      field: MotionEvent.t.cameraId,
      foreignField: _iobnbbbs.Camera.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iobnbbbs.CameraTable(tableRelation: foreignTableRelation),
    );
    return _camera!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    cameraId,
    startedAt,
    endedAt,
    peakChange,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'camera') {
      return camera;
    }
    return null;
  }
}

class MotionEventInclude extends _is.IncludeObject {
  MotionEventInclude._({_iobnbbbs.CameraInclude? camera}) {
    _camera = camera;
  }

  _iobnbbbs.CameraInclude? _camera;

  @override
  Map<String, _is.Include?> get includes => {'camera': _camera};

  @override
  _is.Table<int?> get table => MotionEvent.t;
}

class MotionEventIncludeList extends _is.IncludeList {
  MotionEventIncludeList._({
    _is.WhereExpressionBuilder<MotionEventTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(MotionEvent.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => MotionEvent.t;
}

class MotionEventRepository {
  const MotionEventRepository._();

  final attachRow = const MotionEventAttachRowRepository._();

  /// Returns a list of [MotionEvent]s matching the given query parameters.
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
  Future<List<MotionEvent>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<MotionEventTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<MotionEventTable>? orderBy,
    _is.OrderByListBuilder<MotionEventTable>? orderByList,
    _is.Transaction? transaction,
    MotionEventInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<MotionEvent>(
      where: where?.call(MotionEvent.t),
      orderBy: orderBy?.call(MotionEvent.t),
      orderByList: orderByList?.call(MotionEvent.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [MotionEvent]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `MotionEvent.t`.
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
  _ida.Stream<List<MotionEvent>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<MotionEventTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<MotionEventTable>? orderBy,
    _is.OrderByListBuilder<MotionEventTable>? orderByList,
    MotionEventInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<MotionEvent>(
      where: where?.call(MotionEvent.t),
      orderBy: orderBy?.call(MotionEvent.t),
      orderByList: orderByList?.call(MotionEvent.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [MotionEvent] matching the given query parameters.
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
  Future<MotionEvent?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<MotionEventTable>? where,
    int? offset,
    _is.OrderByBuilder<MotionEventTable>? orderBy,
    _is.OrderByListBuilder<MotionEventTable>? orderByList,
    _is.Transaction? transaction,
    MotionEventInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<MotionEvent>(
      where: where?.call(MotionEvent.t),
      orderBy: orderBy?.call(MotionEvent.t),
      orderByList: orderByList?.call(MotionEvent.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [MotionEvent] by its [id] or null if no such row exists.
  Future<MotionEvent?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    MotionEventInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<MotionEvent>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [MotionEvent]s in the list and returns the inserted rows.
  ///
  /// The returned [MotionEvent]s will have their `id` fields set.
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
  Future<List<MotionEvent>> insert(
    _is.DatabaseSession session,
    List<MotionEvent> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<MotionEvent>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [MotionEvent] and returns the inserted row.
  ///
  /// The returned [MotionEvent] will have its `id` field set.
  Future<MotionEvent> insertRow(
    _is.DatabaseSession session,
    MotionEvent row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<MotionEvent>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [MotionEvent]s in the list and returns the resulting rows.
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
  /// The returned [MotionEvent]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MotionEvent>> upsert(
    _is.DatabaseSession session,
    List<MotionEvent> rows, {
    required _is.ColumnSelections<MotionEventTable> conflictColumns,
    _is.ColumnSelections<MotionEventTable>? updateColumns,
    _is.WhereExpressionBuilder<MotionEventTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<MotionEvent>(
      rows,
      conflictColumns: conflictColumns(MotionEvent.t),
      updateColumns: updateColumns?.call(MotionEvent.t),
      updateWhere: updateWhere?.call(MotionEvent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [MotionEvent] and returns the resulting row.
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
  /// The returned [MotionEvent] will have its `id` field set.
  Future<MotionEvent?> upsertRow(
    _is.DatabaseSession session,
    MotionEvent row, {
    required _is.ColumnSelections<MotionEventTable> conflictColumns,
    _is.ColumnSelections<MotionEventTable>? updateColumns,
    _is.WhereExpressionBuilder<MotionEventTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<MotionEvent>(
      row,
      conflictColumns: conflictColumns(MotionEvent.t),
      updateColumns: updateColumns?.call(MotionEvent.t),
      updateWhere: updateWhere?.call(MotionEvent.t),
      transaction: transaction,
    );
  }

  /// Updates all [MotionEvent]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MotionEvent>> update(
    _is.DatabaseSession session,
    List<MotionEvent> rows, {
    _is.ColumnSelections<MotionEventTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<MotionEvent>(
      rows,
      columns: columns?.call(MotionEvent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [MotionEvent]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<MotionEvent> updateRow(
    _is.DatabaseSession session,
    MotionEvent row, {
    _is.ColumnSelections<MotionEventTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<MotionEvent>(
      row,
      columns: columns?.call(MotionEvent.t),
      transaction: transaction,
    );
  }

  /// Updates a single [MotionEvent] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<MotionEvent?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<MotionEventUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<MotionEvent>(
      id,
      columnValues: columnValues(MotionEvent.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [MotionEvent]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MotionEvent>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<MotionEventUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<MotionEventTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<MotionEventTable>? orderBy,
    _is.OrderByListBuilder<MotionEventTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<MotionEvent>(
      columnValues: columnValues(MotionEvent.t.updateTable),
      where: where(MotionEvent.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(MotionEvent.t),
      orderByList: orderByList?.call(MotionEvent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [MotionEvent]s in the list and returns the deleted rows.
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
  Future<List<MotionEvent>> delete(
    _is.DatabaseSession session,
    List<MotionEvent> rows, {
    _is.OrderByBuilder<MotionEventTable>? orderBy,
    _is.OrderByListBuilder<MotionEventTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<MotionEvent>(
      rows,
      orderBy: orderBy?.call(MotionEvent.t),
      orderByList: orderByList?.call(MotionEvent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [MotionEvent].
  Future<MotionEvent> deleteRow(
    _is.DatabaseSession session,
    MotionEvent row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<MotionEvent>(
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
  Future<List<MotionEvent>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<MotionEventTable> where,
    _is.OrderByBuilder<MotionEventTable>? orderBy,
    _is.OrderByListBuilder<MotionEventTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<MotionEvent>(
      where: where(MotionEvent.t),
      orderBy: orderBy?.call(MotionEvent.t),
      orderByList: orderByList?.call(MotionEvent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<MotionEventTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<MotionEvent>(
      where: where?.call(MotionEvent.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [MotionEvent] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<MotionEventTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<MotionEvent>(
      where: where(MotionEvent.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class MotionEventAttachRowRepository {
  const MotionEventAttachRowRepository._();

  /// Creates a relation between the given [MotionEvent] and [Camera]
  /// by setting the [MotionEvent]'s foreign key `cameraId` to refer to the [Camera].
  Future<void> camera(
    _is.DatabaseSession session,
    MotionEvent motionEvent,
    _iobnbbbs.Camera camera, {
    _is.Transaction? transaction,
  }) async {
    if (motionEvent.id == null) {
      throw ArgumentError.notNull('motionEvent.id');
    }
    if (camera.id == null) {
      throw ArgumentError.notNull('camera.id');
    }

    var $motionEvent = motionEvent.copyWith(cameraId: camera.id);
    await session.db.updateRow<MotionEvent>(
      $motionEvent,
      columns: [MotionEvent.t.cameraId],
      transaction: transaction,
    );
  }
}
