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
import '../admin/camera_problem.dart' as _ivw43k2x;
import '../admin/camera_stream.dart' as _ip5s3keu;

/// The result of asking a camera which streams it has.
abstract class CameraStreamsResult
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CameraStreamsResult._({
    this.problem,
    required this.streams,
  });

  factory CameraStreamsResult({
    _ivw43k2x.CameraProblem? problem,
    required List<_ip5s3keu.CameraStream> streams,
  }) = _CameraStreamsResultImpl;

  factory CameraStreamsResult.fromJson(Map<String, dynamic> jsonSerialization) {
    return CameraStreamsResult(
      problem: jsonSerialization['problem'] == null
          ? null
          : _ivw43k2x.CameraProblem.fromJson(
              (jsonSerialization['problem'] as String),
            ),
      streams: _i34jn2s1.Protocol().deserialize<List<_ip5s3keu.CameraStream>>(
        jsonSerialization['streams'],
      ),
    );
  }

  /// Null when it answered.
  _ivw43k2x.CameraProblem? problem;

  /// The largest first.
  List<_ip5s3keu.CameraStream> streams;

  /// Returns a shallow copy of this [CameraStreamsResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CameraStreamsResult copyWith({
    _ivw43k2x.CameraProblem? problem,
    List<_ip5s3keu.CameraStream>? streams,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CameraStreamsResult',
      if (problem != null) 'problem': problem?.toJson(),
      'streams': streams.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CameraStreamsResult',
      if (problem != null) 'problem': problem?.toJson(),
      'streams': streams.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CameraStreamsResultImpl extends CameraStreamsResult {
  _CameraStreamsResultImpl({
    _ivw43k2x.CameraProblem? problem,
    required List<_ip5s3keu.CameraStream> streams,
  }) : super._(
         problem: problem,
         streams: streams,
       );

  /// Returns a shallow copy of this [CameraStreamsResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CameraStreamsResult copyWith({
    Object? problem = _Undefined,
    List<_ip5s3keu.CameraStream>? streams,
  }) {
    return CameraStreamsResult(
      problem: problem is _ivw43k2x.CameraProblem? ? problem : this.problem,
      streams: streams ?? this.streams.map((e0) => e0.copyWith()).toList(),
    );
  }
}
