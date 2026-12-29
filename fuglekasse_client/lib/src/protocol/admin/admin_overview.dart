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
import '../admin/admin_birdhouse.dart' as _iv4bplfv;

/// Everything on the admin page.
abstract class AdminOverview
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AdminOverview._({
    required this.boxes,
    required this.videoServerOnline,
  });

  factory AdminOverview({
    required List<_iv4bplfv.AdminBirdhouse> boxes,
    required bool videoServerOnline,
  }) = _AdminOverviewImpl;

  factory AdminOverview.fromJson(Map<String, dynamic> jsonSerialization) {
    return AdminOverview(
      boxes: _i34jn2s1.Protocol().deserialize<List<_iv4bplfv.AdminBirdhouse>>(
        jsonSerialization['boxes'],
      ),
      videoServerOnline: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['videoServerOnline'],
      ),
    );
  }

  List<_iv4bplfv.AdminBirdhouse> boxes;

  /// False when the server cannot reach MediaMTX.
  bool videoServerOnline;

  /// Returns a shallow copy of this [AdminOverview]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AdminOverview copyWith({
    List<_iv4bplfv.AdminBirdhouse>? boxes,
    bool? videoServerOnline,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AdminOverview',
      'boxes': boxes.toJson(valueToJson: (v) => v.toJson()),
      'videoServerOnline': videoServerOnline,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AdminOverview',
      'boxes': boxes.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'videoServerOnline': videoServerOnline,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _AdminOverviewImpl extends AdminOverview {
  _AdminOverviewImpl({
    required List<_iv4bplfv.AdminBirdhouse> boxes,
    required bool videoServerOnline,
  }) : super._(
         boxes: boxes,
         videoServerOnline: videoServerOnline,
       );

  /// Returns a shallow copy of this [AdminOverview]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AdminOverview copyWith({
    List<_iv4bplfv.AdminBirdhouse>? boxes,
    bool? videoServerOnline,
  }) {
    return AdminOverview(
      boxes: boxes ?? this.boxes.map((e0) => e0.copyWith()).toList(),
      videoServerOnline: videoServerOnline ?? this.videoServerOnline,
    );
  }
}
