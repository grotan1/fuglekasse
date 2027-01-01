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

/// A video clip of something that moved. The files are on disk, see PictureStore.
abstract class Clip implements _is.TableRow<int?>, _is.ProtocolSerialization {
  Clip._({
    this.id,
    required this.cameraId,
    this.camera,
    required this.startedAt,
    required this.seconds,
    required this.fileKey,
  });

  factory Clip({
    int? id,
    required int cameraId,
    _iobnbbbs.Camera? camera,
    required DateTime startedAt,
    required int seconds,
    required _is.UuidValue fileKey,
  }) = _ClipImpl;

  factory Clip.fromJson(Map<String, dynamic> jsonSerialization) {
    return Clip(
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
      seconds: jsonSerialization['seconds'] as int,
      fileKey: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['fileKey'],
      ),
    );
  }

  static final t = ClipTable();

  static const db = ClipRepository._();

  @override
  int? id;

  int cameraId;

  _iobnbbbs.Camera? camera;

  DateTime startedAt;

  int seconds;

  /// Name of the files, and used in the address of the clip.
  _is.UuidValue fileKey;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [Clip]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  Clip copyWith({
    int? id,
    int? cameraId,
    _iobnbbbs.Camera? camera = const _UndefinedClip$camera(),
    DateTime? startedAt,
    int? seconds,
    _is.UuidValue? fileKey,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Clip',
      if (id != null) 'id': id,
      'cameraId': cameraId,
      if (camera != null) 'camera': camera?.toJson(),
      'startedAt': startedAt.toJson(),
      'seconds': seconds,
      'fileKey': fileKey.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static ClipInclude include({_iobnbbbs.CameraInclude? camera}) {
    return ClipInclude._(camera: camera);
  }

  static ClipIncludeList includeList({
    _is.WhereExpressionBuilder<ClipTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ClipTable>? orderBy,
    _is.OrderByListBuilder<ClipTable>? orderByList,
    ClipInclude? include,
  }) {
    return ClipIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Clip.t),
      orderByList: orderByList?.call(Clip.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedClip$camera extends _is.UndefinedSentinel
    implements _iobnbbbs.Camera {
  const _UndefinedClip$camera();
}

class _ClipImpl extends Clip {
  _ClipImpl({
    int? id,
    required int cameraId,
    _iobnbbbs.Camera? camera,
    required DateTime startedAt,
    required int seconds,
    required _is.UuidValue fileKey,
  }) : super._(
         id: id,
         cameraId: cameraId,
         camera: camera,
         startedAt: startedAt,
         seconds: seconds,
         fileKey: fileKey,
       );

  /// Returns a shallow copy of this [Clip]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  Clip copyWith({
    Object? id = _Undefined,
    int? cameraId,
    _iobnbbbs.Camera? camera = const _UndefinedClip$camera(),
    DateTime? startedAt,
    int? seconds,
    _is.UuidValue? fileKey,
  }) {
    return Clip(
      id: id is int? ? id : this.id,
      cameraId: cameraId ?? this.cameraId,
      camera: camera is _is.UndefinedSentinel
          ? this.camera?.copyWith()
          : camera,
      startedAt: startedAt ?? this.startedAt,
      seconds: seconds ?? this.seconds,
      fileKey: fileKey ?? this.fileKey,
    );
  }
}

class ClipUpdateTable extends _is.UpdateTable<ClipTable> {
  ClipUpdateTable(super.table);

  _is.ColumnValue<int, int> cameraId(int value) => _is.ColumnValue(
    table.cameraId,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> startedAt(DateTime value) =>
      _is.ColumnValue(
        table.startedAt,
        value,
      );

  _is.ColumnValue<int, int> seconds(int value) => _is.ColumnValue(
    table.seconds,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> fileKey(_is.UuidValue value) =>
      _is.ColumnValue(
        table.fileKey,
        value,
      );
}

class ClipTable extends _is.Table<int?> {
  ClipTable({super.tableRelation}) : super(tableName: 'clip') {
    updateTable = ClipUpdateTable(this);
    cameraId = _is.ColumnInt(
      'cameraId',
      this,
    );
    startedAt = _is.ColumnDateTime(
      'startedAt',
      this,
    );
    seconds = _is.ColumnInt(
      'seconds',
      this,
    );
    fileKey = _is.ColumnUuid(
      'fileKey',
      this,
    );
  }

  late final ClipUpdateTable updateTable;

  late final _is.ColumnInt cameraId;

  _iobnbbbs.CameraTable? _camera;

  late final _is.ColumnDateTime startedAt;

  late final _is.ColumnInt seconds;

  /// Name of the files, and used in the address of the clip.
  late final _is.ColumnUuid fileKey;

  _iobnbbbs.CameraTable get camera {
    if (_camera != null) return _camera!;
    _camera = _is.createRelationTable(
      relationFieldName: 'camera',
      field: Clip.t.cameraId,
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
    seconds,
    fileKey,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'camera') {
      return camera;
    }
    return null;
  }
}

class ClipInclude extends _is.IncludeObject {
  ClipInclude._({_iobnbbbs.CameraInclude? camera}) {
    _camera = camera;
  }

  _iobnbbbs.CameraInclude? _camera;

  @override
  Map<String, _is.Include?> get includes => {'camera': _camera};

  @override
  _is.Table<int?> get table => Clip.t;
}

class ClipIncludeList extends _is.IncludeList {
  ClipIncludeList._({
    _is.WhereExpressionBuilder<ClipTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Clip.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => Clip.t;
}

class ClipRepository {
  const ClipRepository._();

  final attachRow = const ClipAttachRowRepository._();

  /// Returns a list of [Clip]s matching the given query parameters.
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
  Future<List<Clip>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ClipTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ClipTable>? orderBy,
    _is.OrderByListBuilder<ClipTable>? orderByList,
    _is.Transaction? transaction,
    ClipInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Clip>(
      where: where?.call(Clip.t),
      orderBy: orderBy?.call(Clip.t),
      orderByList: orderByList?.call(Clip.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Clip]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Clip.t`.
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
  _ida.Stream<List<Clip>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ClipTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ClipTable>? orderBy,
    _is.OrderByListBuilder<ClipTable>? orderByList,
    ClipInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Clip>(
      where: where?.call(Clip.t),
      orderBy: orderBy?.call(Clip.t),
      orderByList: orderByList?.call(Clip.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Clip] matching the given query parameters.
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
  Future<Clip?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ClipTable>? where,
    int? offset,
    _is.OrderByBuilder<ClipTable>? orderBy,
    _is.OrderByListBuilder<ClipTable>? orderByList,
    _is.Transaction? transaction,
    ClipInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Clip>(
      where: where?.call(Clip.t),
      orderBy: orderBy?.call(Clip.t),
      orderByList: orderByList?.call(Clip.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Clip] by its [id] or null if no such row exists.
  Future<Clip?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    ClipInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Clip>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Clip]s in the list and returns the inserted rows.
  ///
  /// The returned [Clip]s will have their `id` fields set.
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
  Future<List<Clip>> insert(
    _is.DatabaseSession session,
    List<Clip> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Clip>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Clip] and returns the inserted row.
  ///
  /// The returned [Clip] will have its `id` field set.
  Future<Clip> insertRow(
    _is.DatabaseSession session,
    Clip row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Clip>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Clip]s in the list and returns the resulting rows.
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
  /// The returned [Clip]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Clip>> upsert(
    _is.DatabaseSession session,
    List<Clip> rows, {
    required _is.ColumnSelections<ClipTable> conflictColumns,
    _is.ColumnSelections<ClipTable>? updateColumns,
    _is.WhereExpressionBuilder<ClipTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Clip>(
      rows,
      conflictColumns: conflictColumns(Clip.t),
      updateColumns: updateColumns?.call(Clip.t),
      updateWhere: updateWhere?.call(Clip.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Clip] and returns the resulting row.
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
  /// The returned [Clip] will have its `id` field set.
  Future<Clip?> upsertRow(
    _is.DatabaseSession session,
    Clip row, {
    required _is.ColumnSelections<ClipTable> conflictColumns,
    _is.ColumnSelections<ClipTable>? updateColumns,
    _is.WhereExpressionBuilder<ClipTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Clip>(
      row,
      conflictColumns: conflictColumns(Clip.t),
      updateColumns: updateColumns?.call(Clip.t),
      updateWhere: updateWhere?.call(Clip.t),
      transaction: transaction,
    );
  }

  /// Updates all [Clip]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Clip>> update(
    _is.DatabaseSession session,
    List<Clip> rows, {
    _is.ColumnSelections<ClipTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Clip>(
      rows,
      columns: columns?.call(Clip.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Clip]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Clip> updateRow(
    _is.DatabaseSession session,
    Clip row, {
    _is.ColumnSelections<ClipTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Clip>(
      row,
      columns: columns?.call(Clip.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Clip] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Clip?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<ClipUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Clip>(
      id,
      columnValues: columnValues(Clip.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Clip]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Clip>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<ClipUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<ClipTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ClipTable>? orderBy,
    _is.OrderByListBuilder<ClipTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Clip>(
      columnValues: columnValues(Clip.t.updateTable),
      where: where(Clip.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Clip.t),
      orderByList: orderByList?.call(Clip.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Clip]s in the list and returns the deleted rows.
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
  Future<List<Clip>> delete(
    _is.DatabaseSession session,
    List<Clip> rows, {
    _is.OrderByBuilder<ClipTable>? orderBy,
    _is.OrderByListBuilder<ClipTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Clip>(
      rows,
      orderBy: orderBy?.call(Clip.t),
      orderByList: orderByList?.call(Clip.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Clip].
  Future<Clip> deleteRow(
    _is.DatabaseSession session,
    Clip row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Clip>(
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
  Future<List<Clip>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ClipTable> where,
    _is.OrderByBuilder<ClipTable>? orderBy,
    _is.OrderByListBuilder<ClipTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Clip>(
      where: where(Clip.t),
      orderBy: orderBy?.call(Clip.t),
      orderByList: orderByList?.call(Clip.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ClipTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Clip>(
      where: where?.call(Clip.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Clip] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ClipTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Clip>(
      where: where(Clip.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class ClipAttachRowRepository {
  const ClipAttachRowRepository._();

  /// Creates a relation between the given [Clip] and [Camera]
  /// by setting the [Clip]'s foreign key `cameraId` to refer to the [Camera].
  Future<void> camera(
    _is.DatabaseSession session,
    Clip clip,
    _iobnbbbs.Camera camera, {
    _is.Transaction? transaction,
  }) async {
    if (clip.id == null) {
      throw ArgumentError.notNull('clip.id');
    }
    if (camera.id == null) {
      throw ArgumentError.notNull('camera.id');
    }

    var $clip = clip.copyWith(cameraId: camera.id);
    await session.db.updateRow<Clip>(
      $clip,
      columns: [Clip.t.cameraId],
      transaction: transaction,
    );
  }
}
