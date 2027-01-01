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

/// A problem the admin has got an alert about, and that is not over yet. It is
/// stored so that a restart of the server does not send the alert again.
abstract class OpenAlert
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  OpenAlert._({
    this.id,
    this.cameraId,
    this.camera,
  });

  factory OpenAlert({
    int? id,
    int? cameraId,
    _iobnbbbs.Camera? camera,
  }) = _OpenAlertImpl;

  factory OpenAlert.fromJson(Map<String, dynamic> jsonSerialization) {
    return OpenAlert(
      id: jsonSerialization['id'] as int?,
      cameraId: jsonSerialization['cameraId'] as int?,
      camera: jsonSerialization['camera'] == null
          ? null
          : _iydbflsq.Protocol().deserialize<_iobnbbbs.Camera>(
              jsonSerialization['camera'],
            ),
    );
  }

  static final t = OpenAlertTable();

  static const db = OpenAlertRepository._();

  @override
  int? id;

  int? cameraId;

  /// The camera without video. Null when it is about the space on the disk.
  _iobnbbbs.Camera? camera;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [OpenAlert]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  OpenAlert copyWith({
    int? id,
    int? cameraId,
    _iobnbbbs.Camera? camera = const _UndefinedOpenAlert$camera(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'OpenAlert',
      if (id != null) 'id': id,
      if (cameraId != null) 'cameraId': cameraId,
      if (camera != null) 'camera': camera?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static OpenAlertInclude include({_iobnbbbs.CameraInclude? camera}) {
    return OpenAlertInclude._(camera: camera);
  }

  static OpenAlertIncludeList includeList({
    _is.WhereExpressionBuilder<OpenAlertTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<OpenAlertTable>? orderBy,
    _is.OrderByListBuilder<OpenAlertTable>? orderByList,
    OpenAlertInclude? include,
  }) {
    return OpenAlertIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(OpenAlert.t),
      orderByList: orderByList?.call(OpenAlert.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedOpenAlert$camera extends _is.UndefinedSentinel
    implements _iobnbbbs.Camera {
  const _UndefinedOpenAlert$camera();
}

class _OpenAlertImpl extends OpenAlert {
  _OpenAlertImpl({
    int? id,
    int? cameraId,
    _iobnbbbs.Camera? camera,
  }) : super._(
         id: id,
         cameraId: cameraId,
         camera: camera,
       );

  /// Returns a shallow copy of this [OpenAlert]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  OpenAlert copyWith({
    Object? id = _Undefined,
    Object? cameraId = _Undefined,
    _iobnbbbs.Camera? camera = const _UndefinedOpenAlert$camera(),
  }) {
    return OpenAlert(
      id: id is int? ? id : this.id,
      cameraId: cameraId is int? ? cameraId : this.cameraId,
      camera: camera is _is.UndefinedSentinel
          ? this.camera?.copyWith()
          : camera,
    );
  }
}

class OpenAlertUpdateTable extends _is.UpdateTable<OpenAlertTable> {
  OpenAlertUpdateTable(super.table);

  _is.ColumnValue<int, int> cameraId(int? value) => _is.ColumnValue(
    table.cameraId,
    value,
  );
}

class OpenAlertTable extends _is.Table<int?> {
  OpenAlertTable({super.tableRelation}) : super(tableName: 'open_alert') {
    updateTable = OpenAlertUpdateTable(this);
    cameraId = _is.ColumnInt(
      'cameraId',
      this,
    );
  }

  late final OpenAlertUpdateTable updateTable;

  late final _is.ColumnInt cameraId;

  /// The camera without video. Null when it is about the space on the disk.
  _iobnbbbs.CameraTable? _camera;

  _iobnbbbs.CameraTable get camera {
    if (_camera != null) return _camera!;
    _camera = _is.createRelationTable(
      relationFieldName: 'camera',
      field: OpenAlert.t.cameraId,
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
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'camera') {
      return camera;
    }
    return null;
  }
}

class OpenAlertInclude extends _is.IncludeObject {
  OpenAlertInclude._({_iobnbbbs.CameraInclude? camera}) {
    _camera = camera;
  }

  _iobnbbbs.CameraInclude? _camera;

  @override
  Map<String, _is.Include?> get includes => {'camera': _camera};

  @override
  _is.Table<int?> get table => OpenAlert.t;
}

class OpenAlertIncludeList extends _is.IncludeList {
  OpenAlertIncludeList._({
    _is.WhereExpressionBuilder<OpenAlertTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(OpenAlert.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => OpenAlert.t;
}

class OpenAlertRepository {
  const OpenAlertRepository._();

  final attachRow = const OpenAlertAttachRowRepository._();

  final detachRow = const OpenAlertDetachRowRepository._();

  /// Returns a list of [OpenAlert]s matching the given query parameters.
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
  Future<List<OpenAlert>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<OpenAlertTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<OpenAlertTable>? orderBy,
    _is.OrderByListBuilder<OpenAlertTable>? orderByList,
    _is.Transaction? transaction,
    OpenAlertInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<OpenAlert>(
      where: where?.call(OpenAlert.t),
      orderBy: orderBy?.call(OpenAlert.t),
      orderByList: orderByList?.call(OpenAlert.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [OpenAlert]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `OpenAlert.t`.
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
  _ida.Stream<List<OpenAlert>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<OpenAlertTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<OpenAlertTable>? orderBy,
    _is.OrderByListBuilder<OpenAlertTable>? orderByList,
    OpenAlertInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<OpenAlert>(
      where: where?.call(OpenAlert.t),
      orderBy: orderBy?.call(OpenAlert.t),
      orderByList: orderByList?.call(OpenAlert.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [OpenAlert] matching the given query parameters.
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
  Future<OpenAlert?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<OpenAlertTable>? where,
    int? offset,
    _is.OrderByBuilder<OpenAlertTable>? orderBy,
    _is.OrderByListBuilder<OpenAlertTable>? orderByList,
    _is.Transaction? transaction,
    OpenAlertInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<OpenAlert>(
      where: where?.call(OpenAlert.t),
      orderBy: orderBy?.call(OpenAlert.t),
      orderByList: orderByList?.call(OpenAlert.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [OpenAlert] by its [id] or null if no such row exists.
  Future<OpenAlert?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    OpenAlertInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<OpenAlert>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [OpenAlert]s in the list and returns the inserted rows.
  ///
  /// The returned [OpenAlert]s will have their `id` fields set.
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
  Future<List<OpenAlert>> insert(
    _is.DatabaseSession session,
    List<OpenAlert> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<OpenAlert>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [OpenAlert] and returns the inserted row.
  ///
  /// The returned [OpenAlert] will have its `id` field set.
  Future<OpenAlert> insertRow(
    _is.DatabaseSession session,
    OpenAlert row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<OpenAlert>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [OpenAlert]s in the list and returns the resulting rows.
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
  /// The returned [OpenAlert]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<OpenAlert>> upsert(
    _is.DatabaseSession session,
    List<OpenAlert> rows, {
    required _is.ColumnSelections<OpenAlertTable> conflictColumns,
    _is.ColumnSelections<OpenAlertTable>? updateColumns,
    _is.WhereExpressionBuilder<OpenAlertTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<OpenAlert>(
      rows,
      conflictColumns: conflictColumns(OpenAlert.t),
      updateColumns: updateColumns?.call(OpenAlert.t),
      updateWhere: updateWhere?.call(OpenAlert.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [OpenAlert] and returns the resulting row.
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
  /// The returned [OpenAlert] will have its `id` field set.
  Future<OpenAlert?> upsertRow(
    _is.DatabaseSession session,
    OpenAlert row, {
    required _is.ColumnSelections<OpenAlertTable> conflictColumns,
    _is.ColumnSelections<OpenAlertTable>? updateColumns,
    _is.WhereExpressionBuilder<OpenAlertTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<OpenAlert>(
      row,
      conflictColumns: conflictColumns(OpenAlert.t),
      updateColumns: updateColumns?.call(OpenAlert.t),
      updateWhere: updateWhere?.call(OpenAlert.t),
      transaction: transaction,
    );
  }

  /// Updates all [OpenAlert]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<OpenAlert>> update(
    _is.DatabaseSession session,
    List<OpenAlert> rows, {
    _is.ColumnSelections<OpenAlertTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<OpenAlert>(
      rows,
      columns: columns?.call(OpenAlert.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [OpenAlert]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<OpenAlert> updateRow(
    _is.DatabaseSession session,
    OpenAlert row, {
    _is.ColumnSelections<OpenAlertTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<OpenAlert>(
      row,
      columns: columns?.call(OpenAlert.t),
      transaction: transaction,
    );
  }

  /// Updates a single [OpenAlert] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<OpenAlert?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<OpenAlertUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<OpenAlert>(
      id,
      columnValues: columnValues(OpenAlert.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [OpenAlert]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<OpenAlert>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<OpenAlertUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<OpenAlertTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<OpenAlertTable>? orderBy,
    _is.OrderByListBuilder<OpenAlertTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<OpenAlert>(
      columnValues: columnValues(OpenAlert.t.updateTable),
      where: where(OpenAlert.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(OpenAlert.t),
      orderByList: orderByList?.call(OpenAlert.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [OpenAlert]s in the list and returns the deleted rows.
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
  Future<List<OpenAlert>> delete(
    _is.DatabaseSession session,
    List<OpenAlert> rows, {
    _is.OrderByBuilder<OpenAlertTable>? orderBy,
    _is.OrderByListBuilder<OpenAlertTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<OpenAlert>(
      rows,
      orderBy: orderBy?.call(OpenAlert.t),
      orderByList: orderByList?.call(OpenAlert.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [OpenAlert].
  Future<OpenAlert> deleteRow(
    _is.DatabaseSession session,
    OpenAlert row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<OpenAlert>(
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
  Future<List<OpenAlert>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<OpenAlertTable> where,
    _is.OrderByBuilder<OpenAlertTable>? orderBy,
    _is.OrderByListBuilder<OpenAlertTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<OpenAlert>(
      where: where(OpenAlert.t),
      orderBy: orderBy?.call(OpenAlert.t),
      orderByList: orderByList?.call(OpenAlert.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<OpenAlertTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<OpenAlert>(
      where: where?.call(OpenAlert.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [OpenAlert] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<OpenAlertTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<OpenAlert>(
      where: where(OpenAlert.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class OpenAlertAttachRowRepository {
  const OpenAlertAttachRowRepository._();

  /// Creates a relation between the given [OpenAlert] and [Camera]
  /// by setting the [OpenAlert]'s foreign key `cameraId` to refer to the [Camera].
  Future<void> camera(
    _is.DatabaseSession session,
    OpenAlert openAlert,
    _iobnbbbs.Camera camera, {
    _is.Transaction? transaction,
  }) async {
    if (openAlert.id == null) {
      throw ArgumentError.notNull('openAlert.id');
    }
    if (camera.id == null) {
      throw ArgumentError.notNull('camera.id');
    }

    var $openAlert = openAlert.copyWith(cameraId: camera.id);
    await session.db.updateRow<OpenAlert>(
      $openAlert,
      columns: [OpenAlert.t.cameraId],
      transaction: transaction,
    );
  }
}

class OpenAlertDetachRowRepository {
  const OpenAlertDetachRowRepository._();

  /// Detaches the relation between this [OpenAlert] and the [Camera] set in `camera`
  /// by setting the [OpenAlert]'s foreign key `cameraId` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> camera(
    _is.DatabaseSession session,
    OpenAlert openAlert, {
    _is.Transaction? transaction,
  }) async {
    if (openAlert.id == null) {
      throw ArgumentError.notNull('openAlert.id');
    }

    var $openAlert = openAlert.copyWith(cameraId: null);
    await session.db.updateRow<OpenAlert>(
      $openAlert,
      columns: [OpenAlert.t.cameraId],
      transaction: transaction,
    );
  }
}
