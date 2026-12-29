import 'package:path/path.dart' as p;
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../pictures/picture_store.dart';

/// The current settings, or the defaults if the admin has not changed any.
Future<AppSettings> loadSettings(Session session) async =>
    await AppSettings.db.findFirstRow(session, orderBy: (t) => t.id) ??
    AppSettings();

/// Saves the settings and makes [store] use them. Throws
/// [InvalidInputException] if something makes no sense.
Future<void> saveSettings(
  Session session,
  AppSettings settings,
  PictureStore store,
) async {
  _check(
    'Tid mellom bildene',
    settings.pictureIntervalMinutes,
    0,
    1440,
    'minutter',
  );
  _check(
    'Tid mellom bildene når noe beveger seg',
    settings.motionPictureSeconds,
    5,
    3600,
    'sekunder',
  );
  _check('Behold alle bilder', settings.keepAllDays, 1, 3650, 'dager');
  if (settings.keepHourlyDays case final days?) {
    _check('Behold ett bilde i timen', days, 0, 3650, 'dager');
  }
  final saved = await loadSettings(session);
  final folder = _folderFrom(settings.pictureFolder);
  final changed = settings.copyWith(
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
    throw InvalidInputException(
      message: 'Skriv hele stien til mappen, for eksempel /bilder.',
    );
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
    throw InvalidInputException(
      message:
          'Bildene flyttes fortsatt etter forrige endring. '
          'Vent til det er ferdig før du velger en ny mappe.',
    );
  }
  final before = store.folderOf(saved);
  final same = await PictureStore.checkFolder(
    folder ?? store.defaultFolder,
    other: before,
  );
  return same ? null : before;
}

void _check(String name, int value, int lowest, int highest, String unit) {
  if (value < lowest || value > highest) {
    throw InvalidInputException(
      message: '«$name» må være fra $lowest til $highest $unit.',
    );
  }
}
