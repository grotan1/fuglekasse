import 'dart:async';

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
