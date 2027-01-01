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
import '../diary/diary_kind.dart' as _ijtt5r4z;
import '../pictures/picture.dart' as _in8i8ppx;

/// Something that happened in a box, as visitors see it.
abstract class DiaryNote
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  DiaryNote._({
    required this.id,
    required this.kind,
    required this.happenedAt,
    this.note,
    this.picture,
    this.cameraId,
  });

  factory DiaryNote({
    required int id,
    required _ijtt5r4z.DiaryKind kind,
    required DateTime happenedAt,
    String? note,
    _in8i8ppx.Picture? picture,
    int? cameraId,
  }) = _DiaryNoteImpl;

  factory DiaryNote.fromJson(Map<String, dynamic> jsonSerialization) {
    return DiaryNote(
      id: jsonSerialization['id'] as int,
      kind: _ijtt5r4z.DiaryKind.fromJson((jsonSerialization['kind'] as String)),
      happenedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['happenedAt'],
      ),
      note: jsonSerialization['note'] as String?,
      picture: jsonSerialization['picture'] == null
          ? null
          : _i34jn2s1.Protocol().deserialize<_in8i8ppx.Picture>(
              jsonSerialization['picture'],
            ),
      cameraId: jsonSerialization['cameraId'] as int?,
    );
  }

  int id;

  _ijtt5r4z.DiaryKind kind;

  DateTime happenedAt;

  String? note;

  /// Null if it has been deleted.
  _in8i8ppx.Picture? picture;

  /// The camera that took it.
  int? cameraId;

  /// Returns a shallow copy of this [DiaryNote]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  DiaryNote copyWith({
    int? id,
    _ijtt5r4z.DiaryKind? kind,
    DateTime? happenedAt,
    String? note,
    _in8i8ppx.Picture? picture = const _UndefinedDiaryNote$picture(),
    int? cameraId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'DiaryNote',
      'id': id,
      'kind': kind.toJson(),
      'happenedAt': happenedAt.toJson(),
      if (note != null) 'note': note,
      if (picture != null) 'picture': picture?.toJson(),
      if (cameraId != null) 'cameraId': cameraId,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'DiaryNote',
      'id': id,
      'kind': kind.toJson(),
      'happenedAt': happenedAt.toJson(),
      if (note != null) 'note': note,
      if (picture != null) 'picture': picture?.toJsonForProtocol(),
      if (cameraId != null) 'cameraId': cameraId,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedDiaryNote$picture extends _isc.UndefinedSentinel
    implements _in8i8ppx.Picture {
  const _UndefinedDiaryNote$picture();
}

class _DiaryNoteImpl extends DiaryNote {
  _DiaryNoteImpl({
    required int id,
    required _ijtt5r4z.DiaryKind kind,
    required DateTime happenedAt,
    String? note,
    _in8i8ppx.Picture? picture,
    int? cameraId,
  }) : super._(
         id: id,
         kind: kind,
         happenedAt: happenedAt,
         note: note,
         picture: picture,
         cameraId: cameraId,
       );

  /// Returns a shallow copy of this [DiaryNote]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  DiaryNote copyWith({
    int? id,
    _ijtt5r4z.DiaryKind? kind,
    DateTime? happenedAt,
    Object? note = _Undefined,
    _in8i8ppx.Picture? picture = const _UndefinedDiaryNote$picture(),
    Object? cameraId = _Undefined,
  }) {
    return DiaryNote(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      happenedAt: happenedAt ?? this.happenedAt,
      note: note is String? ? note : this.note,
      picture: picture is _isc.UndefinedSentinel
          ? this.picture?.copyWith()
          : picture,
      cameraId: cameraId is int? ? cameraId : this.cameraId,
    );
  }
}
