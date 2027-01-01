import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'picture_store.dart';

/// Where [PictureRoute] is found on the web server.
const picturePath = '/pictures';

/// What visitors get to know about a snapshot, which must include its camera.
Picture pictureOf(Session session, Snapshot snapshot) => Picture(
  key: snapshot.fileKey,
  takenAt: snapshot.takenAt,
  url: pictureAddress(session, snapshot, PictureSize.full),
  thumbnailUrl: pictureAddress(session, snapshot, PictureSize.small),
  isMotion: snapshot.motionEventId != null,
  cameraName: snapshot.camera!.name,
);

/// Where visitors find the file with a snapshot.
String pictureAddress(Session session, Snapshot snapshot, PictureSize size) {
  final web = session.serverpod.config.webServer!;
  return Uri(
    scheme: web.publicScheme,
    host: web.publicHost,
    port: web.publicPort,
    path: '$picturePath/${pictureFileName(snapshot.fileKey, size)}',
  ).toString();
}
