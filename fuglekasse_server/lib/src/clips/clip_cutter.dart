import 'dart:typed_data';

/// What the admin has chosen for the clips from a box.
typedef ClipRules = ({
  /// How long a clip can be.
  Duration longest,

  /// The shortest time from one clip starts until the next one does. A bird
  /// that sits in the box all day would otherwise fill the disk.
  Duration pause,
});

/// Decides which parts of a video become clips.
///
/// Knows nothing about cameras or files, so that the rules are easy to test.
class ClipCutter {
  ClipCutter(this.rules);

  /// How much to show from before the movement, and after it.
  static const before = Duration(seconds: 5);
  static const after = Duration(seconds: 5);

  ClipRules rules;

  /// The newest video, which is needed if something moves now.
  final _recent = <({DateTime from, DateTime to, Uint8List bytes})>[];
  DateTime? _lastPart;
  DateTime? _lastClip;
  DateTime? _lastMovement;

  /// When the video in the current or latest clip starts.
  DateTime? get from => _from;
  DateTime? _from;

  bool get isRecording => _isRecording;
  var _isRecording = false;

  /// Call this for each movement. Returns the video from just before, if a new
  /// clip starts here.
  List<Uint8List>? onMovement(DateTime time) {
    _lastMovement = time;
    final newest = _lastPart;
    if (_isRecording || newest == null) return null;
    final last = _lastClip;
    if (last != null && time.difference(last) < rules.pause) return null;
    _isRecording = true;
    _lastClip = time;
    _dropOld(time);
    // Empty if the camera seldom sends a whole picture. Then the next part has
    // what is needed.
    _from = _recent.firstOrNull?.from ?? newest;
    final parts = [for (final part in _recent) part.bytes];
    _recent.clear();
    return parts;
  }

  /// Call this when a part of the video has come. Returns whether it belongs to
  /// the clip. Look at [isRecording] afterwards to see if it was the last one.
  bool onVideo(DateTime time, Uint8List bytes) {
    final from = _lastPart ?? time;
    _lastPart = time;
    if (!_isRecording) {
      _recent.add((from: from, to: time, bytes: bytes));
      _dropOld(time);
      return false;
    }
    // Another part like this one must not bring it further from the length that
    // was chosen.
    final withHalfOfNext = time.add(time.difference(from) ~/ 2);
    _isRecording =
        withHalfOfNext.difference(_from!) < rules.longest &&
        time.difference(_lastMovement!) < after;
    return true;
  }

  void _dropOld(DateTime now) =>
      _recent.removeWhere((part) => now.difference(part.to) >= before);

  /// Call this when the video is lost. It does not go on where it was.
  void onLost() {
    _isRecording = false;
    _lastPart = null;
    _recent.clear();
  }
}
