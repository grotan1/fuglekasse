import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../pictures/picture_address.dart';
import 'birdhouse_access.dart';

/// Bird boxes for visitors.
class BirdhouseEndpoint extends Endpoint {
  /// All boxes the caller may see, sorted by name.
  Future<List<BirdhouseSummary>> list(Session session) async => [
    for (final box in await BirdhouseAccess.listVisible(session))
      await _summary(session, box),
  ];

  /// One box, or null if it does not exist or the caller may not see it.
  Future<Birdhouse?> getBySlug(Session session, String slug) =>
      BirdhouseAccess.findVisible(session, slug);

  Future<BirdhouseSummary> _summary(Session session, Birdhouse box) async {
    final cameras = await camerasInUse(session, box.id!);
    final newest = await Snapshot.db.findFirstRow(
      session,
      where: (t) => t.camera.birdhouseId.equals(box.id!),
      orderBy: (t) => t.takenAt.desc(),
      include: Snapshot.include(camera: Camera.include()),
    );
    return BirdhouseSummary(
      birdhouse: box,
      hasCamera: cameras.isNotEmpty,
      online: cameras.any((camera) => camera.online),
      picture: newest == null ? null : pictureOf(session, box, newest),
    );
  }
}
