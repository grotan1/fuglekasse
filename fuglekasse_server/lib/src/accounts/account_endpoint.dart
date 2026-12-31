import 'dart:async';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';

/// Sign-in for existing accounts.
///
/// This is on purpose not one of Serverpod's ready-made email endpoints. Those
/// also let anyone register an account.
class AccountEndpoint extends Endpoint {
  static Future<void> _previous = Future.value();

  /// How long a refused sign-in takes. A wrong password for an email that has an
  /// account takes longer to check, and that must not show.
  static const _refusalTime = Duration(milliseconds: 400);

  /// Throws [EmailAccountLoginException] if the login is wrong, or after too
  /// many attempts.
  @unauthenticatedClientCall
  Future<AuthSuccess> signIn(
    Session session, {
    required String email,
    required String password,
  }) async {
    // PostgreSQL fails on text with a zero character in it.
    if (email.contains('\x00')) {
      throw EmailAccountLoginException(
        reason: EmailAccountLoginExceptionReason.invalidCredentials,
      );
    }
    // One at a time. Each uses two database connections, so many at once would
    // take them all and then wait for each other.
    final turn = _previous;
    final done = Completer<void>();
    _previous = done.future;
    await turn;
    final spent = Stopwatch()..start();
    try {
      return await AuthServices.instance.emailIdp.login(
        session,
        email: email,
        password: password,
      );
    } on EmailAccountLoginException {
      done.complete();
      await Future<void>.delayed(_refusalTime - spent.elapsed);
      rethrow;
    } finally {
      if (!done.isCompleted) done.complete();
    }
  }
}
