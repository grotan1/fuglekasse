import 'dart:math';

import 'package:serverpod/serverpod.dart';

import '../birdhouses/birdhouse_access.dart';
import '../generated/protocol.dart';
import '../pictures/picture_address.dart';
import '../possible_time.dart';

/// Video clips of movement for visitors.
class ClipEndpoint extends Endpoint {
  static const _mostAtOnce = 100;

  /// Clips from a box, newest first. [before] gives those that started earlier
  /// than one the caller already has.
  Future<List<Picture>> list(
    Session session,
    String slug, {
    required int limit,
    DateTime? before,
  }) async {
    final birdhouse = await BirdhouseAccess.findVisible(session, slug);
    if (birdhouse == null) return [];

    final clips = await Clip.db.find(
      session,
      where: (t) {
        final inBox = t.camera.birdhouseId.equals(birdhouse.id!);
        return before == null
            ? inBox
            : inBox & (t.startedAt < possibleTime(before));
      },
      orderBy: (t) => t.startedAt.desc(),
      limit: min(max(limit, 1), _mostAtOnce),
      include: Clip.include(camera: Camera.include()),
    );
    return [
      for (final clip in clips) pictureOfClip(session, birdhouse, clip),
    ];
  }
}
