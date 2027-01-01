/// Limits how many streams each connection can have open at the same time.
///
/// The gateway limits how many connections one visitor can have, but it cannot
/// see how many streams there are inside each.
class ConnectionLimit {
  ConnectionLimit(this.most);

  final int most;
  final _open = Expando<int>();

  /// Gives what [open] does, or an empty stream if [connection] has enough
  /// already. Without a connection, such as in tests, there is no limit.
  Stream<T> limit<T>(Object? connection, Stream<T> Function() open) async* {
    if (connection == null) {
      yield* open();
      return;
    }
    final count = _open[connection] ?? 0;
    if (count >= most) return;
    _open[connection] = count + 1;
    try {
      yield* open();
    } finally {
      _open[connection] = _open[connection]! - 1;
    }
  }
}
