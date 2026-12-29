import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services.dart';
import '../video_config.dart';
import 'birdhouse_access.dart';

/// Gives players access to live video.
class StreamEndpoint extends Endpoint {
  /// The live stream of a box, or null if there is no box the caller may see
  /// or it has no camera in use.
  Future<StreamInfo?> open(Session session, String slug) async {
    final birdhouse = await BirdhouseAccess.findVisible(session, slug);
    if (birdhouse == null) return null;

    final camera = await cameraInUse(session, birdhouse.id!);
    if (camera == null) return null;
    return StreamInfo(hlsUrl: hlsUrlFor(camera.streamPath));
  }

  /// The status of a box now and each time it changes.
  ///
  /// Ends when the caller may not see the box, also if that happens later.
  Stream<BoxStatus> watchStatus(Session session, String slug) async* {
    final birdhouse = await BirdhouseAccess.findVisible(session, slug);
    if (birdhouse == null) return;

    final camera = await cameraInUse(session, birdhouse.id!);
    yield* statusHub.watch(birdhouse.id!, camera);
  }
}
