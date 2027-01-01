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

/// What happened in a box. The web app has a text for each.
enum DiaryKind implements _isc.SerializableModel {
  /// Birds build a nest.
  nest,
  firstEgg,

  /// More eggs, or how many there are.
  eggs,
  hatched,

  /// The young have left the box.
  fledged,
  visit,
  other;

  static DiaryKind fromJson(String name) {
    switch (name) {
      case 'nest':
        return DiaryKind.nest;
      case 'firstEgg':
        return DiaryKind.firstEgg;
      case 'eggs':
        return DiaryKind.eggs;
      case 'hatched':
        return DiaryKind.hatched;
      case 'fledged':
        return DiaryKind.fledged;
      case 'visit':
        return DiaryKind.visit;
      case 'other':
        return DiaryKind.other;
      default:
        throw ArgumentError('Value "$name" cannot be converted to "DiaryKind"');
    }
  }

  @override
  String toJson() => name;

  @override
  String toString() => name;
}
