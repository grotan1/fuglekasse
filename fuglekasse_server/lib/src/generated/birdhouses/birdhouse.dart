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
import '../birdhouses/birdhouse_visibility.dart' as _igwrkmim;
import '../birdhouses/film_interval.dart' as _inazfnvw;

/// A bird box, as visitors see it.
abstract class Birdhouse
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  Birdhouse._({
    this.id,
    required this.name,
    required this.slug,
    this.description,
    _igwrkmim.BirdhouseVisibility? visibility,
    bool? showDayByDay,
    _inazfnvw.FilmInterval? filmInterval,
    int? pictureIntervalMinutes,
    bool? motionPictures,
    int? motionPictureSeconds,
    int? keepAllDays,
    this.keepHourlyDays,
    bool? recordClips,
    int? clipSeconds,
    int? clipPauseMinutes,
    int? keepClipsDays,
    this.area,
  }) : visibility = visibility ?? _igwrkmim.BirdhouseVisibility.private,
       showDayByDay = showDayByDay ?? true,
       filmInterval = filmInterval ?? _inazfnvw.FilmInterval.every5Minutes,
       pictureIntervalMinutes = pictureIntervalMinutes ?? 5,
       motionPictures = motionPictures ?? true,
       motionPictureSeconds = motionPictureSeconds ?? 60,
       keepAllDays = keepAllDays ?? 14,
       recordClips = recordClips ?? false,
       clipSeconds = clipSeconds ?? 20,
       clipPauseMinutes = clipPauseMinutes ?? 5,
       keepClipsDays = keepClipsDays ?? 14;

  factory Birdhouse({
    int? id,
    required String name,
    required String slug,
    String? description,
    _igwrkmim.BirdhouseVisibility? visibility,
    bool? showDayByDay,
    _inazfnvw.FilmInterval? filmInterval,
    int? pictureIntervalMinutes,
    bool? motionPictures,
    int? motionPictureSeconds,
    int? keepAllDays,
    int? keepHourlyDays,
    bool? recordClips,
    int? clipSeconds,
    int? clipPauseMinutes,
    int? keepClipsDays,
    String? area,
  }) = _BirdhouseImpl;

  factory Birdhouse.fromJson(Map<String, dynamic> jsonSerialization) {
    return Birdhouse(
      id: jsonSerialization['id'] as int?,
      name: jsonSerialization['name'] as String,
      slug: jsonSerialization['slug'] as String,
      description: jsonSerialization['description'] as String?,
      visibility: jsonSerialization['visibility'] == null
          ? null
          : _igwrkmim.BirdhouseVisibility.fromJson(
              (jsonSerialization['visibility'] as String),
            ),
      showDayByDay: jsonSerialization['showDayByDay'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['showDayByDay']),
      filmInterval: jsonSerialization['filmInterval'] == null
          ? null
          : _inazfnvw.FilmInterval.fromJson(
              (jsonSerialization['filmInterval'] as String),
            ),
      pictureIntervalMinutes:
          jsonSerialization['pictureIntervalMinutes'] as int?,
      motionPictures: jsonSerialization['motionPictures'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['motionPictures']),
      motionPictureSeconds: jsonSerialization['motionPictureSeconds'] as int?,
      keepAllDays: jsonSerialization['keepAllDays'] as int?,
      keepHourlyDays: jsonSerialization['keepHourlyDays'] as int?,
      recordClips: jsonSerialization['recordClips'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['recordClips']),
      clipSeconds: jsonSerialization['clipSeconds'] as int?,
      clipPauseMinutes: jsonSerialization['clipPauseMinutes'] as int?,
      keepClipsDays: jsonSerialization['keepClipsDays'] as int?,
      area: jsonSerialization['area'] as String?,
    );
  }

  static final t = BirdhouseTable();

  static const db = BirdhouseRepository._();

  @override
  int? id;

  /// Display name.
  String name;

  /// The name used in web addresses, for example /box/garden.
  String slug;

  String? description;

  _igwrkmim.BirdhouseVisibility visibility;

  /// Whether visitors can look back at earlier days, with a time-lapse and a
  /// chart of the movement.
  bool showDayByDay;

  /// How close together the pictures in the time-lapse are.
  _inazfnvw.FilmInterval filmInterval;

  /// Minutes between two pictures from the same camera, taken also when nothing
  /// moves. 0 is none.
  int pictureIntervalMinutes;

  /// Whether to take pictures when something moves.
  bool motionPictures;

  /// The shortest time between two pictures of movement from the same camera.
  int motionPictureSeconds;

  /// All pictures are kept for this many days.
  int keepAllDays;

  /// After that, one per hour is kept for this many days. Null is forever.
  int? keepHourlyDays;

  /// Whether to save video clips when something moves.
  bool recordClips;

  /// How long a clip can be.
  int clipSeconds;

  /// Minutes from one clip from a camera starts until the next one can.
  int clipPauseMinutes;

  /// How many days clips are kept.
  int keepClipsDays;

  /// A rough area. Never the exact location.
  String? area;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [Birdhouse]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  Birdhouse copyWith({
    int? id,
    String? name,
    String? slug,
    String? description,
    _igwrkmim.BirdhouseVisibility? visibility,
    bool? showDayByDay,
    _inazfnvw.FilmInterval? filmInterval,
    int? pictureIntervalMinutes,
    bool? motionPictures,
    int? motionPictureSeconds,
    int? keepAllDays,
    int? keepHourlyDays,
    bool? recordClips,
    int? clipSeconds,
    int? clipPauseMinutes,
    int? keepClipsDays,
    String? area,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Birdhouse',
      if (id != null) 'id': id,
      'name': name,
      'slug': slug,
      if (description != null) 'description': description,
      'visibility': visibility.toJson(),
      'showDayByDay': showDayByDay,
      'filmInterval': filmInterval.toJson(),
      'pictureIntervalMinutes': pictureIntervalMinutes,
      'motionPictures': motionPictures,
      'motionPictureSeconds': motionPictureSeconds,
      'keepAllDays': keepAllDays,
      if (keepHourlyDays != null) 'keepHourlyDays': keepHourlyDays,
      'recordClips': recordClips,
      'clipSeconds': clipSeconds,
      'clipPauseMinutes': clipPauseMinutes,
      'keepClipsDays': keepClipsDays,
      if (area != null) 'area': area,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Birdhouse',
      if (id != null) 'id': id,
      'name': name,
      'slug': slug,
      if (description != null) 'description': description,
      'visibility': visibility.toJson(),
      'showDayByDay': showDayByDay,
      'filmInterval': filmInterval.toJson(),
      'pictureIntervalMinutes': pictureIntervalMinutes,
      'motionPictures': motionPictures,
      'motionPictureSeconds': motionPictureSeconds,
      'keepAllDays': keepAllDays,
      if (keepHourlyDays != null) 'keepHourlyDays': keepHourlyDays,
      'recordClips': recordClips,
      'clipSeconds': clipSeconds,
      'clipPauseMinutes': clipPauseMinutes,
      'keepClipsDays': keepClipsDays,
      if (area != null) 'area': area,
    };
  }

  static BirdhouseInclude include() {
    return BirdhouseInclude._();
  }

  static BirdhouseIncludeList includeList({
    _is.WhereExpressionBuilder<BirdhouseTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<BirdhouseTable>? orderBy,
    _is.OrderByListBuilder<BirdhouseTable>? orderByList,
    BirdhouseInclude? include,
  }) {
    return BirdhouseIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Birdhouse.t),
      orderByList: orderByList?.call(Birdhouse.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _BirdhouseImpl extends Birdhouse {
  _BirdhouseImpl({
    int? id,
    required String name,
    required String slug,
    String? description,
    _igwrkmim.BirdhouseVisibility? visibility,
    bool? showDayByDay,
    _inazfnvw.FilmInterval? filmInterval,
    int? pictureIntervalMinutes,
    bool? motionPictures,
    int? motionPictureSeconds,
    int? keepAllDays,
    int? keepHourlyDays,
    bool? recordClips,
    int? clipSeconds,
    int? clipPauseMinutes,
    int? keepClipsDays,
    String? area,
  }) : super._(
         id: id,
         name: name,
         slug: slug,
         description: description,
         visibility: visibility,
         showDayByDay: showDayByDay,
         filmInterval: filmInterval,
         pictureIntervalMinutes: pictureIntervalMinutes,
         motionPictures: motionPictures,
         motionPictureSeconds: motionPictureSeconds,
         keepAllDays: keepAllDays,
         keepHourlyDays: keepHourlyDays,
         recordClips: recordClips,
         clipSeconds: clipSeconds,
         clipPauseMinutes: clipPauseMinutes,
         keepClipsDays: keepClipsDays,
         area: area,
       );

  /// Returns a shallow copy of this [Birdhouse]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  Birdhouse copyWith({
    Object? id = _Undefined,
    String? name,
    String? slug,
    Object? description = _Undefined,
    _igwrkmim.BirdhouseVisibility? visibility,
    bool? showDayByDay,
    _inazfnvw.FilmInterval? filmInterval,
    int? pictureIntervalMinutes,
    bool? motionPictures,
    int? motionPictureSeconds,
    int? keepAllDays,
    Object? keepHourlyDays = _Undefined,
    bool? recordClips,
    int? clipSeconds,
    int? clipPauseMinutes,
    int? keepClipsDays,
    Object? area = _Undefined,
  }) {
    return Birdhouse(
      id: id is int? ? id : this.id,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      description: description is String? ? description : this.description,
      visibility: visibility ?? this.visibility,
      showDayByDay: showDayByDay ?? this.showDayByDay,
      filmInterval: filmInterval ?? this.filmInterval,
      pictureIntervalMinutes:
          pictureIntervalMinutes ?? this.pictureIntervalMinutes,
      motionPictures: motionPictures ?? this.motionPictures,
      motionPictureSeconds: motionPictureSeconds ?? this.motionPictureSeconds,
      keepAllDays: keepAllDays ?? this.keepAllDays,
      keepHourlyDays: keepHourlyDays is int?
          ? keepHourlyDays
          : this.keepHourlyDays,
      recordClips: recordClips ?? this.recordClips,
      clipSeconds: clipSeconds ?? this.clipSeconds,
      clipPauseMinutes: clipPauseMinutes ?? this.clipPauseMinutes,
      keepClipsDays: keepClipsDays ?? this.keepClipsDays,
      area: area is String? ? area : this.area,
    );
  }
}

class BirdhouseUpdateTable extends _is.UpdateTable<BirdhouseTable> {
  BirdhouseUpdateTable(super.table);

  _is.ColumnValue<String, String> name(String value) => _is.ColumnValue(
    table.name,
    value,
  );

  _is.ColumnValue<String, String> slug(String value) => _is.ColumnValue(
    table.slug,
    value,
  );

  _is.ColumnValue<String, String> description(String? value) => _is.ColumnValue(
    table.description,
    value,
  );

  _is.ColumnValue<_igwrkmim.BirdhouseVisibility, _igwrkmim.BirdhouseVisibility>
  visibility(_igwrkmim.BirdhouseVisibility value) => _is.ColumnValue(
    table.visibility,
    value,
  );

  _is.ColumnValue<bool, bool> showDayByDay(bool value) => _is.ColumnValue(
    table.showDayByDay,
    value,
  );

  _is.ColumnValue<_inazfnvw.FilmInterval, _inazfnvw.FilmInterval> filmInterval(
    _inazfnvw.FilmInterval value,
  ) => _is.ColumnValue(
    table.filmInterval,
    value,
  );

  _is.ColumnValue<int, int> pictureIntervalMinutes(int value) =>
      _is.ColumnValue(
        table.pictureIntervalMinutes,
        value,
      );

  _is.ColumnValue<bool, bool> motionPictures(bool value) => _is.ColumnValue(
    table.motionPictures,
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

  _is.ColumnValue<bool, bool> recordClips(bool value) => _is.ColumnValue(
    table.recordClips,
    value,
  );

  _is.ColumnValue<int, int> clipSeconds(int value) => _is.ColumnValue(
    table.clipSeconds,
    value,
  );

  _is.ColumnValue<int, int> clipPauseMinutes(int value) => _is.ColumnValue(
    table.clipPauseMinutes,
    value,
  );

  _is.ColumnValue<int, int> keepClipsDays(int value) => _is.ColumnValue(
    table.keepClipsDays,
    value,
  );

  _is.ColumnValue<String, String> area(String? value) => _is.ColumnValue(
    table.area,
    value,
  );
}

class BirdhouseTable extends _is.Table<int?> {
  BirdhouseTable({super.tableRelation}) : super(tableName: 'birdhouse') {
    updateTable = BirdhouseUpdateTable(this);
    name = _is.ColumnString(
      'name',
      this,
    );
    slug = _is.ColumnString(
      'slug',
      this,
    );
    description = _is.ColumnString(
      'description',
      this,
    );
    visibility = _is.ColumnEnum(
      'visibility',
      this,
      _is.EnumSerialization.byName,
      hasDefault: true,
    );
    showDayByDay = _is.ColumnBool(
      'showDayByDay',
      this,
      hasDefault: true,
    );
    filmInterval = _is.ColumnEnum(
      'filmInterval',
      this,
      _is.EnumSerialization.byName,
      hasDefault: true,
    );
    pictureIntervalMinutes = _is.ColumnInt(
      'pictureIntervalMinutes',
      this,
      hasDefault: true,
    );
    motionPictures = _is.ColumnBool(
      'motionPictures',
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
    recordClips = _is.ColumnBool(
      'recordClips',
      this,
      hasDefault: true,
    );
    clipSeconds = _is.ColumnInt(
      'clipSeconds',
      this,
      hasDefault: true,
    );
    clipPauseMinutes = _is.ColumnInt(
      'clipPauseMinutes',
      this,
      hasDefault: true,
    );
    keepClipsDays = _is.ColumnInt(
      'keepClipsDays',
      this,
      hasDefault: true,
    );
    area = _is.ColumnString(
      'area',
      this,
    );
  }

  late final BirdhouseUpdateTable updateTable;

  /// Display name.
  late final _is.ColumnString name;

  /// The name used in web addresses, for example /box/garden.
  late final _is.ColumnString slug;

  late final _is.ColumnString description;

  late final _is.ColumnEnum<_igwrkmim.BirdhouseVisibility> visibility;

  /// Whether visitors can look back at earlier days, with a time-lapse and a
  /// chart of the movement.
  late final _is.ColumnBool showDayByDay;

  /// How close together the pictures in the time-lapse are.
  late final _is.ColumnEnum<_inazfnvw.FilmInterval> filmInterval;

  /// Minutes between two pictures from the same camera, taken also when nothing
  /// moves. 0 is none.
  late final _is.ColumnInt pictureIntervalMinutes;

  /// Whether to take pictures when something moves.
  late final _is.ColumnBool motionPictures;

  /// The shortest time between two pictures of movement from the same camera.
  late final _is.ColumnInt motionPictureSeconds;

  /// All pictures are kept for this many days.
  late final _is.ColumnInt keepAllDays;

  /// After that, one per hour is kept for this many days. Null is forever.
  late final _is.ColumnInt keepHourlyDays;

  /// Whether to save video clips when something moves.
  late final _is.ColumnBool recordClips;

  /// How long a clip can be.
  late final _is.ColumnInt clipSeconds;

  /// Minutes from one clip from a camera starts until the next one can.
  late final _is.ColumnInt clipPauseMinutes;

  /// How many days clips are kept.
  late final _is.ColumnInt keepClipsDays;

  /// A rough area. Never the exact location.
  late final _is.ColumnString area;

  @override
  List<_is.Column> get columns => [
    id,
    name,
    slug,
    description,
    visibility,
    showDayByDay,
    filmInterval,
    pictureIntervalMinutes,
    motionPictures,
    motionPictureSeconds,
    keepAllDays,
    keepHourlyDays,
    recordClips,
    clipSeconds,
    clipPauseMinutes,
    keepClipsDays,
    area,
  ];
}

class BirdhouseInclude extends _is.IncludeObject {
  BirdhouseInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => Birdhouse.t;
}

class BirdhouseIncludeList extends _is.IncludeList {
  BirdhouseIncludeList._({
    _is.WhereExpressionBuilder<BirdhouseTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Birdhouse.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => Birdhouse.t;
}

class BirdhouseRepository {
  const BirdhouseRepository._();

  /// Returns a list of [Birdhouse]s matching the given query parameters.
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
  Future<List<Birdhouse>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<BirdhouseTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<BirdhouseTable>? orderBy,
    _is.OrderByListBuilder<BirdhouseTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Birdhouse>(
      where: where?.call(Birdhouse.t),
      orderBy: orderBy?.call(Birdhouse.t),
      orderByList: orderByList?.call(Birdhouse.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Birdhouse]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Birdhouse.t`.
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
  _ida.Stream<List<Birdhouse>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<BirdhouseTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<BirdhouseTable>? orderBy,
    _is.OrderByListBuilder<BirdhouseTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Birdhouse>(
      where: where?.call(Birdhouse.t),
      orderBy: orderBy?.call(Birdhouse.t),
      orderByList: orderByList?.call(Birdhouse.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Birdhouse] matching the given query parameters.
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
  Future<Birdhouse?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<BirdhouseTable>? where,
    int? offset,
    _is.OrderByBuilder<BirdhouseTable>? orderBy,
    _is.OrderByListBuilder<BirdhouseTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Birdhouse>(
      where: where?.call(Birdhouse.t),
      orderBy: orderBy?.call(Birdhouse.t),
      orderByList: orderByList?.call(Birdhouse.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Birdhouse] by its [id] or null if no such row exists.
  Future<Birdhouse?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Birdhouse>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Birdhouse]s in the list and returns the inserted rows.
  ///
  /// The returned [Birdhouse]s will have their `id` fields set.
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
  Future<List<Birdhouse>> insert(
    _is.DatabaseSession session,
    List<Birdhouse> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Birdhouse>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Birdhouse] and returns the inserted row.
  ///
  /// The returned [Birdhouse] will have its `id` field set.
  Future<Birdhouse> insertRow(
    _is.DatabaseSession session,
    Birdhouse row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Birdhouse>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Birdhouse]s in the list and returns the resulting rows.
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
  /// The returned [Birdhouse]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Birdhouse>> upsert(
    _is.DatabaseSession session,
    List<Birdhouse> rows, {
    required _is.ColumnSelections<BirdhouseTable> conflictColumns,
    _is.ColumnSelections<BirdhouseTable>? updateColumns,
    _is.WhereExpressionBuilder<BirdhouseTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Birdhouse>(
      rows,
      conflictColumns: conflictColumns(Birdhouse.t),
      updateColumns: updateColumns?.call(Birdhouse.t),
      updateWhere: updateWhere?.call(Birdhouse.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Birdhouse] and returns the resulting row.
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
  /// The returned [Birdhouse] will have its `id` field set.
  Future<Birdhouse?> upsertRow(
    _is.DatabaseSession session,
    Birdhouse row, {
    required _is.ColumnSelections<BirdhouseTable> conflictColumns,
    _is.ColumnSelections<BirdhouseTable>? updateColumns,
    _is.WhereExpressionBuilder<BirdhouseTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Birdhouse>(
      row,
      conflictColumns: conflictColumns(Birdhouse.t),
      updateColumns: updateColumns?.call(Birdhouse.t),
      updateWhere: updateWhere?.call(Birdhouse.t),
      transaction: transaction,
    );
  }

  /// Updates all [Birdhouse]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Birdhouse>> update(
    _is.DatabaseSession session,
    List<Birdhouse> rows, {
    _is.ColumnSelections<BirdhouseTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Birdhouse>(
      rows,
      columns: columns?.call(Birdhouse.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Birdhouse]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Birdhouse> updateRow(
    _is.DatabaseSession session,
    Birdhouse row, {
    _is.ColumnSelections<BirdhouseTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Birdhouse>(
      row,
      columns: columns?.call(Birdhouse.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Birdhouse] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Birdhouse?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<BirdhouseUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Birdhouse>(
      id,
      columnValues: columnValues(Birdhouse.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Birdhouse]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Birdhouse>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<BirdhouseUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<BirdhouseTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<BirdhouseTable>? orderBy,
    _is.OrderByListBuilder<BirdhouseTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Birdhouse>(
      columnValues: columnValues(Birdhouse.t.updateTable),
      where: where(Birdhouse.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Birdhouse.t),
      orderByList: orderByList?.call(Birdhouse.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Birdhouse]s in the list and returns the deleted rows.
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
  Future<List<Birdhouse>> delete(
    _is.DatabaseSession session,
    List<Birdhouse> rows, {
    _is.OrderByBuilder<BirdhouseTable>? orderBy,
    _is.OrderByListBuilder<BirdhouseTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Birdhouse>(
      rows,
      orderBy: orderBy?.call(Birdhouse.t),
      orderByList: orderByList?.call(Birdhouse.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Birdhouse].
  Future<Birdhouse> deleteRow(
    _is.DatabaseSession session,
    Birdhouse row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Birdhouse>(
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
  Future<List<Birdhouse>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<BirdhouseTable> where,
    _is.OrderByBuilder<BirdhouseTable>? orderBy,
    _is.OrderByListBuilder<BirdhouseTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Birdhouse>(
      where: where(Birdhouse.t),
      orderBy: orderBy?.call(Birdhouse.t),
      orderByList: orderByList?.call(Birdhouse.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<BirdhouseTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Birdhouse>(
      where: where?.call(Birdhouse.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Birdhouse] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<BirdhouseTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Birdhouse>(
      where: where(Birdhouse.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
