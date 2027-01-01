import 'package:serverpod/serverpod.dart';

import '../birdhouses/birdhouse_access.dart';
import 'picture_store.dart';

/// Sends picture files to those who may see the box they are from.
class PictureRoute extends Route {
  PictureRoute(this._store) : super(path: '/:file');

  static final _fileName = RegExp(r'^([0-9a-f-]{36})(-medium|-small)?\.jpg$');

  final PictureStore _store;

  /// The same answer whether the picture is hidden or does not exist. Not 404,
  /// because the web app's route replaces that with the start page.
  static Response _notAvailable() => Response(410);

  @override
  Future<Result> handleCall(Session session, Request request) async {
    final name = _fileName.firstMatch(request.rawPathParameters[#file] ?? '');
    if (name == null || !Uuid.isValidUUID(fromString: name[1]!)) {
      return _notAvailable();
    }
    final snapshot = await BirdhouseAccess.findVisibleSnapshot(
      session,
      UuidValue.fromString(name[1]!),
    );
    if (snapshot == null) return _notAvailable();

    final size = PictureSize.values.firstWhere(
      (size) => size.ending == (name[2] ?? ''),
    );
    final picture =
        await _store.read(snapshot, size: size) ??
        // Older pictures were not saved in this size.
        (size == PictureSize.medium ? await _store.read(snapshot) : null);
    if (picture == null) return _notAvailable();
    return Response.ok(
      body: Body.fromData(
        picture,
        mimeType: MimeType.parse('image/jpeg'),
      ),
      headers: Headers.build((headers) {
        // A picture never changes, but only the visitor's own browser may keep
        // it, since the box can be made private.
        headers.cacheControl = CacheControlHeader(
          privateCache: true,
          maxAge: 3600,
        );
      }),
    );
  }
}
