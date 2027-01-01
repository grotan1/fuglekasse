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
import 'package:fuglekasse_server/src/generated/protocol.dart' as _iydbflsq;
import 'package:serverpod/serverpod.dart' as _is;
import '../history/day_camera.dart' as _irrp73ch;
import '../history/time_lapse_frame.dart' as _ivxslj4y;

/// What one camera saw during a day.
abstract class DayHistory
    implements _is.SerializableModel, _is.ProtocolSerialization {
  DayHistory._({
    required this.cameras,
    this.cameraId,
    required this.hours,
    required this.watchedMovement,
    required this.frames,
  });

  factory DayHistory({
    required List<_irrp73ch.DayCamera> cameras,
    int? cameraId,
    required List<int?> hours,
    required bool watchedMovement,
    required List<_ivxslj4y.TimeLapseFrame> frames,
  }) = _DayHistoryImpl;

  factory DayHistory.fromJson(Map<String, dynamic> jsonSerialization) {
    return DayHistory(
      cameras: _iydbflsq.Protocol().deserialize<List<_irrp73ch.DayCamera>>(
        jsonSerialization['cameras'],
      ),
      cameraId: jsonSerialization['cameraId'] as int?,
      hours: _iydbflsq.Protocol().deserialize<List<int?>>(
        jsonSerialization['hours'],
      ),
      watchedMovement: _is.BoolJsonExtension.fromJson(
        jsonSerialization['watchedMovement'],
      ),
      frames: _iydbflsq.Protocol().deserialize<List<_ivxslj4y.TimeLapseFrame>>(
        jsonSerialization['frames'],
      ),
    );
  }

  /// The cameras that have something from the day.
  List<_irrp73ch.DayCamera> cameras;

  /// The one that the rest is about. Null if there is nothing from the day.
  int? cameraId;

  /// How many minutes of each hour something moved, from the start of the day.
  /// Null for an hour without pictures, when the camera was probably off. Hours
  /// that have not come yet are left out.
  List<int?> hours;

  /// False if the camera did not look for movement.
  bool watchedMovement;

  /// Pictures for a time-lapse, the earliest first.
  List<_ivxslj4y.TimeLapseFrame> frames;

  /// Returns a shallow copy of this [DayHistory]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  DayHistory copyWith({
    List<_irrp73ch.DayCamera>? cameras,
    int? cameraId,
    List<int?>? hours,
    bool? watchedMovement,
    List<_ivxslj4y.TimeLapseFrame>? frames,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'DayHistory',
      'cameras': cameras.toJson(valueToJson: (v) => v.toJson()),
      if (cameraId != null) 'cameraId': cameraId,
      'hours': hours.toJson(),
      'watchedMovement': watchedMovement,
      'frames': frames.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'DayHistory',
      'cameras': cameras.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      if (cameraId != null) 'cameraId': cameraId,
      'hours': hours.toJson(),
      'watchedMovement': watchedMovement,
      'frames': frames.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _DayHistoryImpl extends DayHistory {
  _DayHistoryImpl({
    required List<_irrp73ch.DayCamera> cameras,
    int? cameraId,
    required List<int?> hours,
    required bool watchedMovement,
    required List<_ivxslj4y.TimeLapseFrame> frames,
  }) : super._(
         cameras: cameras,
         cameraId: cameraId,
         hours: hours,
         watchedMovement: watchedMovement,
         frames: frames,
       );

  /// Returns a shallow copy of this [DayHistory]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  DayHistory copyWith({
    List<_irrp73ch.DayCamera>? cameras,
    Object? cameraId = _Undefined,
    List<int?>? hours,
    bool? watchedMovement,
    List<_ivxslj4y.TimeLapseFrame>? frames,
  }) {
    return DayHistory(
      cameras: cameras ?? this.cameras.map((e0) => e0.copyWith()).toList(),
      cameraId: cameraId is int? ? cameraId : this.cameraId,
      hours: hours ?? this.hours.map((e0) => e0).toList(),
      watchedMovement: watchedMovement ?? this.watchedMovement,
      frames: frames ?? this.frames.map((e0) => e0.copyWith()).toList(),
    );
  }
}
