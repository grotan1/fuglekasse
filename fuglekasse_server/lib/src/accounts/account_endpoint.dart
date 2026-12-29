import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';

/// Sign-in for existing accounts.
///
/// This is on purpose not one of Serverpod's ready-made email endpoints. Those
/// also let anyone register an account.
class AccountEndpoint extends Endpoint {
  /// Throws [EmailAccountLoginException] if the login is wrong, or after too
  /// many attempts.
  @unauthenticatedClientCall
  Future<AuthSuccess> signIn(
    Session session, {
    required String email,
    required String password,
  }) => AuthServices.instance.emailIdp.login(
    session,
    email: email,
    password: password,
  );
}
