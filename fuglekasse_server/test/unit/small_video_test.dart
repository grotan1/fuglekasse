import 'package:fuglekasse_server/src/cameras/camera_passwords.dart';
import 'package:fuglekasse_server/src/cameras/camera_source.dart';
import 'package:fuglekasse_server/src/generated/protocol.dart';
import 'package:fuglekasse_server/src/motion/key_frames.dart';
import 'package:fuglekasse_server/src/motion/video_choice.dart';
import 'package:test/test.dart';

void main() {
  final start = DateTime.utc(2027, 5);
  DateTime after(num seconds) =>
      start.add(Duration(milliseconds: (seconds * 1000).round()));

  group('Key frames', () {
    /// Whether they are too few [at] a time, when they came at [seconds].
    bool tooFew(List<num> seconds, {required num at}) {
      final rhythm = KeyFrameRhythm()..start(start);
      for (final second in seconds) {
        rhythm.add(after(second));
      }
      return rhythm.isTooSlow(after(at));
    }

    test('are enough when they come every few seconds', () {
      expect(tooFew([1, 3, 5, 7], at: 8), isFalse);
      expect(tooFew([9, 14, 19, 24], at: 28), isFalse, reason: 'slow start');
    });

    test('are too few when they come seldom', () {
      expect(tooFew([1, 11], at: 12), isFalse, reason: 'could be the network');
      expect(tooFew([1, 11, 13], at: 14), isFalse, reason: 'it was');
      expect(tooFew([1, 11, 21], at: 22), isTrue);
    });

    test('are too few when none come', () {
      expect(tooFew([], at: 29), isFalse);
      expect(tooFew([], at: 31), isTrue);
      expect(tooFew([1, 3], at: 34), isTrue);
    });

    test('are not missed when nobody asks for them', () {
      final rhythm = KeyFrameRhythm()
        ..start(start)
        ..stop();
      expect(rhythm.isTooSlow(after(1000)), isFalse);
    });
  });

  group('The video to look for movement in', () {
    late VideoChoice choice;
    setUp(() => choice = VideoChoice());

    test('is the small one if there is one', () {
      expect(choice.use(1, null, start), DetectorVideo.large);
      expect(choice.use(1, 'a', start), DetectorVideo.small);
    });

    test('is the large one for a while when the small one fails', () {
      choice.failed(1, 'a', DetectorVideo.largeSmallFailed, start);
      expect(choice.use(1, 'a', after(3599)), DetectorVideo.largeSmallFailed);
      expect(choice.use(2, 'a', after(3599)), DetectorVideo.small);
      expect(choice.use(1, 'a', after(3600)), DetectorVideo.small);
    });

    test('is the small one again when something has changed', () {
      choice.failed(1, 'a', DetectorVideo.largeFewKeyFrames, start);
      expect(choice.use(1, 'b', start), DetectorVideo.small);
      expect(choice.use(1, null, start), DetectorVideo.large);
      // The camera has been away.
      choice
        ..keepOnly({2})
        ..keepOnly({1, 2});
      expect(choice.use(1, 'a', start), DetectorVideo.small);
    });
  });

  test('the small video is read with the login of the camera', () {
    final passwords = CameraPasswords('ab' * 32);
    final camera = Camera(
      birdhouseId: 1,
      name: 'Lid',
      streamPath: 'a',
      sourceUrl: 'rtsp://192.0.2.1/a',
      sourceUsername: 'bird',
      sourcePassword: passwords.encrypt('p@ss'),
    );
    expect(smallSourceWithLogin(camera, passwords), isNull);
    expect(
      smallSourceWithLogin(
        camera.copyWith(smallSourceUrl: 'rtsp://192.0.2.1/b'),
        passwords,
      ),
      'rtsp://bird:p%40ss@192.0.2.1/b',
    );
  });
}
