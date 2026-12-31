import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';

/// Sign-in for existing accounts.
///
/// This is on purpose not one of Serverpod's ready-made email endpoints. Those
/// also let anyone register an account.
class AccountEndpoint extends Endpoint {
  static Future<void> _previous = Future.value();

  /// Throws [EmailAccountLoginException] if the login is wrong, or after too
  /// many attempts.
  @unauthenticatedClientCall
  Future<AuthSuccess> signIn(
    Session session, {
    required String email,
    required String password,
  }) {
    // One at a time. Each uses two database connections, so many at once would
    // take them all and then wait for each other.
    final result = _previous.then(
      (_) => AuthServices.instance.emailIdp.login(
        session,
        email: email,
        password: password,
      ),
    );
    _previous = result.then((_) {}, onError: (_) {});
    return result;
  }
}
