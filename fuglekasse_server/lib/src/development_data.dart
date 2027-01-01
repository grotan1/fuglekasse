import 'package:serverpod/serverpod.dart';

import 'cameras/camera_source.dart';
import 'generated/protocol.dart';

/// Adds two example boxes to an empty development database: one with the test
/// camera from deploy/compose.yaml, and one without a camera.
Future<void> addDevelopmentData(Session session) async {
  if (await Birdhouse.db.count(session) > 0) return;

  await session.db.transaction((transaction) async {
    final testBox = await Birdhouse.db.insertRow(
      session,
      Birdhouse(
        name: 'Testkasse',
        slug: 'test',
        description: 'Viser testvideoen. Ingen fugler her ennå.',
        visibility: BirdhouseVisibility.public,
        area: 'Utvikling',
      ),
      transaction: transaction,
    );
    await Camera.db.insertRow(
      session,
      Camera(
        birdhouseId: testBox.id!,
        name: 'Testkamera',
        streamPath: 'test',
        sourceUrl: 'rtsp://127.0.0.1:8654/nest',
        smallSourceUrl: 'rtsp://127.0.0.1:8654/nest-small',
        // The test camera's own login, see deploy/testcamera.yml.
        sourceUsername: 'viewer',
        sourcePassword: cameraPasswords(session).encrypt('test-camera'),
      ),
      transaction: transaction,
    );
    await Birdhouse.db.insertRow(
      session,
      Birdhouse(
        name: 'Tom kasse',
        slug: 'empty',
        description: 'En kasse uten kamera.',
        visibility: BirdhouseVisibility.public,
        area: 'Utvikling',
      ),
      transaction: transaction,
    );
  });
}
