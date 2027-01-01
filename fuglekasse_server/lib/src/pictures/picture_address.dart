import 'package:serverpod/serverpod.dart';

import '../birdhouses/private_address.dart';
import '../generated/protocol.dart';
import 'picture_store.dart';

/// Where [PictureRoute] is found on the web server.
const picturePath = '/pictures';

/// Where [ClipRoute] is found on the web server.
const clipPath = '/clips';

/// What visitors get to know about a snapshot from [box], which must include its
/// camera.
Picture pictureOf(Session session, Birdhouse box, Snapshot snapshot) => Picture(
  key: snapshot.fileKey,
  takenAt: snapshot.takenAt,
  url: pictureAddress(session, box, snapshot, PictureSize.full),
  thumbnailUrl: pictureAddress(session, box, snapshot, PictureSize.small),
  isMotion: snapshot.motionEventId != null,
  cameraName: snapshot.camera!.name,
);

/// What visitors get to know about a clip from [box], which must include its
/// camera.
Picture pictureOfClip(Session session, Birdhouse box, Clip clip) {
  final access = accessTo(session, box, clipName(clip.fileKey));
  String address(String fileName) =>
      _address(session, '$clipPath/$fileName', access);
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

/// Where visitors find the file with a snapshot from [box].
String pictureAddress(
  Session session,
  Birdhouse box,
  Snapshot snapshot,
  PictureSize size,
) => _address(
  session,
  '$picturePath/${pictureFileName(snapshot.fileKey, size)}',
  accessTo(session, box, pictureName(snapshot.fileKey)),
);

String _address(Session session, String path, String? access) {
  final web = session.serverpod.config.webServer!;
  return Uri(
    scheme: web.publicScheme,
    host: web.publicHost,
    port: web.publicPort,
    path: path,
    queryParameters: accessQuery(access),
  ).toString();
}
