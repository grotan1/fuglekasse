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

/// What is happening with a bird box right now.
abstract class BoxStatus
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  BoxStatus._({
    required this.hasCamera,
    required this.online,
    this.lastSeenAt,
    required this.moving,
    required this.viewers,
  });

  factory BoxStatus({
    required bool hasCamera,
    required bool online,
    DateTime? lastSeenAt,
    required bool moving,
    required int viewers,
  }) = _BoxStatusImpl;

  factory BoxStatus.fromJson(Map<String, dynamic> jsonSerialization) {
    return BoxStatus(
      hasCamera: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['hasCamera'],
      ),
      online: _isc.BoolJsonExtension.fromJson(jsonSerialization['online']),
      lastSeenAt: jsonSerialization['lastSeenAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['lastSeenAt'],
            ),
      moving: _isc.BoolJsonExtension.fromJson(jsonSerialization['moving']),
      viewers: jsonSerialization['viewers'] as int,
    );
  }

  /// False when the box has no camera in use.
  bool hasCamera;

  bool online;

  /// When the camera last sent video. Null if it never has.
  DateTime? lastSeenAt;

  /// Whether something is moving in front of the camera.
  bool moving;

  /// How many people have the page of the box open.
  int viewers;

  /// Returns a shallow copy of this [BoxStatus]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  BoxStatus copyWith({
    bool? hasCamera,
    bool? online,
    DateTime? lastSeenAt = const _isc.$UndefinedDateTime(),
    bool? moving,
    int? viewers,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'BoxStatus',
      'hasCamera': hasCamera,
      'online': online,
      if (lastSeenAt != null) 'lastSeenAt': lastSeenAt?.toJson(),
      'moving': moving,
      'viewers': viewers,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'BoxStatus',
      'hasCamera': hasCamera,
      'online': online,
      if (lastSeenAt != null) 'lastSeenAt': lastSeenAt?.toJson(),
      'moving': moving,
      'viewers': viewers,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _BoxStatusImpl extends BoxStatus {
  _BoxStatusImpl({
    required bool hasCamera,
    required bool online,
    DateTime? lastSeenAt,
    required bool moving,
    required int viewers,
  }) : super._(
         hasCamera: hasCamera,
         online: online,
         lastSeenAt: lastSeenAt,
         moving: moving,
         viewers: viewers,
       );

  /// Returns a shallow copy of this [BoxStatus]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  BoxStatus copyWith({
    bool? hasCamera,
    bool? online,
    DateTime? lastSeenAt = const _isc.$UndefinedDateTime(),
    bool? moving,
    int? viewers,
  }) {
    return BoxStatus(
      hasCamera: hasCamera ?? this.hasCamera,
      online: online ?? this.online,
      lastSeenAt: lastSeenAt is _isc.UndefinedSentinel
          ? this.lastSeenAt
          : lastSeenAt,
      moving: moving ?? this.moving,
      viewers: viewers ?? this.viewers,
    );
  }
}
