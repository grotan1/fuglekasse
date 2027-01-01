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
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import '../birdhouses/birdhouse_visibility.dart' as _igwrkmim;
import '../birdhouses/film_interval.dart' as _inazfnvw;

/// A bird box, as visitors see it.
abstract class Birdhouse
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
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
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['showDayByDay']),
      filmInterval: jsonSerialization['filmInterval'] == null
          ? null
          : _inazfnvw.FilmInterval.fromJson(
              (jsonSerialization['filmInterval'] as String),
            ),
      pictureIntervalMinutes:
          jsonSerialization['pictureIntervalMinutes'] as int?,
      motionPictures: jsonSerialization['motionPictures'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(
              jsonSerialization['motionPictures'],
            ),
      motionPictureSeconds: jsonSerialization['motionPictureSeconds'] as int?,
      keepAllDays: jsonSerialization['keepAllDays'] as int?,
      keepHourlyDays: jsonSerialization['keepHourlyDays'] as int?,
      recordClips: jsonSerialization['recordClips'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['recordClips']),
      clipSeconds: jsonSerialization['clipSeconds'] as int?,
      clipPauseMinutes: jsonSerialization['clipPauseMinutes'] as int?,
      keepClipsDays: jsonSerialization['keepClipsDays'] as int?,
      area: jsonSerialization['area'] as String?,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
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

  /// Returns a shallow copy of this [Birdhouse]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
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

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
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
  @_isc.useResult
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
