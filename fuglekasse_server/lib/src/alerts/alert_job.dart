import 'package:serverpod/serverpod.dart';

import '../cameras/camera_source.dart';
import '../generated/protocol.dart';
import '../settings/settings_store.dart';
import 'alert_texts.dart';
import 'mail.dart';

/// Tells the admin when something is wrong, and when it is over. Each problem
/// gives one alert, however long it lasts.
class AlertJob {
  AlertJob({required this.videoServerOnline, required this.freeBytes});

  /// How long a camera must be without video before the admin is told. Short
  /// breaks, such as when the camera restarts, are not worth an alert.
  static const _offlineFor = Duration(minutes: 10);

  /// How long the video must be back before the problem is over, so that a camera
  /// that comes and goes does not give many alerts.
  static const _onlineFor = Duration(minutes: 2);

  final bool Function() videoServerOnline;

  /// How much space is left for pictures.
  final Future<int> Function() freeBytes;

  /// Why the last alert could not be sent. Null if it was, or if the settings
  /// have been changed since.
  AlertProblem? get problem => _problem;
  AlertProblem? _problem;

  void settingsChanged() => _problem = null;

  /// Whether each camera in use is online, and when that last changed.
  ///
  /// This is not [Camera.lastSeenAt], which is old when a camera has been paused
  /// or the server has been off. Neither is a fault in the camera.
  var _states = <int, ({bool online, DateTime since})>{};

  Future<void> checkCameras(Session session, {DateTime? now}) async {
    final time = now ?? DateTime.now();
    final cameras = await Camera.db.find(
      session,
      where: (t) => t.enabled.equals(true),
      orderBy: (t) => t.id,
      include: Camera.include(birdhouse: Birdhouse.include()),
    );
    _states = {
      for (final Camera(:id!, :online) in cameras)
        id: switch (_states[id]) {
          final state? when state.online == online => state,
          _ => (online: online, since: time),
        },
    };
    final settings = await loadSettings(session);
    if (!await _isOn(session, settings)) return;

    final open = await OpenAlert.db.find(
      session,
      where: (t) => t.cameraId.notEquals(null),
    );
    final told = {for (final alert in open) alert.cameraId!};
    // A camera that was paused meanwhile is not a problem any more.
    await _close(session, told.difference(_states.keys.toSet()));

    bool lasted(
      Camera camera, {
      required bool online,
      required Duration lasting,
    }) {
      final state = _states[camera.id!]!;
      return state.online == online && time.difference(state.since) >= lasting;
    }

    final texts = AlertTexts.of(settings.alertLanguage);
    final offline = [
      for (final camera in cameras)
        // One that has never worked is still being set up.
        if (!told.contains(camera.id) &&
            camera.lastSeenAt != null &&
            lasted(camera, online: false, lasting: _offlineFor))
          camera,
    ];
    if (offline.isNotEmpty &&
        await _send(
          session,
          settings,
          texts.camerasOffline(
            [for (final camera in offline) _nameOf(camera)],
            minutes: _offlineFor.inMinutes,
            videoServerOnline: videoServerOnline(),
          ),
        )) {
      await OpenAlert.db.insert(session, [
        for (final camera in offline) OpenAlert(cameraId: camera.id),
      ]);
    }

    final back = [
      for (final camera in cameras)
        if (told.contains(camera.id) &&
            lasted(camera, online: true, lasting: _onlineFor))
          camera,
    ];
    if (back.isNotEmpty &&
        await _send(
          session,
          settings,
          texts.camerasBack([for (final camera in back) _nameOf(camera)]),
        )) {
      await _close(session, {for (final camera in back) camera.id!});
    }
  }

  Future<void> checkDisk(Session session) async {
    final settings = await loadSettings(session);
    if (!await _isOn(session, settings)) return;

    final free = await freeBytes();
    final limit = settings.diskAlertGigabytes * 1000 * 1000 * 1000;
    final told = await OpenAlert.db.findFirstRow(
      session,
      where: (t) => t.cameraId.equals(null),
    );
    final texts = AlertTexts.of(settings.alertLanguage);
    if (told == null && free < limit) {
      if (await _send(session, settings, texts.diskLow(free))) {
        await OpenAlert.db.insertRow(session, OpenAlert());
      }
      // Needs some more, since old pictures are removed and new ones taken all
      // the time.
    } else if (told != null && free >= limit * 1.2) {
      if (await _send(session, settings, texts.diskFine(free))) {
        await OpenAlert.db.deleteRow(session, told);
      }
    }
  }

  /// Whether the admin wants alerts. If not, earlier ones are forgotten, so that
  /// turning them on again tells about everything that is wrong then.
  Future<bool> _isOn(Session session, AppSettings settings) async {
    if (settings.alertEmail != null) return true;
    await OpenAlert.db.deleteWhere(session, where: (_) => Constant.bool(true));
    return false;
  }

  /// Returns whether it was sent. If not, the next check tries again.
  Future<bool> _send(
    Session session,
    AppSettings settings,
    Alert alert,
  ) async {
    Object? details;
    final problem = await sendMail(
      settings,
      cameraPasswords(session),
      alert,
      onError: (error) => details = error,
    );
    // Only the first time, since it is tried again every minute.
    if (problem != null && problem != _problem) {
      session.log(
        'Could not send an alert: ${problem.name}',
        level: LogLevel.warning,
        exception: details,
      );
    }
    _problem = problem;
    return problem == null;
  }

  Future<void> _close(Session session, Set<int> cameraIds) async {
    if (cameraIds.isEmpty) return;
    await OpenAlert.db.deleteWhere(
      session,
      where: (t) => t.cameraId.inSet(cameraIds),
    );
  }

  static String _nameOf(Camera camera) =>
      '${camera.birdhouse!.name}: ${camera.name}';
}
