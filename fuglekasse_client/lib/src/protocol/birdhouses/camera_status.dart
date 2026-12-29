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

/// What visitors get to know about a camera in use.
abstract class CameraStatus
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CameraStatus._({
    required this.id,
    required this.name,
    required this.online,
    this.lastSeenAt,
    required this.moving,
  });

  factory CameraStatus({
    required int id,
    required String name,
    required bool online,
    DateTime? lastSeenAt,
    required bool moving,
  }) = _CameraStatusImpl;

  factory CameraStatus.fromJson(Map<String, dynamic> jsonSerialization) {
    return CameraStatus(
      id: jsonSerialization['id'] as int,
      name: jsonSerialization['name'] as String,
      online: _isc.BoolJsonExtension.fromJson(jsonSerialization['online']),
      lastSeenAt: jsonSerialization['lastSeenAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['lastSeenAt'],
            ),
      moving: _isc.BoolJsonExtension.fromJson(jsonSerialization['moving']),
    );
  }

  int id;

  String name;

  bool online;

  /// When it last sent video. Null if it never has.
  DateTime? lastSeenAt;

  /// Whether something is moving in front of it.
  bool moving;

  /// Returns a shallow copy of this [CameraStatus]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CameraStatus copyWith({
    int? id,
    String? name,
    bool? online,
    DateTime? lastSeenAt = const _isc.$UndefinedDateTime(),
    bool? moving,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CameraStatus',
      'id': id,
      'name': name,
      'online': online,
      if (lastSeenAt != null) 'lastSeenAt': lastSeenAt?.toJson(),
      'moving': moving,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CameraStatus',
      'id': id,
      'name': name,
      'online': online,
      if (lastSeenAt != null) 'lastSeenAt': lastSeenAt?.toJson(),
      'moving': moving,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _CameraStatusImpl extends CameraStatus {
  _CameraStatusImpl({
    required int id,
    required String name,
    required bool online,
    DateTime? lastSeenAt,
    required bool moving,
  }) : super._(
         id: id,
         name: name,
         online: online,
         lastSeenAt: lastSeenAt,
         moving: moving,
       );

  /// Returns a shallow copy of this [CameraStatus]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CameraStatus copyWith({
    int? id,
    String? name,
    bool? online,
    DateTime? lastSeenAt = const _isc.$UndefinedDateTime(),
    bool? moving,
  }) {
    return CameraStatus(
      id: id ?? this.id,
      name: name ?? this.name,
      online: online ?? this.online,
      lastSeenAt: lastSeenAt is _isc.UndefinedSentinel
          ? this.lastSeenAt
          : lastSeenAt,
      moving: moving ?? this.moving,
    );
  }
}
