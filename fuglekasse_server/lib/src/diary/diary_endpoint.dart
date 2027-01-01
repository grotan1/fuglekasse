import 'package:serverpod/serverpod.dart';

import '../birdhouses/birdhouse_access.dart';
import '../generated/protocol.dart';
import '../pictures/picture_address.dart';

/// What has happened in a box, for visitors. Changed in [AdminEndpoint].
class DiaryEndpoint extends Endpoint {
  /// Newest first. Empty if the caller may not see the box.
  Future<List<DiaryNote>> list(Session session, String slug) async {
    final birdhouse = await BirdhouseAccess.findVisible(session, slug);
    if (birdhouse == null) return [];

    final entries = await DiaryEntry.db.find(
      session,
      where: (t) => t.birdhouseId.equals(birdhouse.id!),
      orderBy: (t) => t.happenedAt.desc(),
      include: DiaryEntry.include(
        snapshot: Snapshot.include(camera: Camera.include()),
        clip: Clip.include(camera: Camera.include()),
      ),
    );
    return [
      for (final DiaryEntry(:snapshot, :clip, :id, :kind, :happenedAt, :note)
          in entries)
        DiaryNote(
          id: id!,
          kind: kind,
          happenedAt: happenedAt,
          note: note,
          picture: snapshot != null
              ? pictureOf(session, birdhouse, snapshot)
              : clip != null
              ? pictureOfClip(session, birdhouse, clip)
              : null,
          cameraId: snapshot?.cameraId ?? clip?.cameraId,
        ),
    ];
  }
}
