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

/// A video stream that a camera offers.
abstract class CameraStream
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CameraStream._({
    required this.url,
    required this.codec,
    required this.width,
    required this.height,
    this.frameRate,
  });

  factory CameraStream({
    required String url,
    required String codec,
    required int width,
    required int height,
    int? frameRate,
  }) = _CameraStreamImpl;

  factory CameraStream.fromJson(Map<String, dynamic> jsonSerialization) {
    return CameraStream(
      url: jsonSerialization['url'] as String,
      codec: jsonSerialization['codec'] as String,
      width: jsonSerialization['width'] as int,
      height: jsonSerialization['height'] as int,
      frameRate: jsonSerialization['frameRate'] as int?,
    );
  }

  /// RTSP address without username and password.
  String url;

  /// The video format, for example h264.
  String codec;

  int width;

  int height;

  /// Pictures per second.
  int? frameRate;

  /// Returns a shallow copy of this [CameraStream]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CameraStream copyWith({
    String? url,
    String? codec,
    int? width,
    int? height,
    int? frameRate,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CameraStream',
      'url': url,
      'codec': codec,
      'width': width,
      'height': height,
      if (frameRate != null) 'frameRate': frameRate,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CameraStream',
      'url': url,
      'codec': codec,
      'width': width,
      'height': height,
      if (frameRate != null) 'frameRate': frameRate,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CameraStreamImpl extends CameraStream {
  _CameraStreamImpl({
    required String url,
    required String codec,
    required int width,
    required int height,
    int? frameRate,
  }) : super._(
         url: url,
         codec: codec,
         width: width,
         height: height,
         frameRate: frameRate,
       );

  /// Returns a shallow copy of this [CameraStream]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CameraStream copyWith({
    String? url,
    String? codec,
    int? width,
    int? height,
    Object? frameRate = _Undefined,
  }) {
    return CameraStream(
      url: url ?? this.url,
      codec: codec ?? this.codec,
      width: width ?? this.width,
      height: height ?? this.height,
      frameRate: frameRate is int? ? frameRate : this.frameRate,
    );
  }
}
