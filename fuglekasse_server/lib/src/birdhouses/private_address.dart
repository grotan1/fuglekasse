import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

import '../cameras/stream_password.dart';
import '../generated/protocol.dart';
import '../required_password.dart';

const _parameter = 'access';

/// What to put after the question mark in an address, to give [access].
Map<String, String>? accessQuery(String? access) =>
    access == null ? null : {_parameter: access};

/// The access in what came after the question mark in an address, if any.
String? accessIn(String query) {
  try {
    return Uri.splitQueryString(query)[_parameter];
  } on ArgumentError {
    return null;
  } on FormatException {
    // Strangers can write anything there.
    return null;
  }
}

/// What can be fetched from a box with nothing but its address. Browsers do not
/// tell who is signed in when they fetch a picture or a video.
String pictureName(UuidValue fileKey) => 'picture:$fileKey';
String clipName(UuidValue fileKey) => 'clip:$fileKey';
String streamName(String streamPath) => 'stream:$streamPath';

/// What to add to the address of [name] when the admin who is signed in looks
/// at [box], or null if it is public and nothing is needed.
String? accessTo(Session session, Birdhouse box, String name) {
  final signInId = session.authenticated?.authId;
  if (box.visibility == BirdhouseVisibility.public || signInId == null) {
    return null;
  }
  return makeAccess(_password(session), signInId, name, now: DateTime.now());
}

/// Whether [access] is from [accessTo] for the same [name], and the admin has
/// not signed out since.
Future<bool> givesAccess(Session session, String? access, String name) async {
  if (access == null) return false;
  final signInId = readAccess(
    _password(session),
    access,
    name,
    now: DateTime.now(),
  );
  if (signInId == null) return false;
  final signIns = await AuthServices.instance.tokenManager.listTokens(
    session,
    authUserId: null,
  );
  return signIns.any(
    (signIn) =>
        signIn.tokenId == signInId && signIn.scopes.contains(Scope.admin),
  );
}

/// Access to [name] for one sign-in, until the end of the next day.
///
/// It is the same all day, so that the browser can keep the pictures.
String makeAccess(
  String password,
  String signInId,
  String name, {
  required DateTime now,
}) => _signed(password, signInId, _day(now) + 1, name);

/// The sign-in that [access] was made for, or null if it is not for [name], is
/// too old or was not made here.
String? readAccess(
  String password,
  String access,
  String name, {
  required DateTime now,
}) {
  final parts = access.split('.');
  if (parts.length != 3) return null;
  final lastDay = int.tryParse(parts[1]);
  if (lastDay == null || lastDay < _day(now)) return null;
  return samePassword(access, _signed(password, parts[0], lastDay, name))
      ? parts[0]
      : null;
}

String _signed(String password, String signInId, int lastDay, String name) =>
    '$signInId.$lastDay.'
    '${signature(password, 'access:$signInId:$lastDay:$name')}';

int _day(DateTime time) =>
    time.millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;

String _password(Session session) =>
    session.serverpod.requiredPassword('mediaMtxPassword');
