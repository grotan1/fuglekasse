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
import '../birdhouses/birdhouse.dart' as _ixysaedd;
import '../pictures/picture.dart' as _in8i8ppx;

/// A bird box in the list of boxes.
abstract class BirdhouseSummary
    implements _is.SerializableModel, _is.ProtocolSerialization {
  BirdhouseSummary._({
    required this.birdhouse,
    required this.hasCamera,
    required this.online,
    this.picture,
  });

  factory BirdhouseSummary({
    required _ixysaedd.Birdhouse birdhouse,
    required bool hasCamera,
    required bool online,
    _in8i8ppx.Picture? picture,
  }) = _BirdhouseSummaryImpl;

  factory BirdhouseSummary.fromJson(Map<String, dynamic> jsonSerialization) {
    return BirdhouseSummary(
      birdhouse: _iydbflsq.Protocol().deserialize<_ixysaedd.Birdhouse>(
        jsonSerialization['birdhouse'],
      ),
      hasCamera: _is.BoolJsonExtension.fromJson(jsonSerialization['hasCamera']),
      online: _is.BoolJsonExtension.fromJson(jsonSerialization['online']),
      picture: jsonSerialization['picture'] == null
          ? null
          : _iydbflsq.Protocol().deserialize<_in8i8ppx.Picture>(
              jsonSerialization['picture'],
            ),
    );
  }

  _ixysaedd.Birdhouse birdhouse;

  bool hasCamera;

  /// Whether any of its cameras send video.
  bool online;

  /// The newest picture, if there is one.
  _in8i8ppx.Picture? picture;

  /// Returns a shallow copy of this [BirdhouseSummary]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  BirdhouseSummary copyWith({
    _ixysaedd.Birdhouse? birdhouse,
    bool? hasCamera,
    bool? online,
    _in8i8ppx.Picture? picture = const _UndefinedBirdhouseSummary$picture(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'BirdhouseSummary',
      'birdhouse': birdhouse.toJson(),
      'hasCamera': hasCamera,
      'online': online,
      if (picture != null) 'picture': picture?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'BirdhouseSummary',
      'birdhouse': birdhouse.toJsonForProtocol(),
      'hasCamera': hasCamera,
      'online': online,
      if (picture != null) 'picture': picture?.toJsonForProtocol(),
    };
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _UndefinedBirdhouseSummary$picture extends _is.UndefinedSentinel
    implements _in8i8ppx.Picture {
  const _UndefinedBirdhouseSummary$picture();
}

class _BirdhouseSummaryImpl extends BirdhouseSummary {
  _BirdhouseSummaryImpl({
    required _ixysaedd.Birdhouse birdhouse,
    required bool hasCamera,
    required bool online,
    _in8i8ppx.Picture? picture,
  }) : super._(
         birdhouse: birdhouse,
         hasCamera: hasCamera,
         online: online,
         picture: picture,
       );

  /// Returns a shallow copy of this [BirdhouseSummary]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  BirdhouseSummary copyWith({
    _ixysaedd.Birdhouse? birdhouse,
    bool? hasCamera,
    bool? online,
    _in8i8ppx.Picture? picture = const _UndefinedBirdhouseSummary$picture(),
  }) {
    return BirdhouseSummary(
      birdhouse: birdhouse ?? this.birdhouse.copyWith(),
      hasCamera: hasCamera ?? this.hasCamera,
      online: online ?? this.online,
      picture: picture is _is.UndefinedSentinel
          ? this.picture?.copyWith()
          : picture,
    );
  }
}
