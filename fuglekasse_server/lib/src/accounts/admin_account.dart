import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';

/// Makes sure that the account from the passwords `adminEmail` and
/// `adminPassword` exists, and that nobody else is an admin.
///
/// Change the password there and restart the server to replace it. That also
/// signs the admin out everywhere.
Future<void> ensureAdminAccount(
  Session session, {
  required String email,
  required String password,
}) async {
  if (password.length < 12) {
    throw ArgumentError('"adminPassword" must have at least 12 characters.');
  }
  final AuthServices(:emailIdp, :authUsers, :tokenManager) =
      AuthServices.instance;

  await session.db.transaction((transaction) async {
    final account = await emailIdp.admin.findAccount(
      session,
      email: email,
      transaction: transaction,
    );
    final UuidValue adminId;
    if (account == null) {
      final admin = await authUsers.create(
        session,
        scopes: {Scope.admin},
        transaction: transaction,
      );
      adminId = admin.id;
      await emailIdp.admin.createEmailAuthentication(
        session,
        authUserId: adminId,
        email: email,
        password: password,
        transaction: transaction,
      );
    } else {
      adminId = account.authUserId;
      final unchanged = await emailIdp.utils.hashUtil.validateHashFromString(
        secret: password,
        hashString: account.passwordHash,
      );
      if (!unchanged) {
        await emailIdp.admin.setPassword(
          session,
          email: email,
          password: password,
          transaction: transaction,
        );
        await tokenManager.revokeAllTokens(
          session,
          authUserId: adminId,
          transaction: transaction,
        );
      }
    }

    // An earlier admin account must stop working when the email is changed.
    for (final user in await authUsers.list(
      session,
      transaction: transaction,
    )) {
      final isAdmin = user.scopeNames.contains(Scope.admin.name);
      if (isAdmin && user.id != adminId) {
        await authUsers.update(
          session,
          authUserId: user.id,
          scopes: {},
          transaction: transaction,
        );
        await tokenManager.revokeAllTokens(
          session,
          authUserId: user.id,
          transaction: transaction,
        );
      }
    }
  });
}
