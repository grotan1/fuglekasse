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

/// The admin filled in something that cannot be saved.
abstract class InvalidInputException
    implements
        _isc.SerializableException,
        _isc.SerializableModel,
        _isc.ProtocolSerialization {
  InvalidInputException._({required this.message});

  factory InvalidInputException({required String message}) =
      _InvalidInputExceptionImpl;

  factory InvalidInputException.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return InvalidInputException(
      message: jsonSerialization['message'] as String,
    );
  }

  /// Can be shown as it is.
  String message;

  /// Returns a shallow copy of this [InvalidInputException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  InvalidInputException copyWith({String? message});
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'InvalidInputException',
      'message': message,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'InvalidInputException',
      'message': message,
    };
  }

  @override
  String toString() {
    return 'InvalidInputException(message: $message)';
  }
}

class _InvalidInputExceptionImpl extends InvalidInputException {
  _InvalidInputExceptionImpl({required String message})
    : super._(message: message);

  /// Returns a shallow copy of this [InvalidInputException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  InvalidInputException copyWith({String? message}) {
    return InvalidInputException(message: message ?? this.message);
  }
}
