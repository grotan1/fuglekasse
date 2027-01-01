import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'picture_store.dart';

/// Where [PictureRoute] is found on the web server.
const picturePath = '/pictures';

/// Where [ClipRoute] is found on the web server.
const clipPath = '/clips';

/// What visitors get to know about a snapshot, which must include its camera.
Picture pictureOf(Session session, Snapshot snapshot) => Picture(
  key: snapshot.fileKey,
  takenAt: snapshot.takenAt,
  url: pictureAddress(session, snapshot, PictureSize.full),
  thumbnailUrl: pictureAddress(session, snapshot, PictureSize.small),
  isMotion: snapshot.motionEventId != null,
  cameraName: snapshot.camera!.name,
);

/// What visitors get to know about a clip, which must include its camera.
Picture pictureOfClip(Session session, Clip clip) {
  String address(String fileName) => _address(session, '$clipPath/$fileName');
  return Picture(
    key: clip.fileKey,
    takenAt: clip.startedAt,
    url: address(pictureFileName(clip.fileKey, PictureSize.medium)),
    thumbnailUrl: address(pictureFileName(clip.fileKey, PictureSize.small)),
    isMotion: true,
    cameraName: clip.camera!.name,
    videoUrl: address(clipFileName(clip.fileKey)),
    videoSeconds: clip.seconds,
  );
}

/// Where visitors find the file with a snapshot.
String pictureAddress(Session session, Snapshot snapshot, PictureSize size) =>
    _address(
      session,
      '$picturePath/${pictureFileName(snapshot.fileKey, size)}',
    );

String _address(Session session, String path) {
  final web = session.serverpod.config.webServer!;
  return Uri(
    scheme: web.publicScheme,
    host: web.publicHost,
    port: web.publicPort,
    path: path,
  ).toString();
}
