import 'dart:async';

import 'package:serverpod/serverpod.dart';

/// Runs some work at a fixed interval, and never twice at the same time.
class RepeatingJob {
  RepeatingJob(this._pod, this._name, this._interval, this._work);

  final Serverpod _pod;
  final String _name;
  final Duration _interval;
  final Future<void> Function(Session session) _work;

  Future<void> _lastRun = Future.value();
  var _waiting = 0;

  void start() {
    unawaited(runNow());
    Timer.periodic(_interval, (_) {
      if (_waiting == 0) unawaited(runNow());
    });
  }

  /// Runs the work once more, after a run that may already be in progress.
  Future<void> runNow() {
    _waiting++;
    return _lastRun = _lastRun.then((_) => _run());
  }

  Future<void> _run() async {
    final session = await _pod.createSession(enableLogging: false);
    try {
      await _work(session);
    } catch (error, stackTrace) {
      // The next run tries again, so a failure must not stop the job.
      session.log(
        '$_name failed',
        level: LogLevel.error,
        exception: error,
        stackTrace: stackTrace,
      );
    } finally {
      _waiting--;
      await session.close();
    }
  }
}
