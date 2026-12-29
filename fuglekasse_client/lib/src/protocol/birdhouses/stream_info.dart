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

/// What a player needs to show live video.
abstract class StreamInfo
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  StreamInfo._({required this.hlsUrl});

  factory StreamInfo({required String hlsUrl}) = _StreamInfoImpl;

  factory StreamInfo.fromJson(Map<String, dynamic> jsonSerialization) {
    return StreamInfo(hlsUrl: jsonSerialization['hlsUrl'] as String);
  }

  /// Address of the HLS playlist.
  String hlsUrl;

  /// Returns a shallow copy of this [StreamInfo]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  StreamInfo copyWith({String? hlsUrl});
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'StreamInfo',
      'hlsUrl': hlsUrl,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'StreamInfo',
      'hlsUrl': hlsUrl,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _StreamInfoImpl extends StreamInfo {
  _StreamInfoImpl({required String hlsUrl}) : super._(hlsUrl: hlsUrl);

  /// Returns a shallow copy of this [StreamInfo]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  StreamInfo copyWith({String? hlsUrl}) {
    return StreamInfo(hlsUrl: hlsUrl ?? this.hlsUrl);
  }
}
