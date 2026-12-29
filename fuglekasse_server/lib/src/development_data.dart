import 'package:serverpod/serverpod.dart';

import 'generated/protocol.dart';

/// Adds two example boxes to an empty development database: one that shows the
/// test video from deploy/mediamtx.yml, and one without a camera.
Future<void> addDevelopmentData(Session session) async {
  if (await Birdhouse.db.count(session) > 0) return;

  await session.db.transaction((transaction) async {
    final testBox = await Birdhouse.db.insertRow(
      session,
      Birdhouse(
        name: 'Test box',
        slug: 'test',
        description: 'Shows the test video. No birds here yet.',
        visibility: BirdhouseVisibility.public,
        area: 'Development',
      ),
      transaction: transaction,
    );
    await Camera.db.insertRow(
      session,
      Camera(birdhouseId: testBox.id!, name: 'Test video', streamPath: 'test'),
      transaction: transaction,
    );
    await Birdhouse.db.insertRow(
      session,
      Birdhouse(
        name: 'Empty box',
        slug: 'empty',
        description: 'A box that has no camera.',
        visibility: BirdhouseVisibility.public,
        area: 'Development',
      ),
      transaction: transaction,
    );
  });
}
