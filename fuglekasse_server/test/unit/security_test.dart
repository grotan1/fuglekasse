import 'dart:async';

import 'package:fuglekasse_server/src/birdhouses/private_address.dart';
import 'package:fuglekasse_server/src/birdhouses/status_hub.dart';
import 'package:fuglekasse_server/src/cameras/stream_password.dart';
import 'package:fuglekasse_server/src/generated/protocol.dart';
import 'package:test/test.dart';

void main() {
  final camera = Camera(
    id: 7,
    birdhouseId: 1,
    streamPath: 'a',
    name: 'Inne',
    sourceUrl: 'rtsp://192.0.2.1/a',
  );

  group('access to something from a private box', () {
    final now = DateTime.utc(2027, 5, 1, 12);
    final access = makeAccess('password', 'sign-in', 'picture:1', now: now);
    String? read(String text, {String name = 'picture:1', DateTime? at}) =>
        readAccess('password', text, name, now: at ?? now);

    test('works for what it was made for', () {
      expect(read(access), 'sign-in');
      expect(read(access, name: 'picture:2'), isNull);
      expect(read(access, name: 'clip:1'), isNull);
      expect(readAccess('other', access, 'picture:1', now: now), isNull);
    });

    test('lasts until the end of the next day, and is the same all day', () {
      final later = now.add(const Duration(hours: 11));
      expect(
        makeAccess('password', 'sign-in', 'picture:1', now: later),
        access,
      );
      expect(read(access, at: DateTime.utc(2027, 5, 2, 23, 59)), 'sign-in');
      expect(read(access, at: DateTime.utc(2027, 5, 3)), isNull);
    });

    test('cannot be changed', () {
      final [signIn, day, signed] = access.split('.');
      for (final changed in [
        'other.$day.$signed',
        '$signIn.${int.parse(day) + 1}.$signed',
        '$signIn.+$day.$signed',
        '$signIn.$day.',
        '$signIn.$day',
        '$access.',
        '',
        '..',
      ]) {
        expect(read(changed), isNull, reason: changed);
      }
    });

    test('is found in an address, and nonsense is ignored', () {
      expect(accessIn('a=1&access=$access'), access);
      for (final query in ['', 'a=1', 'access', 'access=%', 'access=%ff']) {
        expect(accessIn(query), anyOf(isNull, isEmpty), reason: query);
      }
    });
  });

  test('a box that is hidden while someone opens it is not shown', () async {
    final hub = StatusHub();
    final checkedAt = hub.now;
    hub.close(1);
    expect(await hub.watch(1, [camera], checkedAt: checkedAt).toList(), []);
  });

  test('hiding another box, or an earlier time, makes no difference', () async {
    final hub = StatusHub()..close(1);
    final checkedAt = hub.now;
    hub.close(2);
    final status = await hub.watch(1, [camera], checkedAt: checkedAt).first;
    expect(status.cameras.single.name, 'Inne');
  });

  test('those who watch a box are told when pictures are deleted', () async {
    final hub = StatusHub();
    final statuses = StreamIterator(
      hub.watch(1, [camera], checkedAt: hub.now),
    );
    await statuses.moveNext();
    expect(statuses.current.pictureDeletions, 0);
    hub
      ..picturesDeleted(2)
      ..picturesDeleted(1);
    await statuses.moveNext();
    expect(statuses.current.pictureDeletions, 1);
    expect(statuses.current.cameras, hasLength(1));
    await statuses.cancel();
  });

  test('the password for a stream only fits that stream', () {
    final password = streamPassword('secret', 'a');
    expect(password, hasLength(64));
    expect(samePassword(password, streamPassword('secret', 'a')), isTrue);
    expect(samePassword(password, streamPassword('secret', 'b')), isFalse);
    expect(samePassword(password, streamPassword('other', 'a')), isFalse);
    expect(samePassword(password, 'secret'), isFalse);
    expect(samePassword(null, 'secret'), isFalse);
  });
}
