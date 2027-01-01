import 'package:path/path.dart' as p;
import 'package:serverpod/serverpod.dart';

import '../alerts/mail.dart';
import '../cameras/camera_source.dart';
import '../generated/protocol.dart';
import '../pictures/picture_store.dart';

/// The current settings, or the defaults if the admin has not changed any.
Future<AppSettings> loadSettings(Session session) async =>
    await AppSettings.db.findFirstRow(session, orderBy: (t) => t.id) ??
    AppSettings();

/// Saves the settings and makes [store] use them. Throws
/// [InvalidInputException] if something makes no sense. [smtpPassword] is a new
/// password for the mail server.
Future<void> saveSettings(
  Session session,
  AppSettings settings,
  PictureStore store, {
  String? smtpPassword,
}) async {
  _check(
    InputProblem.pictureIntervalOutOfRange,
    settings.pictureIntervalMinutes,
    0,
    1440,
  );
  _check(
    InputProblem.motionIntervalOutOfRange,
    settings.motionPictureSeconds,
    5,
    3600,
  );
  _check(InputProblem.keepAllDaysOutOfRange, settings.keepAllDays, 1, 3650);
  if (settings.keepHourlyDays case final days?) {
    _check(InputProblem.keepHourlyDaysOutOfRange, days, 0, 3650);
  }
  _check(
    InputProblem.diskAlertOutOfRange,
    settings.diskAlertGigabytes,
    1,
    10000,
  );
  _check(InputProblem.smtpPortOutOfRange, settings.smtpPort, 1, 65535);
  final saved = await loadSettings(session);
  final checked = checkedMail(
    settings,
    saved,
    cameraPasswords(session),
    password: smtpPassword,
  );
  final folder = _folderFrom(settings.pictureFolder);
  final changed = checked.copyWith(
    id: saved.id,
    pictureFolder: folder,
    movingPicturesFrom: folder == saved.pictureFolder
        ? saved.movingPicturesFrom
        : await _changeFolder(saved, folder, store),
  );
  if (changed.id == null) {
    await AppSettings.db.insertRow(session, changed);
  } else {
    await AppSettings.db.updateRow(session, changed);
  }
  await store.use(changed);
}

/// Moves pictures from the folder used before, if there is one.
Future<void> movePictures(Session session, PictureStore store) async {
  if (!store.isMoving) return;
  await store.moveRemaining();
  final done = (await loadSettings(session)).copyWith(movingPicturesFrom: null);
  await AppSettings.db.updateRow(
    session,
    done,
    columns: (t) => [t.movingPicturesFrom],
  );
  await store.use(done);
}

String? _folderFrom(String? input) {
  final folder = input?.trim() ?? '';
  if (folder.isEmpty) return null;
  if (!p.isAbsolute(folder)) {
    throw InvalidInputException(problem: InputProblem.folderPathNotFull);
  }
  return p.normalize(folder);
}

/// Checks the new folder. Returns the one to move pictures from, or null if it
/// is the same place.
Future<String?> _changeFolder(
  AppSettings saved,
  String? folder,
  PictureStore store,
) async {
  if (saved.movingPicturesFrom != null) {
    throw InvalidInputException(problem: InputProblem.picturesStillMoving);
  }
  final before = store.folderOf(saved);
  final same = await PictureStore.checkFolder(
    folder ?? store.defaultFolder,
    other: before,
  );
  return same ? null : before;
}

/// Throws [ifNot] when [value] is not from [lowest] to [highest].
void _check(InputProblem ifNot, int value, int lowest, int highest) {
  if (value < lowest || value > highest) {
    throw InvalidInputException(
      problem: ifNot,
      lowest: lowest.toDouble(),
      highest: highest.toDouble(),
    );
  }
}
