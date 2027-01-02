import 'package:fuglekasse_server/src/generated/protocol.dart';
import 'package:fuglekasse_server/src/link_previews/link_preview.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import 'example_data.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given links to boxes', (sessionBuilder, _) {
    late Session session;

    setUp(() => session = sessionBuilder.build());

    Future<String> page(String? slug, {Session? by}) async =>
        (await LinkPreview.find(
          by ?? session,
          slug,
        )).addTo('<html><head></head><body></body></html>');

    test('a public box shows its name, text and newest picture', () async {
      final box = await addBox(session, 'garden', public: true);
      await Birdhouse.db.updateRow(
        session,
        box.copyWith(name: 'The garden', description: 'Blue tits in the oak.'),
      );
      final camera = await addCamera(session, box, 'lid');
      final newest = await addSnapshot(
        session,
        camera,
        DateTime.utc(2027, 5, 2),
      );
      await addSnapshot(session, camera, DateTime.utc(2027, 5, 1));

      final html = await page('garden');
      expect(html, contains('property="og:title" content="The garden"'));
      expect(html, contains('content="Blue tits in the oak."'));
      expect(html, contains('/pictures/${newest.fileKey}-medium.jpg"'));
      expect(html, contains('/box/garden"'));
      expect(html, endsWith('</head><body></body></html>'));
    });

    test('a box with no picture or text still has a preview', () async {
      await addBox(session, 'new', public: true);
      final html = await page('new');
      expect(html, contains('content="new"'));
      expect(html, contains('See what is happening in the bird box, live.'));
      expect(html, contains('/preview.png"'));
    });

    test('a private box looks like one that does not exist', () async {
      final box = await addBox(session, 'secret', public: false);
      final camera = await addCamera(session, box, 'lid');
      await addSnapshot(session, camera, DateTime.utc(2027, 5, 1));
      final admin = sessionBuilder
          .copyWith(
            authentication: AuthenticationOverride.authenticationInfo(
              const Uuid().v4(),
              {Scope.admin},
            ),
          )
          .build();

      final nothing = await page('no-such-box');
      expect(nothing, contains('property="og:title" content="Fuglekasse"'));
      expect(await page('secret'), nothing);
      expect(await page('secret', by: admin), nothing);
    });

    test('the texts are in the language of the alerts', () async {
      await AppSettings.db.insertRow(
        session,
        AppSettings(alertLanguage: AlertLanguage.nb),
      );
      expect(await page(null), contains('Se direkte hva som skjer'));
    });

    test('a name cannot add anything to the page', () async {
      final box = await addBox(session, 'odd', public: true);
      await Birdhouse.db.updateRow(
        session,
        box.copyWith(name: '"><script>alert(1)</script>'),
      );
      final html = await page('odd');
      expect(html, isNot(contains('<script>')));
      expect(html, contains('&quot;&gt;&lt;script&gt;'));
    });
  });
}
