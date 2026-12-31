import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

/// Makes signing out work at once.
///
/// The token that the web page sends with each call is valid for some minutes,
/// also after the user has signed out. This looks up whether the sign-in it
/// belongs to still exists. Must be used after `initializeAuthServices`.
void refuseSignedOutTokens(Serverpod pod) {
  final checkToken = pod.authenticationHandler!;
  pod.authenticationHandler = (session, token) async {
    final user = await checkToken(session, token);
    if (user == null) return null;
    final signIns = await AuthServices.instance.tokenManager.listTokens(
      session,
      authUserId: user.authUserId,
    );
    return signIns.any((signIn) => signIn.tokenId == user.authId) ? user : null;
  };
}
