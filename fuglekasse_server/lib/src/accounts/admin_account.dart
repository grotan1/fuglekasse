import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';

import '../generated/protocol.dart';

/// The shortest password that the admin can have.
const _shortestPassword = 12;

/// Makes sure that the account from the passwords `adminEmail` and
/// `adminPassword` exists, and that nobody else is an admin.
///
/// The admin can choose another password on the admin page, and that one stays
/// when the server restarts. A new password in `adminPassword` replaces it, so
/// that somebody who has forgotten it can get in again. That also signs the
/// admin out everywhere.
Future<void> ensureAdminAccount(
  Session session, {
  required String email,
  required String password,
}) async {
  if (password.length < _shortestPassword) {
    throw ArgumentError(
      '"adminPassword" must have at least $_shortestPassword characters.',
    );
  }
  final AuthServices(:emailIdp, :authUsers, :tokenManager) =
      AuthServices.instance;
  final hashUtil = emailIdp.utils.hashUtil;

  await session.db.transaction((transaction) async {
    final usedLast = await AdminLogin.db.findFirstRow(
      session,
      orderBy: (t) => t.id,
      transaction: transaction,
    );
    final isNew =
        usedLast == null ||
        usedLast.email != email ||
        !await hashUtil.validateHashFromString(
          secret: password,
          hashString: usedLast.passwordHash,
        );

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
      // It is the same one if the server comes from a version that did not
      // remember what was used last.
      if (isNew &&
          !await hashUtil.validateHashFromString(
            secret: password,
            hashString: account.passwordHash,
          )) {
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
      // It lost this if another email was used for a while.
      await authUsers.update(
        session,
        authUserId: adminId,
        scopes: {Scope.admin},
        transaction: transaction,
      );
    }

    if (isNew) {
      final login = AdminLogin(
        id: usedLast?.id,
        email: email,
        passwordHash: await hashUtil.createHashFromString(secret: password),
      );
      if (usedLast == null) {
        await AdminLogin.db.insertRow(session, login, transaction: transaction);
      } else {
        await AdminLogin.db.updateRow(session, login, transaction: transaction);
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

/// Gives the admin who is signed in another password, and signs out every other
/// device. Throws [InvalidInputException] if [current] is not the password now.
Future<void> changeAdminPassword(
  Session session, {
  required String current,
  required String changed,
}) async {
  if (changed.length < _shortestPassword) {
    throw InvalidInputException(
      problem: InputProblem.newPasswordTooShort,
      lowest: _shortestPassword.toDouble(),
    );
  }
  final AuthServices(:emailIdp, :tokenManager) = AuthServices.instance;
  final user = session.authenticated!;
  final account = (await EmailAccount.db.findFirstRow(
    session,
    where: (t) => t.authUserId.equals(user.authUserId),
  ))!;
  try {
    // Counts wrong passwords together with those from the sign-in page.
    await emailIdp.utils.authentication.authenticate(
      session,
      email: account.email,
      password: current,
      transaction: null,
    );
  } on EmailAuthenticationInvalidCredentialsException {
    throw InvalidInputException(problem: InputProblem.currentPasswordWrong);
  } on EmailAuthenticationTooManyAttemptsException {
    throw InvalidInputException(problem: InputProblem.tooManyPasswords);
  }

  await session.db.transaction((transaction) async {
    await emailIdp.admin.setPassword(
      session,
      email: account.email,
      password: changed,
      transaction: transaction,
    );
    for (final signIn in await tokenManager.listTokens(
      session,
      authUserId: user.authUserId,
      transaction: transaction,
    )) {
      if (signIn.tokenId == user.authId) continue;
      await tokenManager.revokeToken(
        session,
        tokenId: signIn.tokenId,
        transaction: transaction,
      );
    }
  });
}
