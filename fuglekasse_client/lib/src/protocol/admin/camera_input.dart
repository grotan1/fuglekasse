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

/// What the admin fills in for a camera.
abstract class CameraInput
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CameraInput._({
    this.id,
    required this.birdhouseId,
    required this.name,
    required this.enabled,
    required this.sourceUrl,
    this.smallSourceUrl,
    this.username,
    this.password,
    bool? soundEnabled,
    bool? motionEnabled,
    double? motionLimit,
  }) : soundEnabled = soundEnabled ?? false,
       motionEnabled = motionEnabled ?? true,
       motionLimit = motionLimit ?? 0.5;

  factory CameraInput({
    int? id,
    required int birdhouseId,
    required String name,
    required bool enabled,
    required String sourceUrl,
    String? smallSourceUrl,
    String? username,
    String? password,
    bool? soundEnabled,
    bool? motionEnabled,
    double? motionLimit,
  }) = _CameraInputImpl;

  factory CameraInput.fromJson(Map<String, dynamic> jsonSerialization) {
    return CameraInput(
      id: jsonSerialization['id'] as int?,
      birdhouseId: jsonSerialization['birdhouseId'] as int,
      name: jsonSerialization['name'] as String,
      enabled: _isc.BoolJsonExtension.fromJson(jsonSerialization['enabled']),
      sourceUrl: jsonSerialization['sourceUrl'] as String,
      smallSourceUrl: jsonSerialization['smallSourceUrl'] as String?,
      username: jsonSerialization['username'] as String?,
      password: jsonSerialization['password'] as String?,
      soundEnabled: jsonSerialization['soundEnabled'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['soundEnabled']),
      motionEnabled: jsonSerialization['motionEnabled'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['motionEnabled']),
      motionLimit: (jsonSerialization['motionLimit'] as num?)?.toDouble(),
    );
  }

  /// Null for a new camera.
  int? id;

  int birdhouseId;

  String name;

  bool enabled;

  /// RTSP address without username and password.
  String sourceUrl;

  /// A smaller video from the same camera, used to look for movement.
  String? smallSourceUrl;

  String? username;

  /// Null keeps the password that is already saved.
  String? password;

  /// Whether visitors can hear the camera.
  bool soundEnabled;

  bool motionEnabled;

  /// In percent.
  double motionLimit;

  /// Returns a shallow copy of this [CameraInput]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CameraInput copyWith({
    int? id,
    int? birdhouseId,
    String? name,
    bool? enabled,
    String? sourceUrl,
    String? smallSourceUrl,
    String? username,
    String? password,
    bool? soundEnabled,
    bool? motionEnabled,
    double? motionLimit,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CameraInput',
      if (id != null) 'id': id,
      'birdhouseId': birdhouseId,
      'name': name,
      'enabled': enabled,
      'sourceUrl': sourceUrl,
      if (smallSourceUrl != null) 'smallSourceUrl': smallSourceUrl,
      if (username != null) 'username': username,
      if (password != null) 'password': password,
      'soundEnabled': soundEnabled,
      'motionEnabled': motionEnabled,
      'motionLimit': motionLimit,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CameraInput',
      if (id != null) 'id': id,
      'birdhouseId': birdhouseId,
      'name': name,
      'enabled': enabled,
      'sourceUrl': sourceUrl,
      if (smallSourceUrl != null) 'smallSourceUrl': smallSourceUrl,
      if (username != null) 'username': username,
      if (password != null) 'password': password,
      'soundEnabled': soundEnabled,
      'motionEnabled': motionEnabled,
      'motionLimit': motionLimit,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CameraInputImpl extends CameraInput {
  _CameraInputImpl({
    int? id,
    required int birdhouseId,
    required String name,
    required bool enabled,
    required String sourceUrl,
    String? smallSourceUrl,
    String? username,
    String? password,
    bool? soundEnabled,
    bool? motionEnabled,
    double? motionLimit,
  }) : super._(
         id: id,
         birdhouseId: birdhouseId,
         name: name,
         enabled: enabled,
         sourceUrl: sourceUrl,
         smallSourceUrl: smallSourceUrl,
         username: username,
         password: password,
         soundEnabled: soundEnabled,
         motionEnabled: motionEnabled,
         motionLimit: motionLimit,
       );

  /// Returns a shallow copy of this [CameraInput]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CameraInput copyWith({
    Object? id = _Undefined,
    int? birdhouseId,
    String? name,
    bool? enabled,
    String? sourceUrl,
    Object? smallSourceUrl = _Undefined,
    Object? username = _Undefined,
    Object? password = _Undefined,
    bool? soundEnabled,
    bool? motionEnabled,
    double? motionLimit,
  }) {
    return CameraInput(
      id: id is int? ? id : this.id,
      birdhouseId: birdhouseId ?? this.birdhouseId,
      name: name ?? this.name,
      enabled: enabled ?? this.enabled,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      smallSourceUrl: smallSourceUrl is String?
          ? smallSourceUrl
          : this.smallSourceUrl,
      username: username is String? ? username : this.username,
      password: password is String? ? password : this.password,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      motionEnabled: motionEnabled ?? this.motionEnabled,
      motionLimit: motionLimit ?? this.motionLimit,
    );
  }
}
