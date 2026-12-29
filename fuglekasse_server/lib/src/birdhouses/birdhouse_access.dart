import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// The one place that decides which bird boxes a caller may see.
///
/// Everything that shows a box, its pictures or its video must go through
/// here. Until there are accounts, only public boxes are visible.
abstract final class BirdhouseAccess {
  static Future<List<Birdhouse>> listVisible(Session session) =>
      Birdhouse.db.find(
        session,
        where: _visible,
        orderBy: (t) => t.name,
      );

  /// Returns null both when the box does not exist and when the caller may not
  /// see it, so that private boxes are not revealed.
  static Future<Birdhouse?> findVisible(Session session, String slug) =>
      Birdhouse.db.findFirstRow(
        session,
        where: (t) => t.slug.equals(slug) & _visible(t),
      );

  static Expression _visible(BirdhouseTable t) =>
      t.visibility.equals(BirdhouseVisibility.public);
}
