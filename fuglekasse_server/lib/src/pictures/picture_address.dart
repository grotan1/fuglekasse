import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'picture_store.dart';

/// Where [PictureRoute] is found on the web server.
const picturePath = '/pictures';

/// What visitors get to know about a snapshot, which must include its camera.
Picture pictureOf(Session session, Snapshot snapshot) {
  final web = session.serverpod.config.webServer!;
  Uri address({bool thumbnail = false}) => Uri(
    scheme: web.publicScheme,
    host: web.publicHost,
    port: web.publicPort,
    path:
        '$picturePath/'
        '${pictureFileName(snapshot.fileKey, thumbnail: thumbnail)}',
  );
  return Picture(
    takenAt: snapshot.takenAt,
    url: '${address()}',
    thumbnailUrl: '${address(thumbnail: true)}',
    isMotion: snapshot.motionEventId != null,
    cameraName: snapshot.camera!.name,
  );
}
