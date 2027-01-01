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
  if (removed.isEmpty) return;
  final cameras = await Camera.db.find(
    session,
    where: (t) => t.id.inSet({for (final s in removed) s.cameraId}),
  );
  for (final birdhouseId in {for (final c in cameras) c.birdhouseId}) {
    hub.picturesDeleted(birdhouseId);
  }
  for (final snapshot in removed) {
    await store.delete(snapshot);
  }
}
