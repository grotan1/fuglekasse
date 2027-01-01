import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';

import '../birdhouses/birdhouse_access.dart';
import '../birdhouses/private_address.dart';
import 'picture_store.dart';

/// The same answer whether something is hidden or does not exist. Not 404,
/// because the web app's route replaces that with the start page.
Response notAvailable() => Response(410);

/// A file never changes, but only the visitor's own browser may keep it, since
/// the box can be made private.
final onlyVisitorMayKeep = CacheControlHeader(privateCache: true, maxAge: 3600);

/// Sends [picture], or tells that it is not available if it is null.
Response jpegAnswer(Uint8List? picture) => picture == null
    ? notAvailable()
    : Response.ok(
        body: Body.fromData(picture, mimeType: MimeType.parse('image/jpeg')),
        headers: Headers.build((h) => h.cacheControl = onlyVisitorMayKeep),
      );

/// Sends picture files to those who may see the box they are from.
class PictureRoute extends Route {
  PictureRoute(this._store) : super(path: '/:file');

  static final _fileName = RegExp(r'^([0-9a-f-]{36})(-medium|-small)?\.jpg$');

  final PictureStore _store;

  @override
  Future<Result> handleCall(Session session, Request request) async {
    final name = _fileName.firstMatch(request.rawPathParameters[#file] ?? '');
    if (name == null || !Uuid.isValidUUID(fromString: name[1]!)) {
      return notAvailable();
    }
    final snapshot = await BirdhouseAccess.findVisibleSnapshot(
      session,
      UuidValue.fromString(name[1]!),
      access: accessIn(request.url.query),
    );
    if (snapshot == null) return notAvailable();

    final size = PictureSize.values.firstWhere(
      (size) => size.ending == (name[2] ?? ''),
    );
    return jpegAnswer(
      await _store.read(snapshot, size: size) ??
          // Older pictures were not saved in this size.
          (size == PictureSize.medium ? await _store.read(snapshot) : null),
    );
  }
}
