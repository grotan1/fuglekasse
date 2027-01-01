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

/// One picture in a time-lapse.
abstract class TimeLapseFrame
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  TimeLapseFrame._({
    required this.takenAt,
    required this.url,
  });

  factory TimeLapseFrame({
    required DateTime takenAt,
    required String url,
  }) = _TimeLapseFrameImpl;

  factory TimeLapseFrame.fromJson(Map<String, dynamic> jsonSerialization) {
    return TimeLapseFrame(
      takenAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['takenAt'],
      ),
      url: jsonSerialization['url'] as String,
    );
  }

  DateTime takenAt;

  String url;

  /// Returns a shallow copy of this [TimeLapseFrame]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  TimeLapseFrame copyWith({
    DateTime? takenAt,
    String? url,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TimeLapseFrame',
      'takenAt': takenAt.toJson(),
      'url': url,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TimeLapseFrame',
      'takenAt': takenAt.toJson(),
      'url': url,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _TimeLapseFrameImpl extends TimeLapseFrame {
  _TimeLapseFrameImpl({
    required DateTime takenAt,
    required String url,
  }) : super._(
         takenAt: takenAt,
         url: url,
       );

  /// Returns a shallow copy of this [TimeLapseFrame]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  TimeLapseFrame copyWith({
    DateTime? takenAt,
    String? url,
  }) {
    return TimeLapseFrame(
      takenAt: takenAt ?? this.takenAt,
      url: url ?? this.url,
    );
  }
}
