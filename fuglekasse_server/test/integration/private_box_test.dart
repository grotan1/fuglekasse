import 'package:fuglekasse_server/src/birdhouses/birdhouse_access.dart';
import 'package:fuglekasse_server/src/birdhouses/private_address.dart';
import 'package:fuglekasse_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:test/test.dart';

import 'example_data.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given a private box', (sessionBuilder, endpoints) {
    late Session session;
    late Birdhouse box;
    late Snapshot snapshot;
    late Clip clip;
    late TestSessionBuilder admin;

    /// A device where someone with these scopes is signed in.
    Future<TestSessionBuilder> signIn(Set<Scope> scopes) async {
      final AuthServices(:authUsers, :tokenManager) = AuthServices.instance;
      final user = await authUsers.create(session, scopes: scopes);
      final signedIn = await tokenManager.issueToken(
        session,
        authUserId: user.id,
        method: 'test',
        scopes: scopes,
      );
      final info = (await tokenManager.validateToken(
        session,
        signedIn.token,
      ))!;
      return sessionBuilder.copyWith(
        authentication: AuthenticationOverride.authenticationInfo(
          info.userIdentifier,
          info.scopes,
          authId: info.authId,
        ),
      );
    }

    setUp(() async {
      session = sessionBuilder.build();
      AuthServices.set(
        tokenManagerBuilders: [JwtConfigFromPasswords()],
        identityProviderBuilders: [],
      );
      box = await addBox(session, 'secret');
      final camera = await addCamera(session, box, 'lid', online: true);
      snapshot = await addSnapshot(session, camera, DateTime.utc(2027, 5, 1));
      clip = await Clip.db.insertRow(
        session,
        Clip(
          cameraId: camera.id!,
          startedAt: DateTime.utc(2027, 5, 1),
          seconds: 20,
          fileKey: const Uuid().v4obj(),
        ),
      );
      admin = await signIn({Scope.admin});
    });

    Future<List<Picture>> pictures(TestSessionBuilder who) =>
        endpoints.snapshot.list(who, 'secret', limit: 20, onlyMotion: false);

    Future<DayHistory?> day(TestSessionBuilder who) => endpoints.history.day(
      who,
      'secret',
      from: DateTime.utc(2027, 5, 1),
      to: DateTime.utc(2027, 5, 2),
    );

    /// The addresses of a picture, the same one in the time-lapse, a clip and
    /// the live video.
    Future<List<String>> addresses() async => [
      (await pictures(admin)).single.url,
      (await day(admin))!.frames.single.url,
      (await endpoints.clip.list(admin, 'secret', limit: 20)).single.videoUrl!,
      (await endpoints.stream.open(admin, 'secret'))!.hlsUrl,
    ];

    /// Whether each of [urls] opens for a browser, which does not tell who is
    /// signed in.
    Future<List<bool>> open(List<String> urls) async {
      final [picture, frame, video, live] = [
        for (final url in urls) accessIn(Uri.parse(url).query),
      ];
      Future<bool> canSee(String? access) async =>
          await BirdhouseAccess.findVisibleSnapshot(
            session,
            snapshot.fileKey,
            access: access,
          ) !=
          null;
      return [
        await canSee(picture),
        await canSee(frame),
        await BirdhouseAccess.findVisibleClip(
              session,
              clip.fileKey,
              access: video,
            ) !=
            null,
        await BirdhouseAccess.mayWatch(session, 'lid', access: live),
      ];
    }

    test('the admin sees everything from it', () async {
      final summary = (await endpoints.birdhouse.list(admin)).single;
      expect(summary.birdhouse.visibility, BirdhouseVisibility.private);
      expect(summary.picture, isNotNull);
      expect(await endpoints.birdhouse.getBySlug(admin, 'secret'), isNotNull);
      final status = await endpoints.stream.watchStatus(admin, 'secret').first;
      expect(status.cameras.single.online, isTrue);
      expect(await open(await addresses()), everyElement(isTrue));
    });

    test('a signed-in user who is not the admin sees nothing', () async {
      final other = await signIn({});
      expect(await endpoints.birdhouse.list(other), isEmpty);
      expect(await endpoints.birdhouse.getBySlug(other, 'secret'), isNull);
      expect(await endpoints.stream.open(other, 'secret'), isNull);
      expect(await pictures(other), isEmpty);
      expect(await day(other), isNull);
      expect(await endpoints.clip.list(other, 'secret', limit: 20), isEmpty);
      expect(
        await endpoints.stream.watchStatus(other, 'secret').toList(),
        isEmpty,
      );
    });

    test('the files and the video need the whole address', () async {
      final urls = await addresses();
      final without = [for (final url in urls) url.split('?').first];
      expect(await open(without), everyElement(isFalse));

      // The access to one thing does not open another.
      final [picture, _, video, live] = urls;
      expect(
        await open([video, live, picture, picture]),
        everyElement(isFalse),
      );
    });

    test('the addresses stop working when the admin signs out', () async {
      final urls = await addresses();
      final other = await signIn({Scope.admin});
      await AuthServices.instance.tokenManager.revokeToken(
        session,
        tokenId: admin.build().authenticated!.authId,
      );
      expect(await open(urls), everyElement(isFalse));
      admin = other;
      expect(await open(await addresses()), everyElement(isTrue));
    });

    test('the addresses from a public box are plain', () async {
      await Birdhouse.db.updateRow(
        session,
        box.copyWith(visibility: BirdhouseVisibility.public),
      );
      final urls = await addresses();
      expect(urls, everyElement(isNot(contains('?'))));
      expect(await open(urls), everyElement(isTrue));
    });
  });
}
