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
import 'package:fuglekasse_client/src/protocol/protocol.dart' as _i34jn2s1;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import '../birdhouses/camera_status.dart' as _izxhluwy;

/// What is happening with a bird box right now.
abstract class BoxStatus
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  BoxStatus._({
    required this.cameras,
    required this.viewers,
  });

  factory BoxStatus({
    required List<_izxhluwy.CameraStatus> cameras,
    required int viewers,
  }) = _BoxStatusImpl;

  factory BoxStatus.fromJson(Map<String, dynamic> jsonSerialization) {
    return BoxStatus(
      cameras: _i34jn2s1.Protocol().deserialize<List<_izxhluwy.CameraStatus>>(
        jsonSerialization['cameras'],
      ),
      viewers: jsonSerialization['viewers'] as int,
    );
  }

  /// The cameras in use. Empty when the box has none.
  List<_izxhluwy.CameraStatus> cameras;

  /// How many people have the page of the box open.
  int viewers;

  /// Returns a shallow copy of this [BoxStatus]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  BoxStatus copyWith({
    List<_izxhluwy.CameraStatus>? cameras,
    int? viewers,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'BoxStatus',
      'cameras': cameras.toJson(valueToJson: (v) => v.toJson()),
      'viewers': viewers,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'BoxStatus',
      'cameras': cameras.toJson(valueToJson: (v) => v.toJsonForProtocol()),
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
    required List<_izxhluwy.CameraStatus> cameras,
    required int viewers,
  }) : super._(
         cameras: cameras,
         viewers: viewers,
       );

  /// Returns a shallow copy of this [BoxStatus]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  BoxStatus copyWith({
    List<_izxhluwy.CameraStatus>? cameras,
    int? viewers,
  }) {
    return BoxStatus(
      cameras: cameras ?? this.cameras.map((e0) => e0.copyWith()).toList(),
      viewers: viewers ?? this.viewers,
    );
  }
}
