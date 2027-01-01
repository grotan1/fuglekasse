/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _ida;
import 'package:serverpod/serverpod.dart' as _is;

/// The login from the passwords `adminEmail` and `adminPassword` that was used
/// last. Shows whether it has been changed there since. There is only one row.
abstract class AdminLogin
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  AdminLogin._({
    this.id,
    required this.email,
    required this.passwordHash,
  });

  factory AdminLogin({
    int? id,
    required String email,
    required String passwordHash,
  }) = _AdminLoginImpl;

  factory AdminLogin.fromJson(Map<String, dynamic> jsonSerialization) {
    return AdminLogin(
      id: jsonSerialization['id'] as int?,
      email: jsonSerialization['email'] as String,
      passwordHash: jsonSerialization['passwordHash'] as String,
    );
  }

  static final t = AdminLoginTable();

  static const db = AdminLoginRepository._();

  @override
  int? id;

  String email;

  /// Not the password that the admin signs in with, if it is changed on the
  /// admin page.
  String passwordHash;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [AdminLogin]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  AdminLogin copyWith({
    int? id,
    String? email,
    String? passwordHash,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AdminLogin',
      if (id != null) 'id': id,
      'email': email,
      'passwordHash': passwordHash,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static AdminLoginInclude include() {
    return AdminLoginInclude._();
  }

  static AdminLoginIncludeList includeList({
    _is.WhereExpressionBuilder<AdminLoginTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AdminLoginTable>? orderBy,
    _is.OrderByListBuilder<AdminLoginTable>? orderByList,
    AdminLoginInclude? include,
  }) {
    return AdminLoginIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(AdminLogin.t),
      orderByList: orderByList?.call(AdminLogin.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AdminLoginImpl extends AdminLogin {
  _AdminLoginImpl({
    int? id,
    required String email,
    required String passwordHash,
  }) : super._(
         id: id,
         email: email,
         passwordHash: passwordHash,
       );

  /// Returns a shallow copy of this [AdminLogin]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  AdminLogin copyWith({
    Object? id = _Undefined,
    String? email,
    String? passwordHash,
  }) {
    return AdminLogin(
      id: id is int? ? id : this.id,
      email: email ?? this.email,
      passwordHash: passwordHash ?? this.passwordHash,
    );
  }
}

class AdminLoginUpdateTable extends _is.UpdateTable<AdminLoginTable> {
  AdminLoginUpdateTable(super.table);

  _is.ColumnValue<String, String> email(String value) => _is.ColumnValue(
    table.email,
    value,
  );

  _is.ColumnValue<String, String> passwordHash(String value) => _is.ColumnValue(
    table.passwordHash,
    value,
  );
}

class AdminLoginTable extends _is.Table<int?> {
  AdminLoginTable({super.tableRelation}) : super(tableName: 'admin_login') {
    updateTable = AdminLoginUpdateTable(this);
    email = _is.ColumnString(
      'email',
      this,
    );
    passwordHash = _is.ColumnString(
      'passwordHash',
      this,
    );
  }

  late final AdminLoginUpdateTable updateTable;

  late final _is.ColumnString email;

  /// Not the password that the admin signs in with, if it is changed on the
  /// admin page.
  late final _is.ColumnString passwordHash;

  @override
  List<_is.Column> get columns => [
    id,
    email,
    passwordHash,
  ];
}

class AdminLoginInclude extends _is.IncludeObject {
  AdminLoginInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => AdminLogin.t;
}

class AdminLoginIncludeList extends _is.IncludeList {
  AdminLoginIncludeList._({
    _is.WhereExpressionBuilder<AdminLoginTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(AdminLogin.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => AdminLogin.t;
}

class AdminLoginRepository {
  const AdminLoginRepository._();

  /// Returns a list of [AdminLogin]s matching the given query parameters.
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
  Future<List<AdminLogin>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AdminLoginTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AdminLoginTable>? orderBy,
    _is.OrderByListBuilder<AdminLoginTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<AdminLogin>(
      where: where?.call(AdminLogin.t),
      orderBy: orderBy?.call(AdminLogin.t),
      orderByList: orderByList?.call(AdminLogin.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [AdminLogin]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `AdminLogin.t`.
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
  _ida.Stream<List<AdminLogin>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AdminLoginTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AdminLoginTable>? orderBy,
    _is.OrderByListBuilder<AdminLoginTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<AdminLogin>(
      where: where?.call(AdminLogin.t),
      orderBy: orderBy?.call(AdminLogin.t),
      orderByList: orderByList?.call(AdminLogin.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [AdminLogin] matching the given query parameters.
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
  Future<AdminLogin?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AdminLoginTable>? where,
    int? offset,
    _is.OrderByBuilder<AdminLoginTable>? orderBy,
    _is.OrderByListBuilder<AdminLoginTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<AdminLogin>(
      where: where?.call(AdminLogin.t),
      orderBy: orderBy?.call(AdminLogin.t),
      orderByList: orderByList?.call(AdminLogin.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [AdminLogin] by its [id] or null if no such row exists.
  Future<AdminLogin?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<AdminLogin>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [AdminLogin]s in the list and returns the inserted rows.
  ///
  /// The returned [AdminLogin]s will have their `id` fields set.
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
  Future<List<AdminLogin>> insert(
    _is.DatabaseSession session,
    List<AdminLogin> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<AdminLogin>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [AdminLogin] and returns the inserted row.
  ///
  /// The returned [AdminLogin] will have its `id` field set.
  Future<AdminLogin> insertRow(
    _is.DatabaseSession session,
    AdminLogin row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<AdminLogin>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [AdminLogin]s in the list and returns the resulting rows.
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
  /// The returned [AdminLogin]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AdminLogin>> upsert(
    _is.DatabaseSession session,
    List<AdminLogin> rows, {
    required _is.ColumnSelections<AdminLoginTable> conflictColumns,
    _is.ColumnSelections<AdminLoginTable>? updateColumns,
    _is.WhereExpressionBuilder<AdminLoginTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<AdminLogin>(
      rows,
      conflictColumns: conflictColumns(AdminLogin.t),
      updateColumns: updateColumns?.call(AdminLogin.t),
      updateWhere: updateWhere?.call(AdminLogin.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [AdminLogin] and returns the resulting row.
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
  /// The returned [AdminLogin] will have its `id` field set.
  Future<AdminLogin?> upsertRow(
    _is.DatabaseSession session,
    AdminLogin row, {
    required _is.ColumnSelections<AdminLoginTable> conflictColumns,
    _is.ColumnSelections<AdminLoginTable>? updateColumns,
    _is.WhereExpressionBuilder<AdminLoginTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<AdminLogin>(
      row,
      conflictColumns: conflictColumns(AdminLogin.t),
      updateColumns: updateColumns?.call(AdminLogin.t),
      updateWhere: updateWhere?.call(AdminLogin.t),
      transaction: transaction,
    );
  }

  /// Updates all [AdminLogin]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AdminLogin>> update(
    _is.DatabaseSession session,
    List<AdminLogin> rows, {
    _is.ColumnSelections<AdminLoginTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<AdminLogin>(
      rows,
      columns: columns?.call(AdminLogin.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [AdminLogin]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<AdminLogin> updateRow(
    _is.DatabaseSession session,
    AdminLogin row, {
    _is.ColumnSelections<AdminLoginTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<AdminLogin>(
      row,
      columns: columns?.call(AdminLogin.t),
      transaction: transaction,
    );
  }

  /// Updates a single [AdminLogin] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<AdminLogin?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<AdminLoginUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<AdminLogin>(
      id,
      columnValues: columnValues(AdminLogin.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [AdminLogin]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AdminLogin>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<AdminLoginUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<AdminLoginTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AdminLoginTable>? orderBy,
    _is.OrderByListBuilder<AdminLoginTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<AdminLogin>(
      columnValues: columnValues(AdminLogin.t.updateTable),
      where: where(AdminLogin.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(AdminLogin.t),
      orderByList: orderByList?.call(AdminLogin.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [AdminLogin]s in the list and returns the deleted rows.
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
  Future<List<AdminLogin>> delete(
    _is.DatabaseSession session,
    List<AdminLogin> rows, {
    _is.OrderByBuilder<AdminLoginTable>? orderBy,
    _is.OrderByListBuilder<AdminLoginTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<AdminLogin>(
      rows,
      orderBy: orderBy?.call(AdminLogin.t),
      orderByList: orderByList?.call(AdminLogin.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [AdminLogin].
  Future<AdminLogin> deleteRow(
    _is.DatabaseSession session,
    AdminLogin row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<AdminLogin>(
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
  Future<List<AdminLogin>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<AdminLoginTable> where,
    _is.OrderByBuilder<AdminLoginTable>? orderBy,
    _is.OrderByListBuilder<AdminLoginTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<AdminLogin>(
      where: where(AdminLogin.t),
      orderBy: orderBy?.call(AdminLogin.t),
      orderByList: orderByList?.call(AdminLogin.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AdminLoginTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<AdminLogin>(
      where: where?.call(AdminLogin.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [AdminLogin] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<AdminLoginTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<AdminLogin>(
      where: where(AdminLogin.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
