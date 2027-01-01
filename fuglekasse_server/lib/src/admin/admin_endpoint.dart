import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';

import '../accounts/admin_account.dart';
import '../alerts/alert_texts.dart';
import '../alerts/mail.dart';
import '../cameras/camera_source.dart';
import '../cameras/frame_grabber.dart';
import '../cameras/onvif.dart' as onvif;
import '../diary/diary.dart' as diary;
import '../generated/protocol.dart';
import '../pictures/delete_pictures.dart';
import '../pictures/picture_store.dart';
import '../services.dart';
import '../settings/settings_store.dart';

/// Everything on the admin page. Refuses everyone who is not an admin.
class AdminEndpoint extends Endpoint {
  static final _slug = RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$');

  /// The most characters in a note in the diary.
  static const _longestNote = 500;

  @override
  bool get requireLogin => true;

  @override
  Set<Scope> get requiredScopes => {Scope.admin};

  Future<AdminOverview> overview(Session session) async {
    final boxes = await Birdhouse.db.find(session, orderBy: (t) => t.name);
    final cameras = await Camera.db.find(session, orderBy: (t) => t.id);
    return AdminOverview(
      videoServerOnline: cameraMonitor?.videoServerOnline ?? false,
      boxes: [
        for (final box in boxes)
          AdminBirdhouse(
            birdhouse: box,
            cameras: [
              for (final camera in cameras)
                if (camera.birdhouseId == box.id) _forAdmin(camera),
            ],
          ),
      ],
    );
  }

  /// Adds a box, or changes it if it has an id. Removes pictures and clips that
  /// are now too old at once.
  Future<Birdhouse> saveBirdhouse(Session session, Birdhouse birdhouse) async {
    final box = birdhouse.copyWith(
      name: _required(birdhouse.name, InputProblem.boxNameMissing),
      slug: birdhouse.slug.trim(),
      description: _optional(birdhouse.description),
      area: _optional(birdhouse.area),
    );
    if (!_slug.hasMatch(box.slug) || box.slug.length > 60) {
      throw InvalidInputException(problem: InputProblem.slugInvalid);
    }
    if (box.pictureIntervalMinutes != 0) {
      checkRange(
        InputProblem.pictureIntervalOutOfRange,
        box.pictureIntervalMinutes,
        1,
        1440,
      );
    }
    checkRange(
      InputProblem.motionIntervalOutOfRange,
      box.motionPictureSeconds,
      5,
      3600,
    );
    checkRange(InputProblem.keepAllDaysOutOfRange, box.keepAllDays, 1, 3650);
    if (box.keepHourlyDays case final days?) {
      checkRange(InputProblem.keepHourlyDaysOutOfRange, days, 0, 3650);
    }
    checkRange(InputProblem.clipSecondsOutOfRange, box.clipSeconds, 10, 60);
    checkRange(
      InputProblem.clipPauseOutOfRange,
      box.clipPauseMinutes,
      1,
      1440,
    );
    checkRange(InputProblem.keepClipsOutOfRange, box.keepClipsDays, 1, 3650);
    final sameSlug = await Birdhouse.db.findFirstRow(
      session,
      where: (t) => t.slug.equals(box.slug),
    );
    if (sameSlug != null && sameSlug.id != box.id) {
      throw InvalidInputException(
        problem: InputProblem.slugTaken,
        value: box.slug,
      );
    }
    if (box.id == null) return Birdhouse.db.insertRow(session, box);

    await _existingBox(session, box.id!);
    final saved = await Birdhouse.db.updateRow(session, box);
    if (saved.visibility != BirdhouseVisibility.public) {
      await _stopWatching(session, saved.id!);
    }
    await pictureCleanUpJob?.runNow();
    return saved;
  }

  /// Removes a box with its cameras and pictures.
  Future<void> deleteBirdhouse(Session session, int id) async {
    final box = await _existingBox(session, id);
    final cameras = await _camerasOf(session, id);
    await Birdhouse.db.deleteRow(session, box);
    statusHub.close(id);
    await cameraMonitorJob?.runNow();
    for (final camera in cameras) {
      await pictureStore.deleteCamera(camera.id!);
    }
  }

  /// Adds a camera, or changes it if it has an id.
  Future<AdminCamera> saveCamera(Session session, CameraInput input) async {
    await _existingBox(session, input.birdhouseId);
    final name = _required(input.name, InputProblem.cameraNameMissing);
    const lowest = 0.05, highest = 50.0;
    if (!(input.motionLimit >= lowest && input.motionLimit <= highest)) {
      throw InvalidInputException(
        problem: InputProblem.motionLimitOutOfRange,
        lowest: lowest,
        highest: highest,
      );
    }
    final (:url, :small, :username, :password, :existing) = await _source(
      session,
      input,
    );
    final encrypted = password == null
        ? null
        : cameraPasswords(session).encrypt(password);

    final Camera saved;
    if (existing == null) {
      saved = await Camera.db.insertRow(
        session,
        Camera(
          birdhouseId: input.birdhouseId,
          name: name,
          enabled: input.enabled,
          // Not guessable, and says nothing about the box.
          streamPath: const Uuid().v4().replaceAll('-', ''),
          sourceUrl: url,
          smallSourceUrl: small,
          sourceUsername: username,
          sourcePassword: encrypted,
          soundEnabled: input.soundEnabled,
          motionEnabled: input.motionEnabled,
          motionLimit: input.motionLimit,
        ),
      );
    } else {
      saved = await Camera.db.updateRow(
        session,
        Camera(
          id: existing.id,
          birdhouseId: existing.birdhouseId,
          name: name,
          enabled: input.enabled,
          streamPath: existing.streamPath,
          sourceUrl: url,
          smallSourceUrl: small,
          sourceUsername: username,
          sourcePassword: encrypted,
          soundEnabled: input.soundEnabled,
          motionEnabled: input.motionEnabled,
          motionLimit: input.motionLimit,
        ),
        columns: (t) => [
          t.name,
          t.enabled,
          t.sourceUrl,
          t.smallSourceUrl,
          t.sourceUsername,
          t.sourcePassword,
          t.soundEnabled,
          t.motionEnabled,
          t.motionLimit,
        ],
      );
    }
    await cameraMonitorJob?.runNow();
    return _forAdmin((await Camera.db.findById(session, saved.id!))!);
  }

  /// Removes a camera and its pictures.
  Future<void> deleteCamera(Session session, int id) async {
    final camera = await _existingCamera(session, id);
    await Camera.db.deleteRow(session, camera);
    statusHub.picturesDeleted(camera.birdhouseId);
    await cameraMonitorJob?.runNow();
    await pictureStore.deleteCamera(id);
  }

  /// Removes one picture. Does nothing if it is already gone.
  Future<void> deletePicture(Session session, UuidValue key) => deletePictures(
    session,
    pictureStore,
    statusHub,
    (t) => t.fileKey.equals(key),
  );

  /// Removes one video clip. Does nothing if it is already gone.
  Future<void> deleteClip(Session session, UuidValue key) => deleteClips(
    session,
    pictureStore,
    statusHub,
    (t) => t.fileKey.equals(key),
  );

  /// Notes in the diary of the box what happened in a picture or clip.
  Future<void> addToDiary(
    Session session,
    UuidValue key,
    DiaryKind kind,
    String? note,
  ) => diary.addToDiary(session, key, kind, _diaryNote(note));

  /// Changes something in the diary.
  Future<void> changeDiary(
    Session session,
    int id,
    DiaryKind kind,
    String? note,
  ) async {
    final entry =
        await DiaryEntry.db.findById(session, id) ??
        (throw InvalidInputException(problem: InputProblem.diaryEntryGone));
    await DiaryEntry.db.updateRow(
      session,
      entry.copyWith(kind: kind, note: _diaryNote(note)),
    );
  }

  /// Removes something from the diary, but not its picture or clip. Does nothing
  /// if it is already gone.
  Future<void> removeFromDiary(Session session, int id) =>
      DiaryEntry.db.deleteWhere(session, where: (t) => t.id.equals(id));

  static String? _diaryNote(String? text) {
    final note = _optional(text);
    if (note != null && note.length > _longestNote) {
      throw InvalidInputException(
        problem: InputProblem.diaryNoteTooLong,
        highest: _longestNote.toDouble(),
      );
    }
    return note;
  }

  /// Fetches a picture straight from the camera, and one from its small video if
  /// it has one. Saves nothing.
  Future<CameraTestResult> testCamera(
    Session session,
    CameraInput input,
  ) async {
    final (:url, :small, :username, :password, existing: _) = await _source(
      session,
      input,
    );
    try {
      final frame = await grabFrame(addLogin(url, username, password));
      return CameraTestResult(
        // After the large one, since some cameras only answer one at a time.
        smallProblem: small == null
            ? null
            : await _problemWith(addLogin(small, username, password)),
        picture: ByteData.sublistView(frame.jpeg),
        codec: frame.codec,
        width: frame.width,
        height: frame.height,
        hasAudio: frame.hasAudio,
      );
    } on FrameException catch (error) {
      return CameraTestResult(problem: error.problem);
    }
  }

  static Future<CameraProblem?> _problemWith(String rtspUrl) async {
    try {
      await grabFrame(rtspUrl);
      return null;
    } on FrameException catch (error) {
      return error.problem;
    }
  }

  /// Asks the camera which streams it has, without saving anything. The address
  /// in [input] can be only an IP address.
  Future<CameraStreamsResult> findStreams(
    Session session,
    CameraInput input,
  ) async {
    final (:host, :port) = cameraHost(input.sourceUrl);
    final (:username, :password, existing: _) = await _login(
      session,
      input,
      host,
    );
    try {
      return CameraStreamsResult(
        streams: await onvif.findStreams(
          host,
          port: port,
          username: username,
          password: password,
        ),
      );
    } on onvif.OnvifException catch (error) {
      return CameraStreamsResult(problem: error.problem, streams: []);
    }
  }

  /// Changes the password of the admin who is signed in, and signs out their
  /// other devices.
  Future<void> changePassword(
    Session session, {
    required String current,
    required String changed,
  }) => changeAdminPassword(session, current: current, changed: changed);

  Future<SettingsOverview> settings(Session session) async {
    final oldest = await Snapshot.db.findFirstRow(
      session,
      orderBy: (t) => t.takenAt,
    );
    final settings = await loadSettings(session);
    InputProblem? problem;
    try {
      await PictureStore.checkFolder(pictureStore.folderOf(settings));
    } on InvalidInputException catch (error) {
      problem = error.problem;
    }
    int? freeBytes;
    try {
      freeBytes = await pictureStore.freeBytes();
    } on IOException {
      // The page then leaves it out. The folder has a problem of its own.
    }
    return SettingsOverview(
      settings: settings,
      pictureCount: await Snapshot.db.count(session),
      pictureBytes: await pictureStore.usedBytes(),
      oldestPicture: oldest?.takenAt,
      defaultPictureFolder: pictureStore.defaultFolder,
      pictureFolderProblem: problem,
      movingPictures: pictureStore.isMoving,
      freeBytes: freeBytes,
      hasSmtpPassword: settings.smtpPassword != null,
      alertProblem: alertJob?.problem,
    );
  }

  /// Saves the settings, and uses them at once.
  Future<SettingsOverview> changeSettings(
    Session session,
    AppSettings changed, {
    String? smtpPassword,
  }) async {
    await saveSettings(
      session,
      changed,
      pictureStore,
      smtpPassword: smtpPassword,
    );
    alertJob?.settingsChanged();
    await cameraMonitorJob?.runNow();
    // Sending can take a while if the mail server does not answer.
    unawaited(diskAlertJob?.runNow());
    // Many pictures take a while to move, and that goes on without waiting.
    await pictureMoveJob?.runNow().timeout(
      const Duration(seconds: 5),
      onTimeout: () {},
    );
    return settings(session);
  }

  /// Sends a test alert with the settings in [changed], without saving anything.
  /// Returns why it did not work, or null if it did.
  Future<AlertProblem?> testAlert(
    Session session,
    AppSettings changed, {
    String? smtpPassword,
  }) async {
    final passwords = cameraPasswords(session);
    final settings = checkedMail(
      changed,
      await loadSettings(session),
      passwords,
      password: smtpPassword,
    );
    if (settings.alertEmail == null) {
      throw InvalidInputException(problem: InputProblem.emailInvalid);
    }
    return sendMail(
      settings,
      passwords,
      AlertTexts.of(settings.alertLanguage).test,
      onError: (error) => session.log(
        'The test alert could not be sent',
        level: LogLevel.warning,
        exception: error,
      ),
    );
  }

  /// The addresses and login to use for [input], with the saved password if no
  /// new one was entered.
  Future<
    ({
      String url,
      String? small,
      String? username,
      String? password,
      Camera? existing,
    })
  >
  _source(Session session, CameraInput input) async {
    final url = validSourceUrl(input.sourceUrl);
    final small = switch (_optional(input.smallSourceUrl)) {
      null => null,
      final text => validSourceUrl(text),
    };
    // It gets the same login, which must not be sent to another machine.
    if (small != null && Uri.parse(small).host != Uri.parse(url).host) {
      throw InvalidInputException(problem: InputProblem.smallVideoElsewhere);
    }
    final (:username, :password, :existing) = await _login(
      session,
      input,
      Uri.parse(url).host,
    );
    return (
      url: url,
      small: small == url ? null : small,
      username: username,
      password: password,
      existing: existing,
    );
  }

  /// The login to use for [input] on the machine [host].
  Future<({String? username, String? password, Camera? existing})> _login(
    Session session,
    CameraInput input,
    String host,
  ) async {
    final username = _optional(input.username);
    final existing = input.id == null
        ? null
        : await _existingCamera(session, input.id!);

    var password = input.password;
    if (password != null && password.isEmpty) password = null;
    if (username == null) {
      password = null;
    } else if (password == null && existing?.sourcePassword != null) {
      // Otherwise the saved password could be sent to any machine by changing
      // the address.
      if (host != Uri.parse(existing!.sourceUrl).host) {
        throw InvalidInputException(problem: InputProblem.cameraPasswordNeeded);
      }
      password = cameraPasswords(session).decrypt(existing.sourcePassword!);
    }
    return (username: username, password: password, existing: existing);
  }

  /// Ends the live streams of everyone who has the box open.
  Future<void> _stopWatching(Session session, int birdhouseId) async {
    statusHub.close(birdhouseId);
    final cameras = await _camerasOf(session, birdhouseId);
    try {
      await mediaMtx.disconnectViewers({for (final c in cameras) c.streamPath});
    } catch (error) {
      // New viewers are refused in any case.
      session.log(
        'Could not disconnect the viewers of box $birdhouseId',
        level: LogLevel.warning,
        exception: error,
      );
    }
  }

  Future<List<Camera>> _camerasOf(Session session, int birdhouseId) =>
      Camera.db.find(session, where: (t) => t.birdhouseId.equals(birdhouseId));

  Future<Birdhouse> _existingBox(Session session, int id) async =>
      await Birdhouse.db.findById(session, id) ??
      (throw InvalidInputException(problem: InputProblem.boxGone));

  Future<Camera> _existingCamera(Session session, int id) async =>
      await Camera.db.findById(session, id) ??
      (throw InvalidInputException(problem: InputProblem.cameraGone));

  static AdminCamera _forAdmin(Camera camera) {
    final level = motionMonitor?.levelOf(camera.id!);
    return AdminCamera(
      id: camera.id!,
      name: camera.name,
      enabled: camera.enabled,
      sourceUrl: camera.sourceUrl,
      smallSourceUrl: camera.smallSourceUrl,
      username: camera.sourceUsername,
      hasPassword: camera.sourcePassword != null,
      online: camera.online,
      lastSeenAt: camera.lastSeenAt,
      soundEnabled: camera.soundEnabled,
      motionEnabled: camera.motionEnabled,
      motionLimit: camera.motionLimit,
      motionNow: level?.now,
      motionPeak: level?.peakLastMinute,
      detectorVideo: motionMonitor?.videoOf(camera.id!),
    );
  }

  static String _required(String text, InputProblem ifMissing) =>
      _optional(text) ?? (throw InvalidInputException(problem: ifMissing));

  static String? _optional(String? text) {
    final trimmed = text?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }
}
