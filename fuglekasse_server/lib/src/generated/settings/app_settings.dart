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
import '../alerts/alert_language.dart' as _i64araq6;
import '../alerts/mail_security.dart' as _igo1cnot;

/// What the admin can change while the server runs. There is only one row.
abstract class AppSettings
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  AppSettings._({
    this.id,
    int? pictureIntervalMinutes,
    int? motionPictureSeconds,
    int? keepAllDays,
    this.keepHourlyDays,
    this.pictureFolder,
    this.alertEmail,
    this.alertSender,
    this.smtpHost,
    int? smtpPort,
    _igo1cnot.MailSecurity? smtpSecurity,
    this.smtpUsername,
    this.smtpPassword,
    _i64araq6.AlertLanguage? alertLanguage,
    int? diskAlertGigabytes,
    this.movingPicturesFrom,
  }) : pictureIntervalMinutes = pictureIntervalMinutes ?? 5,
       motionPictureSeconds = motionPictureSeconds ?? 60,
       keepAllDays = keepAllDays ?? 14,
       smtpPort = smtpPort ?? 587,
       smtpSecurity = smtpSecurity ?? _igo1cnot.MailSecurity.startTls,
       alertLanguage = alertLanguage ?? _i64araq6.AlertLanguage.en,
       diskAlertGigabytes = diskAlertGigabytes ?? 5;

  factory AppSettings({
    int? id,
    int? pictureIntervalMinutes,
    int? motionPictureSeconds,
    int? keepAllDays,
    int? keepHourlyDays,
    String? pictureFolder,
    String? alertEmail,
    String? alertSender,
    String? smtpHost,
    int? smtpPort,
    _igo1cnot.MailSecurity? smtpSecurity,
    String? smtpUsername,
    String? smtpPassword,
    _i64araq6.AlertLanguage? alertLanguage,
    int? diskAlertGigabytes,
    String? movingPicturesFrom,
  }) = _AppSettingsImpl;

  factory AppSettings.fromJson(Map<String, dynamic> jsonSerialization) {
    return AppSettings(
      id: jsonSerialization['id'] as int?,
      pictureIntervalMinutes:
          jsonSerialization['pictureIntervalMinutes'] as int?,
      motionPictureSeconds: jsonSerialization['motionPictureSeconds'] as int?,
      keepAllDays: jsonSerialization['keepAllDays'] as int?,
      keepHourlyDays: jsonSerialization['keepHourlyDays'] as int?,
      pictureFolder: jsonSerialization['pictureFolder'] as String?,
      alertEmail: jsonSerialization['alertEmail'] as String?,
      alertSender: jsonSerialization['alertSender'] as String?,
      smtpHost: jsonSerialization['smtpHost'] as String?,
      smtpPort: jsonSerialization['smtpPort'] as int?,
      smtpSecurity: jsonSerialization['smtpSecurity'] == null
          ? null
          : _igo1cnot.MailSecurity.fromJson(
              (jsonSerialization['smtpSecurity'] as String),
            ),
      smtpUsername: jsonSerialization['smtpUsername'] as String?,
      smtpPassword: jsonSerialization['smtpPassword'] as String?,
      alertLanguage: jsonSerialization['alertLanguage'] == null
          ? null
          : _i64araq6.AlertLanguage.fromJson(
              (jsonSerialization['alertLanguage'] as String),
            ),
      diskAlertGigabytes: jsonSerialization['diskAlertGigabytes'] as int?,
      movingPicturesFrom: jsonSerialization['movingPicturesFrom'] as String?,
    );
  }

  static final t = AppSettingsTable();

  static const db = AppSettingsRepository._();

  @override
  int? id;

  /// Minutes between two pictures from the same camera. With 0, pictures are
  /// only taken when something moves.
  int pictureIntervalMinutes;

  /// The shortest time between two pictures of movement.
  int motionPictureSeconds;

  /// All pictures are kept for this many days.
  int keepAllDays;

  /// After that, one per hour is kept for this many days. Null is forever.
  int? keepHourlyDays;

  /// Where the pictures are stored, seen from the server. Null is the default.
  String? pictureFolder;

  /// Who gets alerts by email. Null is no alerts.
  String? alertEmail;

  /// Who they are from. Null is the username, if that is an email address, or
  /// else the one who gets them.
  String? alertSender;

  /// The mail server that sends them.
  String? smtpHost;

  int smtpPort;

  _igo1cnot.MailSecurity smtpSecurity;

  /// Null if the mail server needs no login.
  String? smtpUsername;

  /// Encrypted, see CameraPasswords.
  String? smtpPassword;

  _i64araq6.AlertLanguage alertLanguage;

  /// Sends an alert when the disk with the pictures has less space left.
  int diskAlertGigabytes;

  /// Set while pictures are being moved from the folder used before.
  String? movingPicturesFrom;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [AppSettings]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  AppSettings copyWith({
    int? id,
    int? pictureIntervalMinutes,
    int? motionPictureSeconds,
    int? keepAllDays,
    int? keepHourlyDays,
    String? pictureFolder,
    String? alertEmail,
    String? alertSender,
    String? smtpHost,
    int? smtpPort,
    _igo1cnot.MailSecurity? smtpSecurity,
    String? smtpUsername,
    String? smtpPassword,
    _i64araq6.AlertLanguage? alertLanguage,
    int? diskAlertGigabytes,
    String? movingPicturesFrom,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AppSettings',
      if (id != null) 'id': id,
      'pictureIntervalMinutes': pictureIntervalMinutes,
      'motionPictureSeconds': motionPictureSeconds,
      'keepAllDays': keepAllDays,
      if (keepHourlyDays != null) 'keepHourlyDays': keepHourlyDays,
      if (pictureFolder != null) 'pictureFolder': pictureFolder,
      if (alertEmail != null) 'alertEmail': alertEmail,
      if (alertSender != null) 'alertSender': alertSender,
      if (smtpHost != null) 'smtpHost': smtpHost,
      'smtpPort': smtpPort,
      'smtpSecurity': smtpSecurity.toJson(),
      if (smtpUsername != null) 'smtpUsername': smtpUsername,
      if (smtpPassword != null) 'smtpPassword': smtpPassword,
      'alertLanguage': alertLanguage.toJson(),
      'diskAlertGigabytes': diskAlertGigabytes,
      if (movingPicturesFrom != null) 'movingPicturesFrom': movingPicturesFrom,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AppSettings',
      if (id != null) 'id': id,
      'pictureIntervalMinutes': pictureIntervalMinutes,
      'motionPictureSeconds': motionPictureSeconds,
      'keepAllDays': keepAllDays,
      if (keepHourlyDays != null) 'keepHourlyDays': keepHourlyDays,
      if (pictureFolder != null) 'pictureFolder': pictureFolder,
      if (alertEmail != null) 'alertEmail': alertEmail,
      if (alertSender != null) 'alertSender': alertSender,
      if (smtpHost != null) 'smtpHost': smtpHost,
      'smtpPort': smtpPort,
      'smtpSecurity': smtpSecurity.toJson(),
      if (smtpUsername != null) 'smtpUsername': smtpUsername,
      'alertLanguage': alertLanguage.toJson(),
      'diskAlertGigabytes': diskAlertGigabytes,
    };
  }

  static AppSettingsInclude include() {
    return AppSettingsInclude._();
  }

  static AppSettingsIncludeList includeList({
    _is.WhereExpressionBuilder<AppSettingsTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AppSettingsTable>? orderBy,
    _is.OrderByListBuilder<AppSettingsTable>? orderByList,
    AppSettingsInclude? include,
  }) {
    return AppSettingsIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(AppSettings.t),
      orderByList: orderByList?.call(AppSettings.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AppSettingsImpl extends AppSettings {
  _AppSettingsImpl({
    int? id,
    int? pictureIntervalMinutes,
    int? motionPictureSeconds,
    int? keepAllDays,
    int? keepHourlyDays,
    String? pictureFolder,
    String? alertEmail,
    String? alertSender,
    String? smtpHost,
    int? smtpPort,
    _igo1cnot.MailSecurity? smtpSecurity,
    String? smtpUsername,
    String? smtpPassword,
    _i64araq6.AlertLanguage? alertLanguage,
    int? diskAlertGigabytes,
    String? movingPicturesFrom,
  }) : super._(
         id: id,
         pictureIntervalMinutes: pictureIntervalMinutes,
         motionPictureSeconds: motionPictureSeconds,
         keepAllDays: keepAllDays,
         keepHourlyDays: keepHourlyDays,
         pictureFolder: pictureFolder,
         alertEmail: alertEmail,
         alertSender: alertSender,
         smtpHost: smtpHost,
         smtpPort: smtpPort,
         smtpSecurity: smtpSecurity,
         smtpUsername: smtpUsername,
         smtpPassword: smtpPassword,
         alertLanguage: alertLanguage,
         diskAlertGigabytes: diskAlertGigabytes,
         movingPicturesFrom: movingPicturesFrom,
       );

  /// Returns a shallow copy of this [AppSettings]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  AppSettings copyWith({
    Object? id = _Undefined,
    int? pictureIntervalMinutes,
    int? motionPictureSeconds,
    int? keepAllDays,
    Object? keepHourlyDays = _Undefined,
    Object? pictureFolder = _Undefined,
    Object? alertEmail = _Undefined,
    Object? alertSender = _Undefined,
    Object? smtpHost = _Undefined,
    int? smtpPort,
    _igo1cnot.MailSecurity? smtpSecurity,
    Object? smtpUsername = _Undefined,
    Object? smtpPassword = _Undefined,
    _i64araq6.AlertLanguage? alertLanguage,
    int? diskAlertGigabytes,
    Object? movingPicturesFrom = _Undefined,
  }) {
    return AppSettings(
      id: id is int? ? id : this.id,
      pictureIntervalMinutes:
          pictureIntervalMinutes ?? this.pictureIntervalMinutes,
      motionPictureSeconds: motionPictureSeconds ?? this.motionPictureSeconds,
      keepAllDays: keepAllDays ?? this.keepAllDays,
      keepHourlyDays: keepHourlyDays is int?
          ? keepHourlyDays
          : this.keepHourlyDays,
      pictureFolder: pictureFolder is String?
          ? pictureFolder
          : this.pictureFolder,
      alertEmail: alertEmail is String? ? alertEmail : this.alertEmail,
      alertSender: alertSender is String? ? alertSender : this.alertSender,
      smtpHost: smtpHost is String? ? smtpHost : this.smtpHost,
      smtpPort: smtpPort ?? this.smtpPort,
      smtpSecurity: smtpSecurity ?? this.smtpSecurity,
      smtpUsername: smtpUsername is String? ? smtpUsername : this.smtpUsername,
      smtpPassword: smtpPassword is String? ? smtpPassword : this.smtpPassword,
      alertLanguage: alertLanguage ?? this.alertLanguage,
      diskAlertGigabytes: diskAlertGigabytes ?? this.diskAlertGigabytes,
      movingPicturesFrom: movingPicturesFrom is String?
          ? movingPicturesFrom
          : this.movingPicturesFrom,
    );
  }
}

class AppSettingsUpdateTable extends _is.UpdateTable<AppSettingsTable> {
  AppSettingsUpdateTable(super.table);

  _is.ColumnValue<int, int> pictureIntervalMinutes(int value) =>
      _is.ColumnValue(
        table.pictureIntervalMinutes,
        value,
      );

  _is.ColumnValue<int, int> motionPictureSeconds(int value) => _is.ColumnValue(
    table.motionPictureSeconds,
    value,
  );

  _is.ColumnValue<int, int> keepAllDays(int value) => _is.ColumnValue(
    table.keepAllDays,
    value,
  );

  _is.ColumnValue<int, int> keepHourlyDays(int? value) => _is.ColumnValue(
    table.keepHourlyDays,
    value,
  );

  _is.ColumnValue<String, String> pictureFolder(String? value) =>
      _is.ColumnValue(
        table.pictureFolder,
        value,
      );

  _is.ColumnValue<String, String> alertEmail(String? value) => _is.ColumnValue(
    table.alertEmail,
    value,
  );

  _is.ColumnValue<String, String> alertSender(String? value) => _is.ColumnValue(
    table.alertSender,
    value,
  );

  _is.ColumnValue<String, String> smtpHost(String? value) => _is.ColumnValue(
    table.smtpHost,
    value,
  );

  _is.ColumnValue<int, int> smtpPort(int value) => _is.ColumnValue(
    table.smtpPort,
    value,
  );

  _is.ColumnValue<_igo1cnot.MailSecurity, _igo1cnot.MailSecurity> smtpSecurity(
    _igo1cnot.MailSecurity value,
  ) => _is.ColumnValue(
    table.smtpSecurity,
    value,
  );

  _is.ColumnValue<String, String> smtpUsername(String? value) =>
      _is.ColumnValue(
        table.smtpUsername,
        value,
      );

  _is.ColumnValue<String, String> smtpPassword(String? value) =>
      _is.ColumnValue(
        table.smtpPassword,
        value,
      );

  _is.ColumnValue<_i64araq6.AlertLanguage, _i64araq6.AlertLanguage>
  alertLanguage(_i64araq6.AlertLanguage value) => _is.ColumnValue(
    table.alertLanguage,
    value,
  );

  _is.ColumnValue<int, int> diskAlertGigabytes(int value) => _is.ColumnValue(
    table.diskAlertGigabytes,
    value,
  );

  _is.ColumnValue<String, String> movingPicturesFrom(String? value) =>
      _is.ColumnValue(
        table.movingPicturesFrom,
        value,
      );
}

class AppSettingsTable extends _is.Table<int?> {
  AppSettingsTable({super.tableRelation}) : super(tableName: 'app_settings') {
    updateTable = AppSettingsUpdateTable(this);
    pictureIntervalMinutes = _is.ColumnInt(
      'pictureIntervalMinutes',
      this,
      hasDefault: true,
    );
    motionPictureSeconds = _is.ColumnInt(
      'motionPictureSeconds',
      this,
      hasDefault: true,
    );
    keepAllDays = _is.ColumnInt(
      'keepAllDays',
      this,
      hasDefault: true,
    );
    keepHourlyDays = _is.ColumnInt(
      'keepHourlyDays',
      this,
    );
    pictureFolder = _is.ColumnString(
      'pictureFolder',
      this,
    );
    alertEmail = _is.ColumnString(
      'alertEmail',
      this,
    );
    alertSender = _is.ColumnString(
      'alertSender',
      this,
    );
    smtpHost = _is.ColumnString(
      'smtpHost',
      this,
    );
    smtpPort = _is.ColumnInt(
      'smtpPort',
      this,
      hasDefault: true,
    );
    smtpSecurity = _is.ColumnEnum(
      'smtpSecurity',
      this,
      _is.EnumSerialization.byName,
      hasDefault: true,
    );
    smtpUsername = _is.ColumnString(
      'smtpUsername',
      this,
    );
    smtpPassword = _is.ColumnString(
      'smtpPassword',
      this,
    );
    alertLanguage = _is.ColumnEnum(
      'alertLanguage',
      this,
      _is.EnumSerialization.byName,
      hasDefault: true,
    );
    diskAlertGigabytes = _is.ColumnInt(
      'diskAlertGigabytes',
      this,
      hasDefault: true,
    );
    movingPicturesFrom = _is.ColumnString(
      'movingPicturesFrom',
      this,
    );
  }

  late final AppSettingsUpdateTable updateTable;

  /// Minutes between two pictures from the same camera. With 0, pictures are
  /// only taken when something moves.
  late final _is.ColumnInt pictureIntervalMinutes;

  /// The shortest time between two pictures of movement.
  late final _is.ColumnInt motionPictureSeconds;

  /// All pictures are kept for this many days.
  late final _is.ColumnInt keepAllDays;

  /// After that, one per hour is kept for this many days. Null is forever.
  late final _is.ColumnInt keepHourlyDays;

  /// Where the pictures are stored, seen from the server. Null is the default.
  late final _is.ColumnString pictureFolder;

  /// Who gets alerts by email. Null is no alerts.
  late final _is.ColumnString alertEmail;

  /// Who they are from. Null is the username, if that is an email address, or
  /// else the one who gets them.
  late final _is.ColumnString alertSender;

  /// The mail server that sends them.
  late final _is.ColumnString smtpHost;

  late final _is.ColumnInt smtpPort;

  late final _is.ColumnEnum<_igo1cnot.MailSecurity> smtpSecurity;

  /// Null if the mail server needs no login.
  late final _is.ColumnString smtpUsername;

  /// Encrypted, see CameraPasswords.
  late final _is.ColumnString smtpPassword;

  late final _is.ColumnEnum<_i64araq6.AlertLanguage> alertLanguage;

  /// Sends an alert when the disk with the pictures has less space left.
  late final _is.ColumnInt diskAlertGigabytes;

  /// Set while pictures are being moved from the folder used before.
  late final _is.ColumnString movingPicturesFrom;

  @override
  List<_is.Column> get columns => [
    id,
    pictureIntervalMinutes,
    motionPictureSeconds,
    keepAllDays,
    keepHourlyDays,
    pictureFolder,
    alertEmail,
    alertSender,
    smtpHost,
    smtpPort,
    smtpSecurity,
    smtpUsername,
    smtpPassword,
    alertLanguage,
    diskAlertGigabytes,
    movingPicturesFrom,
  ];
}

class AppSettingsInclude extends _is.IncludeObject {
  AppSettingsInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => AppSettings.t;
}

class AppSettingsIncludeList extends _is.IncludeList {
  AppSettingsIncludeList._({
    _is.WhereExpressionBuilder<AppSettingsTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(AppSettings.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => AppSettings.t;
}

class AppSettingsRepository {
  const AppSettingsRepository._();

  /// Returns a list of [AppSettings]s matching the given query parameters.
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
  Future<List<AppSettings>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AppSettingsTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AppSettingsTable>? orderBy,
    _is.OrderByListBuilder<AppSettingsTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<AppSettings>(
      where: where?.call(AppSettings.t),
      orderBy: orderBy?.call(AppSettings.t),
      orderByList: orderByList?.call(AppSettings.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [AppSettings]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `AppSettings.t`.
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
  _ida.Stream<List<AppSettings>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AppSettingsTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AppSettingsTable>? orderBy,
    _is.OrderByListBuilder<AppSettingsTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<AppSettings>(
      where: where?.call(AppSettings.t),
      orderBy: orderBy?.call(AppSettings.t),
      orderByList: orderByList?.call(AppSettings.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [AppSettings] matching the given query parameters.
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
  Future<AppSettings?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AppSettingsTable>? where,
    int? offset,
    _is.OrderByBuilder<AppSettingsTable>? orderBy,
    _is.OrderByListBuilder<AppSettingsTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<AppSettings>(
      where: where?.call(AppSettings.t),
      orderBy: orderBy?.call(AppSettings.t),
      orderByList: orderByList?.call(AppSettings.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [AppSettings] by its [id] or null if no such row exists.
  Future<AppSettings?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<AppSettings>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [AppSettings]s in the list and returns the inserted rows.
  ///
  /// The returned [AppSettings]s will have their `id` fields set.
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
  Future<List<AppSettings>> insert(
    _is.DatabaseSession session,
    List<AppSettings> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<AppSettings>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [AppSettings] and returns the inserted row.
  ///
  /// The returned [AppSettings] will have its `id` field set.
  Future<AppSettings> insertRow(
    _is.DatabaseSession session,
    AppSettings row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<AppSettings>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [AppSettings]s in the list and returns the resulting rows.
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
  /// The returned [AppSettings]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AppSettings>> upsert(
    _is.DatabaseSession session,
    List<AppSettings> rows, {
    required _is.ColumnSelections<AppSettingsTable> conflictColumns,
    _is.ColumnSelections<AppSettingsTable>? updateColumns,
    _is.WhereExpressionBuilder<AppSettingsTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<AppSettings>(
      rows,
      conflictColumns: conflictColumns(AppSettings.t),
      updateColumns: updateColumns?.call(AppSettings.t),
      updateWhere: updateWhere?.call(AppSettings.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [AppSettings] and returns the resulting row.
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
  /// The returned [AppSettings] will have its `id` field set.
  Future<AppSettings?> upsertRow(
    _is.DatabaseSession session,
    AppSettings row, {
    required _is.ColumnSelections<AppSettingsTable> conflictColumns,
    _is.ColumnSelections<AppSettingsTable>? updateColumns,
    _is.WhereExpressionBuilder<AppSettingsTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<AppSettings>(
      row,
      conflictColumns: conflictColumns(AppSettings.t),
      updateColumns: updateColumns?.call(AppSettings.t),
      updateWhere: updateWhere?.call(AppSettings.t),
      transaction: transaction,
    );
  }

  /// Updates all [AppSettings]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AppSettings>> update(
    _is.DatabaseSession session,
    List<AppSettings> rows, {
    _is.ColumnSelections<AppSettingsTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<AppSettings>(
      rows,
      columns: columns?.call(AppSettings.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [AppSettings]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<AppSettings> updateRow(
    _is.DatabaseSession session,
    AppSettings row, {
    _is.ColumnSelections<AppSettingsTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<AppSettings>(
      row,
      columns: columns?.call(AppSettings.t),
      transaction: transaction,
    );
  }

  /// Updates a single [AppSettings] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<AppSettings?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<AppSettingsUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<AppSettings>(
      id,
      columnValues: columnValues(AppSettings.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [AppSettings]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AppSettings>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<AppSettingsUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<AppSettingsTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AppSettingsTable>? orderBy,
    _is.OrderByListBuilder<AppSettingsTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<AppSettings>(
      columnValues: columnValues(AppSettings.t.updateTable),
      where: where(AppSettings.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(AppSettings.t),
      orderByList: orderByList?.call(AppSettings.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [AppSettings]s in the list and returns the deleted rows.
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
  Future<List<AppSettings>> delete(
    _is.DatabaseSession session,
    List<AppSettings> rows, {
    _is.OrderByBuilder<AppSettingsTable>? orderBy,
    _is.OrderByListBuilder<AppSettingsTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<AppSettings>(
      rows,
      orderBy: orderBy?.call(AppSettings.t),
      orderByList: orderByList?.call(AppSettings.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [AppSettings].
  Future<AppSettings> deleteRow(
    _is.DatabaseSession session,
    AppSettings row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<AppSettings>(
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
  Future<List<AppSettings>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<AppSettingsTable> where,
    _is.OrderByBuilder<AppSettingsTable>? orderBy,
    _is.OrderByListBuilder<AppSettingsTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<AppSettings>(
      where: where(AppSettings.t),
      orderBy: orderBy?.call(AppSettings.t),
      orderByList: orderByList?.call(AppSettings.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AppSettingsTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<AppSettings>(
      where: where?.call(AppSettings.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [AppSettings] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<AppSettingsTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<AppSettings>(
      where: where(AppSettings.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
