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

/// How the connection to a mail server is encrypted.
enum MailSecurity implements _isc.SerializableModel {
  /// It starts without, and must change before anything is sent. Often port 587.
  startTls,

  /// From the start. Often port 465.
  tls,

  /// Not needed. Only for a mail server on the same network.
  none;

  static MailSecurity fromJson(String name) {
    switch (name) {
      case 'startTls':
        return MailSecurity.startTls;
      case 'tls':
        return MailSecurity.tls;
      case 'none':
        return MailSecurity.none;
      default:
        throw ArgumentError(
          'Value "$name" cannot be converted to "MailSecurity"',
        );
    }
  }

  @override
  String toJson() => name;

  @override
  String toString() => name;
}
