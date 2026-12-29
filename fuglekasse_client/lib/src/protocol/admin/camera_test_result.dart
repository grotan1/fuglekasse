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
import 'dart:typed_data' as _idt;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import '../admin/camera_problem.dart' as _ivw43k2x;

/// The result of trying a camera before it is saved.
abstract class CameraTestResult
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CameraTestResult._({
    this.problem,
    this.picture,
    this.codec,
    this.width,
    this.height,
    bool? hasAudio,
  }) : hasAudio = hasAudio ?? false;

  factory CameraTestResult({
    _ivw43k2x.CameraProblem? problem,
    _idt.ByteData? picture,
    String? codec,
    int? width,
    int? height,
    bool? hasAudio,
  }) = _CameraTestResultImpl;

  factory CameraTestResult.fromJson(Map<String, dynamic> jsonSerialization) {
    return CameraTestResult(
      problem: jsonSerialization['problem'] == null
          ? null
          : _ivw43k2x.CameraProblem.fromJson(
              (jsonSerialization['problem'] as String),
            ),
      picture: jsonSerialization['picture'] == null
          ? null
          : _isc.ByteDataJsonExtension.fromJson(jsonSerialization['picture']),
      codec: jsonSerialization['codec'] as String?,
      width: jsonSerialization['width'] as int?,
      height: jsonSerialization['height'] as int?,
      hasAudio: jsonSerialization['hasAudio'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['hasAudio']),
    );
  }

  /// Null when it works.
  _ivw43k2x.CameraProblem? problem;

  /// A JPEG picture from the camera.
  _idt.ByteData? picture;

  /// The video format, for example h264.
  String? codec;

  int? width;

  int? height;

  /// Whether the camera also sends sound, which viewers would hear.
  bool hasAudio;

  /// Returns a shallow copy of this [CameraTestResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CameraTestResult copyWith({
    _ivw43k2x.CameraProblem? problem,
    _idt.ByteData? picture,
    String? codec,
    int? width,
    int? height,
    bool? hasAudio,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CameraTestResult',
      if (problem != null) 'problem': problem?.toJson(),
      if (picture != null) 'picture': picture?.toJson(),
      if (codec != null) 'codec': codec,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      'hasAudio': hasAudio,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CameraTestResult',
      if (problem != null) 'problem': problem?.toJson(),
      if (picture != null) 'picture': picture?.toJson(),
      if (codec != null) 'codec': codec,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      'hasAudio': hasAudio,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CameraTestResultImpl extends CameraTestResult {
  _CameraTestResultImpl({
    _ivw43k2x.CameraProblem? problem,
    _idt.ByteData? picture,
    String? codec,
    int? width,
    int? height,
    bool? hasAudio,
  }) : super._(
         problem: problem,
         picture: picture,
         codec: codec,
         width: width,
         height: height,
         hasAudio: hasAudio,
       );

  /// Returns a shallow copy of this [CameraTestResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CameraTestResult copyWith({
    Object? problem = _Undefined,
    Object? picture = _Undefined,
    Object? codec = _Undefined,
    Object? width = _Undefined,
    Object? height = _Undefined,
    bool? hasAudio,
  }) {
    return CameraTestResult(
      problem: problem is _ivw43k2x.CameraProblem? ? problem : this.problem,
      picture: picture is _idt.ByteData? ? picture : this.picture?.clone(),
      codec: codec is String? ? codec : this.codec,
      width: width is int? ? width : this.width,
      height: height is int? ? height : this.height,
      hasAudio: hasAudio ?? this.hasAudio,
    );
  }
}
