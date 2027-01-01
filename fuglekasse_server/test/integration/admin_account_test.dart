import 'package:fuglekasse_server/src/accounts/admin_account.dart';
import 'package:fuglekasse_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

const email = 'admin@example.com';
const fromSettings = 'from-the-settings';
const chosen = 'chosen by the admin';

void main() {
  // Signing in has a transaction inside another one, which cannot be rolled back.
  withServerpod('Given an admin account', rollbackDatabase: .disabled, (
    sessionBuilder,
    endpoints,
  ) {
    late Session session;

    Future<void> removeAccounts() async {
      await AuthUser.db.deleteWhere(session, where: (_) => Constant.bool(true));
      await AdminLogin.db.deleteWhere(
        session,
        where: (_) => Constant.bool(true),
      );
      await AuthServices.instance.emailIdp.admin.deleteFailedLoginAttempts(
        session,
        olderThan: Duration.zero,
      );
    }

    setUp(() async {
      session = sessionBuilder.build();
      AuthServices.set(
        tokenManagerBuilders: [JwtConfigFromPasswords()],
        identityProviderBuilders: [EmailIdpConfigFromPasswords()],
      );
      // Also those from a test that was stopped.
      await removeAccounts();
      await ensureAdminAccount(session, email: email, password: fromSettings);
    });
    tearDown(removeAccounts);

    Future<AuthSuccess> signIn(String password, {String email = email}) =>
        endpoints.account.signIn(
          sessionBuilder,
          email: email,
          password: password,
        );
    final refused = throwsA(isA<EmailAccountLoginException>());

    /// The calls that the device with this sign-in makes.
    Future<TestSessionBuilder> device(AuthSuccess signedIn) async {
      final user = (await AuthServices.instance.tokenManager.validateToken(
        session,
        signedIn.token,
      ))!;
      return sessionBuilder.copyWith(
        authentication: AuthenticationOverride.authenticationInfo(
          user.userIdentifier,
          user.scopes,
          authId: user.authId,
        ),
      );
    }

    Future<int> signIns(AuthSuccess signedIn) async =>
        (await AuthServices.instance.tokenManager.listTokens(
          session,
          authUserId: signedIn.authUserId,
        )).length;

    Future<void> change({
      String current = fromSettings,
      String changed = chosen,
    }) async => endpoints.admin.changePassword(
      await device(await signIn(fromSettings)),
      current: current,
      changed: changed,
    );

    test('the admin can choose another password', () async {
      await change();
      await expectLater(signIn(fromSettings), refused);
      expect((await signIn(chosen)).scopeNames, {Scope.admin.name});
    });

    test('only the device that changed it stays signed in', () async {
      await signIn(fromSettings);
      final here = await signIn(fromSettings);
      expect(await signIns(here), 2);
      await endpoints.admin.changePassword(
        await device(here),
        current: fromSettings,
        changed: chosen,
      );
      expect(await signIns(here), 1);
      expect(
        (await AuthServices.instance.tokenManager.listTokens(
          session,
          authUserId: here.authUserId,
        )).single.tokenId,
        (await AuthServices.instance.tokenManager.validateToken(
          session,
          here.token,
        ))!.authId,
      );
    });

    test('a wrong or short password changes nothing', () async {
      Matcher problem(InputProblem problem) => throwsA(
        isA<InvalidInputException>().having((e) => e.problem, '', problem),
      );
      await expectLater(
        change(current: 'not the password'),
        problem(InputProblem.currentPasswordWrong),
      );
      await expectLater(
        change(changed: 'too short'),
        problem(InputProblem.newPasswordTooShort),
      );
      await signIn(fromSettings);
    });

    test('the chosen password stays when the server restarts', () async {
      await change();
      final here = await signIn(chosen);
      await ensureAdminAccount(session, email: email, password: fromSettings);
      expect(await signIns(here), 2, reason: 'nobody is signed out');
      await signIn(chosen);
      await expectLater(signIn(fromSettings), refused);
    });

    test('a new password in the settings replaces the chosen one', () async {
      await change();
      final here = await signIn(chosen);
      await ensureAdminAccount(session, email: email, password: 'new-settings');
      expect(await signIns(here), 0);
      await expectLater(signIn(chosen), refused);
      await signIn('new-settings');
    });

    test('a server that did not remember the last one goes on', () async {
      final here = await signIn(fromSettings);
      await AdminLogin.db.deleteWhere(
        session,
        where: (_) => Constant.bool(true),
      );
      await ensureAdminAccount(session, email: email, password: fromSettings);
      expect(await signIns(here), 1, reason: 'nobody is signed out');
      await change();
      await ensureAdminAccount(session, email: email, password: fromSettings);
      await signIn(chosen);
    });

    test('another email and back again works', () async {
      await change();
      const other = 'other@example.com';
      await ensureAdminAccount(session, email: other, password: fromSettings);
      expect((await signIn(fromSettings, email: other)).scopeNames, isNotEmpty);
      expect((await signIn(chosen)).scopeNames, isEmpty);
      await ensureAdminAccount(session, email: email, password: fromSettings);
      expect((await signIn(fromSettings)).scopeNames, {Scope.admin.name});
      await expectLater(signIn(chosen), refused);
    });
  });
}
