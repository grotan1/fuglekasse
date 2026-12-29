import 'package:fuglekasse_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given public and private bird boxes', (
    sessionBuilder,
    endpoints,
  ) {
    late Birdhouse garden;

    setUp(() async {
      final session = sessionBuilder.build();
      garden = await Birdhouse.db.insertRow(
        session,
        Birdhouse(
          name: 'Garden',
          slug: 'garden',
          visibility: BirdhouseVisibility.public,
        ),
      );
      final secret = await Birdhouse.db.insertRow(
        session,
        // Visibility is left out on purpose: boxes are private by default.
        Birdhouse(name: 'Secret', slug: 'secret'),
      );
      await Camera.db.insert(session, [
        Camera(
          birdhouseId: garden.id!,
          name: 'Old',
          streamPath: 'old',
          enabled: false,
        ),
        Camera(birdhouseId: garden.id!, name: 'Lid', streamPath: 'lid'),
        Camera(birdhouseId: secret.id!, name: 'Hidden', streamPath: 'hidden'),
      ]);
    });

    test('visitors only see public boxes in the list', () async {
      final boxes = await endpoints.birdhouse.list(sessionBuilder);
      expect(boxes.map((b) => b.slug), ['garden']);
    });

    test('visitors can open a public box', () async {
      final box = await endpoints.birdhouse.getBySlug(sessionBuilder, 'garden');
      expect(box?.name, 'Garden');
    });

    test('a private box looks the same as one that does not exist', () async {
      for (final slug in ['secret', 'missing']) {
        expect(
          await endpoints.birdhouse.getBySlug(sessionBuilder, slug),
          isNull,
        );
        expect(await endpoints.stream.open(sessionBuilder, slug), isNull);
      }
    });

    test('the stream comes from the camera that is in use', () async {
      final stream = await endpoints.stream.open(sessionBuilder, 'garden');
      expect(stream?.hlsUrl, endsWith('/lid/index.m3u8'));
    });

    test('a box without a camera in use has no stream', () async {
      final session = sessionBuilder.build();
      await Camera.db.deleteWhere(
        session,
        where: (t) => t.birdhouseId.equals(garden.id!) & t.enabled.equals(true),
      );
      expect(await endpoints.stream.open(sessionBuilder, 'garden'), isNull);
    });
  });
}
