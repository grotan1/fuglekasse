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

/// A still picture, or a picture from a video clip, as visitors see it.
abstract class Picture
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Picture._({
    required this.key,
    required this.takenAt,
    required this.url,
    required this.thumbnailUrl,
    required this.isMotion,
    required this.cameraName,
    this.videoUrl,
    this.videoSeconds,
  });

  factory Picture({
    required _isc.UuidValue key,
    required DateTime takenAt,
    required String url,
    required String thumbnailUrl,
    required bool isMotion,
    required String cameraName,
    String? videoUrl,
    int? videoSeconds,
  }) = _PictureImpl;

  factory Picture.fromJson(Map<String, dynamic> jsonSerialization) {
    return Picture(
      key: _isc.UuidValueJsonExtension.fromJson(jsonSerialization['key']),
      takenAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['takenAt'],
      ),
      url: jsonSerialization['url'] as String,
      thumbnailUrl: jsonSerialization['thumbnailUrl'] as String,
      isMotion: _isc.BoolJsonExtension.fromJson(jsonSerialization['isMotion']),
      cameraName: jsonSerialization['cameraName'] as String,
      videoUrl: jsonSerialization['videoUrl'] as String?,
      videoSeconds: jsonSerialization['videoSeconds'] as int?,
    );
  }

  /// Tells the server which picture or clip it is.
  _isc.UuidValue key;

  DateTime takenAt;

  String url;

  String thumbnailUrl;

  /// Whether it was taken because something moved.
  bool isMotion;

  /// The name of the camera that took it.
  String cameraName;

  /// Where the clip is. Null for a still picture.
  String? videoUrl;

  /// How long the clip is.
  int? videoSeconds;

  /// Returns a shallow copy of this [Picture]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Picture copyWith({
    _isc.UuidValue? key,
    DateTime? takenAt,
    String? url,
    String? thumbnailUrl,
    bool? isMotion,
    String? cameraName,
    String? videoUrl,
    int? videoSeconds,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Picture',
      'key': key.toJson(),
      'takenAt': takenAt.toJson(),
      'url': url,
      'thumbnailUrl': thumbnailUrl,
      'isMotion': isMotion,
      'cameraName': cameraName,
      if (videoUrl != null) 'videoUrl': videoUrl,
      if (videoSeconds != null) 'videoSeconds': videoSeconds,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Picture',
      'key': key.toJson(),
      'takenAt': takenAt.toJson(),
      'url': url,
      'thumbnailUrl': thumbnailUrl,
      'isMotion': isMotion,
      'cameraName': cameraName,
      if (videoUrl != null) 'videoUrl': videoUrl,
      if (videoSeconds != null) 'videoSeconds': videoSeconds,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PictureImpl extends Picture {
  _PictureImpl({
    required _isc.UuidValue key,
    required DateTime takenAt,
    required String url,
    required String thumbnailUrl,
    required bool isMotion,
    required String cameraName,
    String? videoUrl,
    int? videoSeconds,
  }) : super._(
         key: key,
         takenAt: takenAt,
         url: url,
         thumbnailUrl: thumbnailUrl,
         isMotion: isMotion,
         cameraName: cameraName,
         videoUrl: videoUrl,
         videoSeconds: videoSeconds,
       );

  /// Returns a shallow copy of this [Picture]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Picture copyWith({
    _isc.UuidValue? key,
    DateTime? takenAt,
    String? url,
    String? thumbnailUrl,
    bool? isMotion,
    String? cameraName,
    Object? videoUrl = _Undefined,
    Object? videoSeconds = _Undefined,
  }) {
    return Picture(
      key: key ?? this.key,
      takenAt: takenAt ?? this.takenAt,
      url: url ?? this.url,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      isMotion: isMotion ?? this.isMotion,
      cameraName: cameraName ?? this.cameraName,
      videoUrl: videoUrl is String? ? videoUrl : this.videoUrl,
      videoSeconds: videoSeconds is int? ? videoSeconds : this.videoSeconds,
    );
  }
}
