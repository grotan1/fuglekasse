import 'package:serverpod/serverpod.dart';

import '../addresses.dart';
import '../generated/protocol.dart';
import '../services.dart';
import 'birdhouse_access.dart';
import 'connection_limit.dart';
import 'private_address.dart';

/// Gives players access to live video.
class StreamEndpoint extends Endpoint {
  /// The web app uses one for each page that is open.
  static final _statuses = ConnectionLimit(10);

  /// The live stream of a camera, or null if there is no box the caller may see
  /// or no such camera in use. Without [cameraId], the first one that sends
  /// video is chosen.
  Future<StreamInfo?> open(
    Session session,
    String slug, {
    int? cameraId,
  }) async {
    final birdhouse = await BirdhouseAccess.findVisible(session, slug);
    if (birdhouse == null) return null;

    final cameras = await camerasInUse(session, birdhouse.id!);
    final camera = cameraId == null
        ? cameras.where((c) => c.online).firstOrNull ?? cameras.firstOrNull
        : cameras.where((c) => c.id == cameraId).firstOrNull;
    if (camera == null) return null;
    final path = camera.streamPath;
    return StreamInfo(
      hlsUrl: hlsUrlFor(
        path,
        access: accessTo(session, birdhouse, streamName(path)),
      ),
    );
  }

  /// The status of a box now and each time it changes.
  ///
  /// Ends when the caller may not see the box, also if that happens later, and
  /// at once if the same connection already follows many.
  Stream<BoxStatus> watchStatus(Session session, String slug) =>
      _statuses.limit(session.request, () => _watch(session, slug));

  Stream<BoxStatus> _watch(Session session, String slug) async* {
    final start = statusHub.now;
    final birdhouse = await BirdhouseAccess.findVisible(session, slug);
    if (birdhouse == null) return;

    final cameras = await camerasInUse(session, birdhouse.id!);
    yield* statusHub.watch(birdhouse.id!, cameras, checkedAt: start);
  }
}
