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
import '../admin/admin_camera.dart' as _idjmsg4a;
import '../birdhouses/birdhouse.dart' as _ixysaedd;

/// A bird box with its cameras, for the admin page.
abstract class AdminBirdhouse
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AdminBirdhouse._({
    required this.birdhouse,
    required this.cameras,
  });

  factory AdminBirdhouse({
    required _ixysaedd.Birdhouse birdhouse,
    required List<_idjmsg4a.AdminCamera> cameras,
  }) = _AdminBirdhouseImpl;

  factory AdminBirdhouse.fromJson(Map<String, dynamic> jsonSerialization) {
    return AdminBirdhouse(
      birdhouse: _i34jn2s1.Protocol().deserialize<_ixysaedd.Birdhouse>(
        jsonSerialization['birdhouse'],
      ),
      cameras: _i34jn2s1.Protocol().deserialize<List<_idjmsg4a.AdminCamera>>(
        jsonSerialization['cameras'],
      ),
    );
  }

  _ixysaedd.Birdhouse birdhouse;

  List<_idjmsg4a.AdminCamera> cameras;

  /// Returns a shallow copy of this [AdminBirdhouse]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AdminBirdhouse copyWith({
    _ixysaedd.Birdhouse? birdhouse,
    List<_idjmsg4a.AdminCamera>? cameras,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AdminBirdhouse',
      'birdhouse': birdhouse.toJson(),
      'cameras': cameras.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AdminBirdhouse',
      'birdhouse': birdhouse.toJsonForProtocol(),
      'cameras': cameras.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _AdminBirdhouseImpl extends AdminBirdhouse {
  _AdminBirdhouseImpl({
    required _ixysaedd.Birdhouse birdhouse,
    required List<_idjmsg4a.AdminCamera> cameras,
  }) : super._(
         birdhouse: birdhouse,
         cameras: cameras,
       );

  /// Returns a shallow copy of this [AdminBirdhouse]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AdminBirdhouse copyWith({
    _ixysaedd.Birdhouse? birdhouse,
    List<_idjmsg4a.AdminCamera>? cameras,
  }) {
    return AdminBirdhouse(
      birdhouse: birdhouse ?? this.birdhouse.copyWith(),
      cameras: cameras ?? this.cameras.map((e0) => e0.copyWith()).toList(),
    );
  }
}
