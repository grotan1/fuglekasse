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

/// A camera in a bird box. Never sent to clients.
abstract class Camera implements _is.TableRow<int?>, _is.ProtocolSerialization {
  Camera._({
    this.id,
    required this.birdhouseId,
    this.birdhouse,
    required this.name,
    bool? enabled,
    required this.streamPath,
    required this.sourceUrl,
    this.smallSourceUrl,
    this.sourceUsername,
    this.sourcePassword,
    bool? soundEnabled,
    bool? online,
    this.lastSeenAt,
    bool? motionEnabled,
    double? motionLimit,
  }) : enabled = enabled ?? true,
       soundEnabled = soundEnabled ?? false,
       online = online ?? false,
       motionEnabled = motionEnabled ?? true,
       motionLimit = motionLimit ?? 0.5;

  factory Camera({
    int? id,
    required int birdhouseId,
    _ixysaedd.Birdhouse? birdhouse,
    required String name,
    bool? enabled,
    required String streamPath,
    required String sourceUrl,
    String? smallSourceUrl,
    String? sourceUsername,
    String? sourcePassword,
    bool? soundEnabled,
    bool? online,
    DateTime? lastSeenAt,
    bool? motionEnabled,
    double? motionLimit,
  }) = _CameraImpl;

  factory Camera.fromJson(Map<String, dynamic> jsonSerialization) {
    return Camera(
      id: jsonSerialization['id'] as int?,
      birdhouseId: jsonSerialization['birdhouseId'] as int,
      birdhouse: jsonSerialization['birdhouse'] == null
          ? null
          : _iydbflsq.Protocol().deserialize<_ixysaedd.Birdhouse>(
              jsonSerialization['birdhouse'],
            ),
      name: jsonSerialization['name'] as String,
      enabled: jsonSerialization['enabled'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['enabled']),
      streamPath: jsonSerialization['streamPath'] as String,
      sourceUrl: jsonSerialization['sourceUrl'] as String,
      smallSourceUrl: jsonSerialization['smallSourceUrl'] as String?,
      sourceUsername: jsonSerialization['sourceUsername'] as String?,
      sourcePassword: jsonSerialization['sourcePassword'] as String?,
      soundEnabled: jsonSerialization['soundEnabled'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['soundEnabled']),
      online: jsonSerialization['online'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['online']),
      lastSeenAt: jsonSerialization['lastSeenAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['lastSeenAt']),
      motionEnabled: jsonSerialization['motionEnabled'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['motionEnabled']),
      motionLimit: (jsonSerialization['motionLimit'] as num?)?.toDouble(),
    );
  }

  static final t = CameraTable();

  static const db = CameraRepository._();

  @override
  int? id;

  int birdhouseId;

  _ixysaedd.Birdhouse? birdhouse;

  String name;

  bool enabled;

  /// The path of the stream in MediaMTX.
  String streamPath;

  /// The camera's own RTSP address, without username and password.
  String sourceUrl;

  /// The address of a smaller video from the same camera, used to look for
  /// movement. Without it, the large one is used for that too.
  String? smallSourceUrl;

  String? sourceUsername;

  /// Encrypted, see CameraPasswords.
  String? sourcePassword;

  /// Whether visitors can hear the camera. Otherwise the sound is left out.
  bool soundEnabled;

  /// Whether MediaMTX received video at the last check.
  bool online;

  DateTime? lastSeenAt;

  /// Whether to look for movement. The box decides what is saved then.
  bool motionEnabled;

  /// How much of the picture must change to count as movement, in percent.
  double motionLimit;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [Camera]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  Camera copyWith({
    int? id,
    int? birdhouseId,
    _ixysaedd.Birdhouse? birdhouse = const _UndefinedCamera$birdhouse(),
    String? name,
    bool? enabled,
    String? streamPath,
    String? sourceUrl,
    String? smallSourceUrl,
    String? sourceUsername,
    String? sourcePassword,
    bool? soundEnabled,
    bool? online,
    DateTime? lastSeenAt = const _is.$UndefinedDateTime(),
    bool? motionEnabled,
    double? motionLimit,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Camera',
      if (id != null) 'id': id,
      'birdhouseId': birdhouseId,
      if (birdhouse != null) 'birdhouse': birdhouse?.toJson(),
      'name': name,
      'enabled': enabled,
      'streamPath': streamPath,
      'sourceUrl': sourceUrl,
      if (smallSourceUrl != null) 'smallSourceUrl': smallSourceUrl,
      if (sourceUsername != null) 'sourceUsername': sourceUsername,
      if (sourcePassword != null) 'sourcePassword': sourcePassword,
      'soundEnabled': soundEnabled,
      'online': online,
      if (lastSeenAt != null) 'lastSeenAt': lastSeenAt?.toJson(),
      'motionEnabled': motionEnabled,
      'motionLimit': motionLimit,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static CameraInclude include({_ixysaedd.BirdhouseInclude? birdhouse}) {
    return CameraInclude._(birdhouse: birdhouse);
  }

  static CameraIncludeList includeList({
    _is.WhereExpressionBuilder<CameraTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CameraTable>? orderBy,
    _is.OrderByListBuilder<CameraTable>? orderByList,
    CameraInclude? include,
  }) {
    return CameraIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Camera.t),
      orderByList: orderByList?.call(Camera.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedCamera$birdhouse extends _is.UndefinedSentinel
    implements _ixysaedd.Birdhouse {
  const _UndefinedCamera$birdhouse();
}

class _CameraImpl extends Camera {
  _CameraImpl({
    int? id,
    required int birdhouseId,
    _ixysaedd.Birdhouse? birdhouse,
    required String name,
    bool? enabled,
    required String streamPath,
    required String sourceUrl,
    String? smallSourceUrl,
    String? sourceUsername,
    String? sourcePassword,
    bool? soundEnabled,
    bool? online,
    DateTime? lastSeenAt,
    bool? motionEnabled,
    double? motionLimit,
  }) : super._(
         id: id,
         birdhouseId: birdhouseId,
         birdhouse: birdhouse,
         name: name,
         enabled: enabled,
         streamPath: streamPath,
         sourceUrl: sourceUrl,
         smallSourceUrl: smallSourceUrl,
         sourceUsername: sourceUsername,
         sourcePassword: sourcePassword,
         soundEnabled: soundEnabled,
         online: online,
         lastSeenAt: lastSeenAt,
         motionEnabled: motionEnabled,
         motionLimit: motionLimit,
       );

  /// Returns a shallow copy of this [Camera]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  Camera copyWith({
    Object? id = _Undefined,
    int? birdhouseId,
    _ixysaedd.Birdhouse? birdhouse = const _UndefinedCamera$birdhouse(),
    String? name,
    bool? enabled,
    String? streamPath,
    String? sourceUrl,
    Object? smallSourceUrl = _Undefined,
    Object? sourceUsername = _Undefined,
    Object? sourcePassword = _Undefined,
    bool? soundEnabled,
    bool? online,
    DateTime? lastSeenAt = const _is.$UndefinedDateTime(),
    bool? motionEnabled,
    double? motionLimit,
  }) {
    return Camera(
      id: id is int? ? id : this.id,
      birdhouseId: birdhouseId ?? this.birdhouseId,
      birdhouse: birdhouse is _is.UndefinedSentinel
          ? this.birdhouse?.copyWith()
          : birdhouse,
      name: name ?? this.name,
      enabled: enabled ?? this.enabled,
      streamPath: streamPath ?? this.streamPath,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      smallSourceUrl: smallSourceUrl is String?
          ? smallSourceUrl
          : this.smallSourceUrl,
      sourceUsername: sourceUsername is String?
          ? sourceUsername
          : this.sourceUsername,
      sourcePassword: sourcePassword is String?
          ? sourcePassword
          : this.sourcePassword,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      online: online ?? this.online,
      lastSeenAt: lastSeenAt is _is.UndefinedSentinel
          ? this.lastSeenAt
          : lastSeenAt,
      motionEnabled: motionEnabled ?? this.motionEnabled,
      motionLimit: motionLimit ?? this.motionLimit,
    );
  }
}

class CameraUpdateTable extends _is.UpdateTable<CameraTable> {
  CameraUpdateTable(super.table);

  _is.ColumnValue<int, int> birdhouseId(int value) => _is.ColumnValue(
    table.birdhouseId,
    value,
  );

  _is.ColumnValue<String, String> name(String value) => _is.ColumnValue(
    table.name,
    value,
  );

  _is.ColumnValue<bool, bool> enabled(bool value) => _is.ColumnValue(
    table.enabled,
    value,
  );

  _is.ColumnValue<String, String> streamPath(String value) => _is.ColumnValue(
    table.streamPath,
    value,
  );

  _is.ColumnValue<String, String> sourceUrl(String value) => _is.ColumnValue(
    table.sourceUrl,
    value,
  );

  _is.ColumnValue<String, String> smallSourceUrl(String? value) =>
      _is.ColumnValue(
        table.smallSourceUrl,
        value,
      );

  _is.ColumnValue<String, String> sourceUsername(String? value) =>
      _is.ColumnValue(
        table.sourceUsername,
        value,
      );

  _is.ColumnValue<String, String> sourcePassword(String? value) =>
      _is.ColumnValue(
        table.sourcePassword,
        value,
      );

  _is.ColumnValue<bool, bool> soundEnabled(bool value) => _is.ColumnValue(
    table.soundEnabled,
    value,
  );

  _is.ColumnValue<bool, bool> online(bool value) => _is.ColumnValue(
    table.online,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> lastSeenAt(DateTime? value) =>
      _is.ColumnValue(
        table.lastSeenAt,
        value,
      );

  _is.ColumnValue<bool, bool> motionEnabled(bool value) => _is.ColumnValue(
    table.motionEnabled,
    value,
  );

  _is.ColumnValue<double, double> motionLimit(double value) => _is.ColumnValue(
    table.motionLimit,
    value,
  );
}

class CameraTable extends _is.Table<int?> {
  CameraTable({super.tableRelation}) : super(tableName: 'camera') {
    updateTable = CameraUpdateTable(this);
    birdhouseId = _is.ColumnInt(
      'birdhouseId',
      this,
    );
    name = _is.ColumnString(
      'name',
      this,
    );
    enabled = _is.ColumnBool(
      'enabled',
      this,
      hasDefault: true,
    );
    streamPath = _is.ColumnString(
      'streamPath',
      this,
    );
    sourceUrl = _is.ColumnString(
      'sourceUrl',
      this,
    );
    smallSourceUrl = _is.ColumnString(
      'smallSourceUrl',
      this,
    );
    sourceUsername = _is.ColumnString(
      'sourceUsername',
      this,
    );
    sourcePassword = _is.ColumnString(
      'sourcePassword',
      this,
    );
    soundEnabled = _is.ColumnBool(
      'soundEnabled',
      this,
      hasDefault: true,
    );
    online = _is.ColumnBool(
      'online',
      this,
      hasDefault: true,
    );
    lastSeenAt = _is.ColumnDateTime(
      'lastSeenAt',
      this,
    );
    motionEnabled = _is.ColumnBool(
      'motionEnabled',
      this,
      hasDefault: true,
    );
    motionLimit = _is.ColumnDouble(
      'motionLimit',
      this,
      hasDefault: true,
    );
  }

  late final CameraUpdateTable updateTable;

  late final _is.ColumnInt birdhouseId;

  _ixysaedd.BirdhouseTable? _birdhouse;

  late final _is.ColumnString name;

  late final _is.ColumnBool enabled;

  /// The path of the stream in MediaMTX.
  late final _is.ColumnString streamPath;

  /// The camera's own RTSP address, without username and password.
  late final _is.ColumnString sourceUrl;

  /// The address of a smaller video from the same camera, used to look for
  /// movement. Without it, the large one is used for that too.
  late final _is.ColumnString smallSourceUrl;

  late final _is.ColumnString sourceUsername;

  /// Encrypted, see CameraPasswords.
  late final _is.ColumnString sourcePassword;

  /// Whether visitors can hear the camera. Otherwise the sound is left out.
  late final _is.ColumnBool soundEnabled;

  /// Whether MediaMTX received video at the last check.
  late final _is.ColumnBool online;

  late final _is.ColumnDateTime lastSeenAt;

  /// Whether to look for movement. The box decides what is saved then.
  late final _is.ColumnBool motionEnabled;

  /// How much of the picture must change to count as movement, in percent.
  late final _is.ColumnDouble motionLimit;

  _ixysaedd.BirdhouseTable get birdhouse {
    if (_birdhouse != null) return _birdhouse!;
    _birdhouse = _is.createRelationTable(
      relationFieldName: 'birdhouse',
      field: Camera.t.birdhouseId,
      foreignField: _ixysaedd.Birdhouse.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _ixysaedd.BirdhouseTable(tableRelation: foreignTableRelation),
    );
    return _birdhouse!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    birdhouseId,
    name,
    enabled,
    streamPath,
    sourceUrl,
    smallSourceUrl,
    sourceUsername,
    sourcePassword,
    soundEnabled,
    online,
    lastSeenAt,
    motionEnabled,
    motionLimit,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'birdhouse') {
      return birdhouse;
    }
    return null;
  }
}

class CameraInclude extends _is.IncludeObject {
  CameraInclude._({_ixysaedd.BirdhouseInclude? birdhouse}) {
    _birdhouse = birdhouse;
  }

  _ixysaedd.BirdhouseInclude? _birdhouse;

  @override
  Map<String, _is.Include?> get includes => {'birdhouse': _birdhouse};

  @override
  _is.Table<int?> get table => Camera.t;
}

class CameraIncludeList extends _is.IncludeList {
  CameraIncludeList._({
    _is.WhereExpressionBuilder<CameraTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Camera.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => Camera.t;
}

class CameraRepository {
  const CameraRepository._();

  final attachRow = const CameraAttachRowRepository._();

  /// Returns a list of [Camera]s matching the given query parameters.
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
  Future<List<Camera>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CameraTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CameraTable>? orderBy,
    _is.OrderByListBuilder<CameraTable>? orderByList,
    _is.Transaction? transaction,
    CameraInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Camera>(
      where: where?.call(Camera.t),
      orderBy: orderBy?.call(Camera.t),
      orderByList: orderByList?.call(Camera.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Camera]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Camera.t`.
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
  _ida.Stream<List<Camera>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CameraTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CameraTable>? orderBy,
    _is.OrderByListBuilder<CameraTable>? orderByList,
    CameraInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Camera>(
      where: where?.call(Camera.t),
      orderBy: orderBy?.call(Camera.t),
      orderByList: orderByList?.call(Camera.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Camera] matching the given query parameters.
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
  Future<Camera?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CameraTable>? where,
    int? offset,
    _is.OrderByBuilder<CameraTable>? orderBy,
    _is.OrderByListBuilder<CameraTable>? orderByList,
    _is.Transaction? transaction,
    CameraInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Camera>(
      where: where?.call(Camera.t),
      orderBy: orderBy?.call(Camera.t),
      orderByList: orderByList?.call(Camera.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Camera] by its [id] or null if no such row exists.
  Future<Camera?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    CameraInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Camera>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Camera]s in the list and returns the inserted rows.
  ///
  /// The returned [Camera]s will have their `id` fields set.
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
  Future<List<Camera>> insert(
    _is.DatabaseSession session,
    List<Camera> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Camera>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Camera] and returns the inserted row.
  ///
  /// The returned [Camera] will have its `id` field set.
  Future<Camera> insertRow(
    _is.DatabaseSession session,
    Camera row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Camera>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Camera]s in the list and returns the resulting rows.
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
  /// The returned [Camera]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Camera>> upsert(
    _is.DatabaseSession session,
    List<Camera> rows, {
    required _is.ColumnSelections<CameraTable> conflictColumns,
    _is.ColumnSelections<CameraTable>? updateColumns,
    _is.WhereExpressionBuilder<CameraTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Camera>(
      rows,
      conflictColumns: conflictColumns(Camera.t),
      updateColumns: updateColumns?.call(Camera.t),
      updateWhere: updateWhere?.call(Camera.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Camera] and returns the resulting row.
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
  /// The returned [Camera] will have its `id` field set.
  Future<Camera?> upsertRow(
    _is.DatabaseSession session,
    Camera row, {
    required _is.ColumnSelections<CameraTable> conflictColumns,
    _is.ColumnSelections<CameraTable>? updateColumns,
    _is.WhereExpressionBuilder<CameraTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Camera>(
      row,
      conflictColumns: conflictColumns(Camera.t),
      updateColumns: updateColumns?.call(Camera.t),
      updateWhere: updateWhere?.call(Camera.t),
      transaction: transaction,
    );
  }

  /// Updates all [Camera]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Camera>> update(
    _is.DatabaseSession session,
    List<Camera> rows, {
    _is.ColumnSelections<CameraTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Camera>(
      rows,
      columns: columns?.call(Camera.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Camera]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Camera> updateRow(
    _is.DatabaseSession session,
    Camera row, {
    _is.ColumnSelections<CameraTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Camera>(
      row,
      columns: columns?.call(Camera.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Camera] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Camera?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<CameraUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Camera>(
      id,
      columnValues: columnValues(Camera.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Camera]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Camera>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<CameraUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<CameraTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CameraTable>? orderBy,
    _is.OrderByListBuilder<CameraTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Camera>(
      columnValues: columnValues(Camera.t.updateTable),
      where: where(Camera.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Camera.t),
      orderByList: orderByList?.call(Camera.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Camera]s in the list and returns the deleted rows.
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
  Future<List<Camera>> delete(
    _is.DatabaseSession session,
    List<Camera> rows, {
    _is.OrderByBuilder<CameraTable>? orderBy,
    _is.OrderByListBuilder<CameraTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Camera>(
      rows,
      orderBy: orderBy?.call(Camera.t),
      orderByList: orderByList?.call(Camera.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Camera].
  Future<Camera> deleteRow(
    _is.DatabaseSession session,
    Camera row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Camera>(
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
  Future<List<Camera>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<CameraTable> where,
    _is.OrderByBuilder<CameraTable>? orderBy,
    _is.OrderByListBuilder<CameraTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Camera>(
      where: where(Camera.t),
      orderBy: orderBy?.call(Camera.t),
      orderByList: orderByList?.call(Camera.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CameraTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Camera>(
      where: where?.call(Camera.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Camera] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<CameraTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Camera>(
      where: where(Camera.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class CameraAttachRowRepository {
  const CameraAttachRowRepository._();

  /// Creates a relation between the given [Camera] and [Birdhouse]
  /// by setting the [Camera]'s foreign key `birdhouseId` to refer to the [Birdhouse].
  Future<void> birdhouse(
    _is.DatabaseSession session,
    Camera camera,
    _ixysaedd.Birdhouse birdhouse, {
    _is.Transaction? transaction,
  }) async {
    if (camera.id == null) {
      throw ArgumentError.notNull('camera.id');
    }
    if (birdhouse.id == null) {
      throw ArgumentError.notNull('birdhouse.id');
    }

    var $camera = camera.copyWith(birdhouseId: birdhouse.id);
    await session.db.updateRow<Camera>(
      $camera,
      columns: [Camera.t.birdhouseId],
      transaction: transaction,
    );
  }
}
