import 'package:serverpod/serverpod.dart';

extension RequiredPassword on Serverpod {
  /// A password that the server cannot work without.
  String requiredPassword(String name) =>
      getPassword(name) ??
      (throw StateError('The password "$name" is not set. See README.md.'));
}
