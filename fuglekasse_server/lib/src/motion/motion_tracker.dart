/// What happened to the movement after a new measurement.
enum MotionChange { started, ended }

/// Decides when movement starts and ends, from how much of the picture changes.
///
/// Knows nothing about video or databases, so that the rules are easy to test.
class MotionTracker {
  /// Nothing counts before [start], since the first pictures can be damaged.
  MotionTracker({
    required this.limit,
    required this.pictureInterval,
    required DateTime start,
  }) : _ignoreUntil = start;

  /// More than this at once is a lamp or the sun, or the camera switching
  /// between day and night. Then the picture needs [_settleTime] to calm down.
  static const lightChange = 60.0;
  static const _settleTime = Duration(seconds: 5);

  /// Movement has ended when nothing has moved for this long.
  static const quietTime = Duration(seconds: 30);

  /// How much of the picture must change to count as movement, in percent.
  double limit;

  /// The shortest time between two pictures. A bird that sits in the box all
  /// day would otherwise fill the disk.
  Duration pictureInterval;

  DateTime _ignoreUntil;
  DateTime? _lastPicture;
  var _inARow = 0;

  bool get isMoving => _isMoving;
  var _isMoving = false;

  /// The last movement in the current or latest period.
  DateTime? get lastMovement => _lastMovement;
  DateTime? _lastMovement;

  /// The most that changed at once in the current or latest period.
  double get peak => _peak;
  var _peak = 0.0;

  /// Call this about twice a second. [changed] is in percent.
  MotionChange? add(DateTime time, double changed) {
    if (changed > lightChange) _ignoreUntil = time.add(_settleTime);
    final counts = changed > limit && !time.isBefore(_ignoreUntil);
    _inARow = counts ? _inARow + 1 : 0;

    if (_isMoving) {
      if (counts) {
        _lastMovement = time;
        if (changed > _peak) _peak = changed;
      } else if (time.difference(_lastMovement!) >= quietTime) {
        _isMoving = false;
        return MotionChange.ended;
      }
      return null;
    }
    // Twice in a row, so that a single flicker does not count.
    if (_inARow < 2) return null;
    _isMoving = true;
    _lastMovement = time;
    _peak = changed;
    return MotionChange.started;
  }

  /// Whether to save a picture of the movement now. The answer is only yes
  /// once for each picture.
  bool takePicture(DateTime time) {
    final last = _lastPicture;
    if (_lastMovement != time || !_isMoving) return false;
    if (last != null && time.difference(last) < pictureInterval) return false;
    _lastPicture = time;
    return true;
  }
}
