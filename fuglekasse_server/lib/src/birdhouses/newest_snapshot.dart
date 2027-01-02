import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// The newest still picture from a box with its camera, or null if there is none.
Future<Snapshot?> newestSnapshot(Session session, int birdhouseId) =>
    Snapshot.db.findFirstRow(
      session,
      where: (t) => t.camera.birdhouseId.equals(birdhouseId),
      orderBy: (t) => t.takenAt.desc(),
      include: Snapshot.include(camera: Camera.include()),
    );
