import 'package:serverpod/serverpod.dart';

import '../birdhouses/birdhouse_access.dart';
import '../birdhouses/private_address.dart';
import '../pictures/picture_route.dart';
import '../pictures/picture_store.dart';

/// Sends video clips and their pictures to those who may see the box they are
/// from.
class ClipRoute extends Route {
  ClipRoute(this._store) : super(path: '/:file');

  static final _fileName = RegExp(
    r'^([0-9a-f-]{36})(?:(-medium|-small)\.jpg|\.mp4)$',
  );

  final PictureStore _store;

  @override
  Future<Result> handleCall(Session session, Request request) async {
    final name = _fileName.firstMatch(request.rawPathParameters[#file] ?? '');
    if (name == null || !Uuid.isValidUUID(fromString: name[1]!)) {
      return notAvailable();
    }
    final clip = await BirdhouseAccess.findVisibleClip(
      session,
      UuidValue.fromString(name[1]!),
      access: accessIn(request.url.query),
    );
    if (clip == null) return notAvailable();

    if (name[2] case final ending?) {
      final size = PictureSize.values.firstWhere((s) => s.ending == ending);
      return jpegAnswer(await _store.readClipPicture(clip, size));
    }
    final video = await _store.findClip(clip);
    if (video == null) return notAvailable();
    // Can send parts of the file, which browsers ask for. Safari plays nothing
    // without it.
    return StaticRoute.file(
      video,
      cacheControlFactory: (_, _) => onlyVisitorMayKeep,
    ).handleCall(session, request);
  }
}
