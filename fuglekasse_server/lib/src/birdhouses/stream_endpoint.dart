import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../video_config.dart';
import 'birdhouse_access.dart';

/// Gives players access to live video.
class StreamEndpoint extends Endpoint {
  /// The live stream of a box, or null if there is no box the caller may see
  /// or it has no camera in use.
  Future<StreamInfo?> open(Session session, String slug) async {
    final birdhouse = await BirdhouseAccess.findVisible(session, slug);
    if (birdhouse == null) return null;

    final camera = await Camera.db.findFirstRow(
      session,
      where: (t) =>
          t.birdhouseId.equals(birdhouse.id!) & t.enabled.equals(true),
      orderBy: (t) => t.id,
    );
    if (camera == null) return null;

    return StreamInfo(hlsUrl: hlsUrlFor(camera.streamPath));
  }
}
