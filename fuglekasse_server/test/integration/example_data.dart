import 'package:fuglekasse_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';

/// A box that is private unless [public] is given, like in the database.
Future<Birdhouse> addBox(Session session, String slug, {bool? public}) =>
    Birdhouse.db.insertRow(
      session,
      public == null
          ? Birdhouse(name: slug, slug: slug)
          : Birdhouse(
              name: slug,
              slug: slug,
              visibility: public
                  ? BirdhouseVisibility.public
                  : BirdhouseVisibility.private,
            ),
    );

Future<Camera> addCamera(
  Session session,
  Birdhouse box,
  String streamPath, {
  bool enabled = true,
  bool online = false,
  bool sound = true,
}) => Camera.db.insertRow(
  session,
  Camera(
    birdhouseId: box.id!,
    name: streamPath,
    enabled: enabled,
    online: online,
    soundEnabled: sound,
    streamPath: streamPath,
    sourceUrl: 'rtsp://192.0.2.1/$streamPath',
  ),
);

Future<Snapshot> addSnapshot(
  Session session,
  Camera camera,
  DateTime takenAt,
) => Snapshot.db.insertRow(
  session,
  Snapshot(
    cameraId: camera.id!,
    takenAt: takenAt.toUtc(),
    fileKey: const Uuid().v4obj(),
  ),
);
