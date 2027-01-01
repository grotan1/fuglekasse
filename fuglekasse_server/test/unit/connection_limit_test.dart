import 'dart:async';

import 'package:fuglekasse_server/src/birdhouses/connection_limit.dart';
import 'package:test/test.dart';

void main() {
  test('each connection can only have some streams open', () async {
    final limit = ConnectionLimit(2);
    final mine = Object(), other = Object();
    var opened = 0;

    /// Null if it was refused.
    Future<StreamSubscription<int>?> open(Object connection) async {
      final started = Completer<bool>();
      final stream = limit.limit(connection, () {
        opened++;
        return (StreamController<int>()..add(1)).stream;
      });
      final subscription = stream.listen(
        (_) => started.complete(true),
        onDone: () => started.complete(false),
      );
      return await started.future ? subscription : null;
    }

    final first = await open(mine);
    expect(first, isNotNull);
    expect(await open(mine), isNotNull);
    expect(await open(mine), isNull);
    // What is refused does no work.
    expect(opened, 2);
    expect(await open(other), isNotNull);

    // There is room again when one is closed.
    await first!.cancel();
    expect(await open(mine), isNotNull);
    expect(await open(mine), isNull);
  });

  test('there is room again after one ends or fails', () async {
    final limit = ConnectionLimit(1);
    final connection = Object();
    for (var i = 0; i < 2; i++) {
      final one = limit.limit(connection, () => Stream.value(1));
      expect(await one.toList(), [1]);
      final failing = limit.limit(connection, () => Stream<int>.error('gone'));
      await expectLater(failing.toList(), throwsA('gone'));
    }
  });

  test('without a connection there is no limit', () async {
    final limit = ConnectionLimit(0);
    expect(await limit.limit(null, () => Stream.value(1)).toList(), [1]);
  });
}
