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

/// A camera as the admin sees it. The password is never included.
abstract class AdminCamera
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AdminCamera._({
    required this.id,
    required this.name,
    required this.enabled,
    required this.sourceUrl,
    this.username,
    required this.hasPassword,
    required this.online,
    this.lastSeenAt,
    required this.soundEnabled,
    required this.motionEnabled,
    required this.motionLimit,
    this.motionNow,
    this.motionPeak,
  });

  factory AdminCamera({
    required int id,
    required String name,
    required bool enabled,
    required String sourceUrl,
    String? username,
    required bool hasPassword,
    required bool online,
    DateTime? lastSeenAt,
    required bool soundEnabled,
    required bool motionEnabled,
    required double motionLimit,
    double? motionNow,
    double? motionPeak,
  }) = _AdminCameraImpl;

  factory AdminCamera.fromJson(Map<String, dynamic> jsonSerialization) {
    return AdminCamera(
      id: jsonSerialization['id'] as int,
      name: jsonSerialization['name'] as String,
      enabled: _isc.BoolJsonExtension.fromJson(jsonSerialization['enabled']),
      sourceUrl: jsonSerialization['sourceUrl'] as String,
      username: jsonSerialization['username'] as String?,
      hasPassword: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['hasPassword'],
      ),
      online: _isc.BoolJsonExtension.fromJson(jsonSerialization['online']),
      lastSeenAt: jsonSerialization['lastSeenAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['lastSeenAt'],
            ),
      soundEnabled: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['soundEnabled'],
      ),
      motionEnabled: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['motionEnabled'],
      ),
      motionLimit: (jsonSerialization['motionLimit'] as num).toDouble(),
      motionNow: (jsonSerialization['motionNow'] as num?)?.toDouble(),
      motionPeak: (jsonSerialization['motionPeak'] as num?)?.toDouble(),
    );
  }

  int id;

  String name;

  bool enabled;

  String sourceUrl;

  String? username;

  bool hasPassword;

  bool online;

  DateTime? lastSeenAt;

  bool soundEnabled;

  bool motionEnabled;

  double motionLimit;

  /// How much of the picture changes now, in percent. Null when the camera is
  /// not being watched for movement.
  double? motionNow;

  /// The most that changed at once in the last minute.
  double? motionPeak;

  /// Returns a shallow copy of this [AdminCamera]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AdminCamera copyWith({
    int? id,
    String? name,
    bool? enabled,
    String? sourceUrl,
    String? username,
    bool? hasPassword,
    bool? online,
    DateTime? lastSeenAt = const _isc.$UndefinedDateTime(),
    bool? soundEnabled,
    bool? motionEnabled,
    double? motionLimit,
    double? motionNow,
    double? motionPeak,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AdminCamera',
      'id': id,
      'name': name,
      'enabled': enabled,
      'sourceUrl': sourceUrl,
      if (username != null) 'username': username,
      'hasPassword': hasPassword,
      'online': online,
      if (lastSeenAt != null) 'lastSeenAt': lastSeenAt?.toJson(),
      'soundEnabled': soundEnabled,
      'motionEnabled': motionEnabled,
      'motionLimit': motionLimit,
      if (motionNow != null) 'motionNow': motionNow,
      if (motionPeak != null) 'motionPeak': motionPeak,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AdminCamera',
      'id': id,
      'name': name,
      'enabled': enabled,
      'sourceUrl': sourceUrl,
      if (username != null) 'username': username,
      'hasPassword': hasPassword,
      'online': online,
      if (lastSeenAt != null) 'lastSeenAt': lastSeenAt?.toJson(),
      'soundEnabled': soundEnabled,
      'motionEnabled': motionEnabled,
      'motionLimit': motionLimit,
      if (motionNow != null) 'motionNow': motionNow,
      if (motionPeak != null) 'motionPeak': motionPeak,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AdminCameraImpl extends AdminCamera {
  _AdminCameraImpl({
    required int id,
    required String name,
    required bool enabled,
    required String sourceUrl,
    String? username,
    required bool hasPassword,
    required bool online,
    DateTime? lastSeenAt,
    required bool soundEnabled,
    required bool motionEnabled,
    required double motionLimit,
    double? motionNow,
    double? motionPeak,
  }) : super._(
         id: id,
         name: name,
         enabled: enabled,
         sourceUrl: sourceUrl,
         username: username,
         hasPassword: hasPassword,
         online: online,
         lastSeenAt: lastSeenAt,
         soundEnabled: soundEnabled,
         motionEnabled: motionEnabled,
         motionLimit: motionLimit,
         motionNow: motionNow,
         motionPeak: motionPeak,
       );

  /// Returns a shallow copy of this [AdminCamera]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AdminCamera copyWith({
    int? id,
    String? name,
    bool? enabled,
    String? sourceUrl,
    Object? username = _Undefined,
    bool? hasPassword,
    bool? online,
    DateTime? lastSeenAt = const _isc.$UndefinedDateTime(),
    bool? soundEnabled,
    bool? motionEnabled,
    double? motionLimit,
    Object? motionNow = _Undefined,
    Object? motionPeak = _Undefined,
  }) {
    return AdminCamera(
      id: id ?? this.id,
      name: name ?? this.name,
      enabled: enabled ?? this.enabled,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      username: username is String? ? username : this.username,
      hasPassword: hasPassword ?? this.hasPassword,
      online: online ?? this.online,
      lastSeenAt: lastSeenAt is _isc.UndefinedSentinel
          ? this.lastSeenAt
          : lastSeenAt,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      motionEnabled: motionEnabled ?? this.motionEnabled,
      motionLimit: motionLimit ?? this.motionLimit,
      motionNow: motionNow is double? ? motionNow : this.motionNow,
      motionPeak: motionPeak is double? ? motionPeak : this.motionPeak,
    );
  }
}
