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

/// Why a camera could not be used.
enum CameraProblem implements _isc.SerializableModel {
  /// Nothing answers at the address.
  unreachable,

  /// Wrong username or password.
  unauthorized,

  /// The camera answers, but has no stream at this address.
  notFound,

  /// The camera answers, but no picture came.
  noVideo;

  static CameraProblem fromJson(String name) {
    switch (name) {
      case 'unreachable':
        return CameraProblem.unreachable;
      case 'unauthorized':
        return CameraProblem.unauthorized;
      case 'notFound':
        return CameraProblem.notFound;
      case 'noVideo':
        return CameraProblem.noVideo;
      default:
        throw ArgumentError(
          'Value "$name" cannot be converted to "CameraProblem"',
        );
    }
  }

  @override
  String toJson() => name;

  @override
  String toString() => name;
}
