import '../generated/protocol.dart';

/// Decides whether to look for movement in the small or the large video of each
/// camera.
///
/// The large one is used for a while when the small one did not work, so that
/// movement is still found.
class VideoChoice {
  /// How long to use the large video before trying the small one again.
  static const retryAfter = Duration(hours: 1);

  final _failures =
      <int, ({String small, DetectorVideo use, DateTime until})>{};

  /// What to use for a camera now. [small] is the address of its small video,
  /// or null if it has none.
  DetectorVideo use(int cameraId, String? small, DateTime now) {
    if (small == null) return DetectorVideo.large;
    final failure = _failures[cameraId];
    // Another address or password can work better.
    if (failure == null ||
        failure.small != small ||
        !now.isBefore(failure.until)) {
      return DetectorVideo.small;
    }
    return failure.use;
  }

  /// Notes that [small] could not be used, and that [use] must be used instead.
  void failed(int cameraId, String small, DetectorVideo use, DateTime now) =>
      _failures[cameraId] = (
        small: small,
        use: use,
        until: now.add(retryAfter),
      );

  /// Forgets the cameras that are not in [cameraIds], so that the small video is
  /// tried again when they come back.
  void keepOnly(Set<int> cameraIds) =>
      _failures.removeWhere((id, _) => !cameraIds.contains(id));
}
