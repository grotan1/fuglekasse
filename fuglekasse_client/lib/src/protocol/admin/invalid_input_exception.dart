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
import '../admin/input_problem.dart' as _ivl2ep6o;

/// The admin filled in something that cannot be saved.
abstract class InvalidInputException
    implements
        _isc.SerializableException,
        _isc.SerializableModel,
        _isc.ProtocolSerialization {
  InvalidInputException._({
    required this.problem,
    this.value,
    this.lowest,
    this.highest,
  });

  factory InvalidInputException({
    required _ivl2ep6o.InputProblem problem,
    String? value,
    double? lowest,
    double? highest,
  }) = _InvalidInputExceptionImpl;

  factory InvalidInputException.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return InvalidInputException(
      problem: _ivl2ep6o.InputProblem.fromJson(
        (jsonSerialization['problem'] as String),
      ),
      value: jsonSerialization['value'] as String?,
      lowest: (jsonSerialization['lowest'] as num?)?.toDouble(),
      highest: (jsonSerialization['highest'] as num?)?.toDouble(),
    );
  }

  _ivl2ep6o.InputProblem problem;

  /// The web address or folder that it is about.
  String? value;

  /// What a number must be between, when it is out of range.
  double? lowest;

  double? highest;

  /// Returns a shallow copy of this [InvalidInputException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  InvalidInputException copyWith({
    _ivl2ep6o.InputProblem? problem,
    String? value,
    double? lowest,
    double? highest,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'InvalidInputException',
      'problem': problem.toJson(),
      if (value != null) 'value': value,
      if (lowest != null) 'lowest': lowest,
      if (highest != null) 'highest': highest,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'InvalidInputException',
      'problem': problem.toJson(),
      if (value != null) 'value': value,
      if (lowest != null) 'lowest': lowest,
      if (highest != null) 'highest': highest,
    };
  }

  @override
  String toString() {
    return 'InvalidInputException(problem: $problem, value: $value, lowest: $lowest, highest: $highest)';
  }
}

class _Undefined {}

class _InvalidInputExceptionImpl extends InvalidInputException {
  _InvalidInputExceptionImpl({
    required _ivl2ep6o.InputProblem problem,
    String? value,
    double? lowest,
    double? highest,
  }) : super._(
         problem: problem,
         value: value,
         lowest: lowest,
         highest: highest,
       );

  /// Returns a shallow copy of this [InvalidInputException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  InvalidInputException copyWith({
    _ivl2ep6o.InputProblem? problem,
    Object? value = _Undefined,
    Object? lowest = _Undefined,
    Object? highest = _Undefined,
  }) {
    return InvalidInputException(
      problem: problem ?? this.problem,
      value: value is String? ? value : this.value,
      lowest: lowest is double? ? lowest : this.lowest,
      highest: highest is double? ? highest : this.highest,
    );
  }
}
