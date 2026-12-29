import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'birdhouse_access.dart';

/// Bird boxes for visitors.
class BirdhouseEndpoint extends Endpoint {
  /// All boxes the caller may see, sorted by name.
  Future<List<Birdhouse>> list(Session session) =>
      BirdhouseAccess.listVisible(session);

  /// One box, or null if it does not exist or the caller may not see it.
  Future<Birdhouse?> getBySlug(Session session, String slug) =>
      BirdhouseAccess.findVisible(session, slug);
}
