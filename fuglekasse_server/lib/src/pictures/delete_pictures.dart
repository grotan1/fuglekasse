import 'package:serverpod/serverpod.dart';

import '../birdhouses/status_hub.dart';
import '../generated/protocol.dart';
import 'picture_store.dart';

/// Removes pictures with their files, and tells those who have the page of the
/// box open.
Future<void> deletePictures(
  Session session,
  PictureStore store,
  StatusHub hub,
  WhereExpressionBuilder<SnapshotTable> where,
) async {
  final removed = await Snapshot.db.deleteWhere(session, where: where);
  await _tellPages(session, hub, {for (final s in removed) s.cameraId});
  for (final snapshot in removed) {
    await store.delete(snapshot);
  }
}

/// The same for video clips.
Future<void> deleteClips(
  Session session,
  PictureStore store,
  StatusHub hub,
  WhereExpressionBuilder<ClipTable> where,
) async {
  final removed = await Clip.db.deleteWhere(session, where: where);
  await _tellPages(session, hub, {for (final c in removed) c.cameraId});
  for (final clip in removed) {
    await store.deleteClip(clip);
  }
}

Future<void> _tellPages(
  Session session,
  StatusHub hub,
  Set<int> cameraIds,
) async {
  if (cameraIds.isEmpty) return;
  final cameras = await Camera.db.find(
    session,
    where: (t) => t.id.inSet(cameraIds),
  );
  for (final birdhouseId in {for (final c in cameras) c.birdhouseId}) {
    hub.picturesDeleted(birdhouseId);
  }
}
