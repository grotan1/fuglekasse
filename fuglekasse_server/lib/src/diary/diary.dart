import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Notes what happened in a picture or clip with this key. If it is in the diary
/// already, that entry is changed. Throws [InvalidInputException] if the picture
/// is gone.
Future<void> addToDiary(
  Session session,
  UuidValue key,
  DiaryKind kind,
  String? note,
) async {
  final snapshot = await Snapshot.db.findFirstRow(
    session,
    where: (t) => t.fileKey.equals(key),
    include: Snapshot.include(camera: Camera.include()),
  );
  final clip = snapshot != null
      ? null
      : await Clip.db.findFirstRow(
          session,
          where: (t) => t.fileKey.equals(key),
          include: Clip.include(camera: Camera.include()),
        );
  final camera = snapshot?.camera ?? clip?.camera;
  if (camera == null) {
    throw InvalidInputException(problem: InputProblem.pictureGone);
  }
  final existing = await DiaryEntry.db.findFirstRow(
    session,
    where: (t) => snapshot != null
        ? t.snapshotId.equals(snapshot.id)
        : t.clipId.equals(clip!.id),
  );
  if (existing != null) {
    await DiaryEntry.db.updateRow(
      session,
      existing.copyWith(kind: kind, note: note),
    );
    return;
  }
  await DiaryEntry.db.insertRow(
    session,
    DiaryEntry(
      birdhouseId: camera.birdhouseId,
      kind: kind,
      happenedAt: snapshot?.takenAt ?? clip!.startedAt,
      note: note,
      snapshotId: snapshot?.id,
      clipId: clip?.id,
    ),
  );
}

/// The pictures and clips of a box that are in its diary, and must be kept.
Future<({Set<int> snapshots, Set<int> clips})> keptForDiary(
  Session session,
  int birdhouseId,
) async {
  final entries = await DiaryEntry.db.find(
    session,
    where: (t) => t.birdhouseId.equals(birdhouseId),
  );
  return (
    snapshots: {for (final entry in entries) ?entry.snapshotId},
    clips: {for (final entry in entries) ?entry.clipId},
  );
}
