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
    this.username,
    this.password,
  });

  factory CameraInput({
    int? id,
    required int birdhouseId,
    required String name,
    required bool enabled,
    required String sourceUrl,
    String? username,
    String? password,
  }) = _CameraInputImpl;

  factory CameraInput.fromJson(Map<String, dynamic> jsonSerialization) {
    return CameraInput(
      id: jsonSerialization['id'] as int?,
      birdhouseId: jsonSerialization['birdhouseId'] as int,
      name: jsonSerialization['name'] as String,
      enabled: _isc.BoolJsonExtension.fromJson(jsonSerialization['enabled']),
      sourceUrl: jsonSerialization['sourceUrl'] as String,
      username: jsonSerialization['username'] as String?,
      password: jsonSerialization['password'] as String?,
    );
  }

  /// Null for a new camera.
  int? id;

  int birdhouseId;

  String name;

  bool enabled;

  /// RTSP address without username and password.
  String sourceUrl;

  String? username;

  /// Null keeps the password that is already saved.
  String? password;

  /// Returns a shallow copy of this [CameraInput]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CameraInput copyWith({
    int? id,
    int? birdhouseId,
    String? name,
    bool? enabled,
    String? sourceUrl,
    String? username,
    String? password,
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
      if (username != null) 'username': username,
      if (password != null) 'password': password,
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
      if (username != null) 'username': username,
      if (password != null) 'password': password,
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
    String? username,
    String? password,
  }) : super._(
         id: id,
         birdhouseId: birdhouseId,
         name: name,
         enabled: enabled,
         sourceUrl: sourceUrl,
         username: username,
         password: password,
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
    Object? username = _Undefined,
    Object? password = _Undefined,
  }) {
    return CameraInput(
      id: id is int? ? id : this.id,
      birdhouseId: birdhouseId ?? this.birdhouseId,
      name: name ?? this.name,
      enabled: enabled ?? this.enabled,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      username: username is String? ? username : this.username,
      password: password is String? ? password : this.password,
    );
  }
}
