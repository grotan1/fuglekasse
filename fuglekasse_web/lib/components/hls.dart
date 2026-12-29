import 'package:universal_web/js_interop.dart';

/// The parts of hls.js that the player uses. The script is loaded in
/// web/index.html. See https://github.com/video-dev/hls.js/blob/master/docs/API.md
@JS('Hls')
extension type Hls._(JSObject _) implements JSObject {
  external factory Hls();

  /// False on iPhones, where the browser plays HLS by itself.
  external static bool isSupported();

  external void loadSource(String url);
  external void attachMedia(JSObject video);
  external void on(String event, JSFunction listener);
  external void destroy();

  /// The time in the video that is as close to live as it can play.
  external double? get liveSyncPosition;
}

/// Sent with the `hlsBufferCreated` event, when it is known what the stream has.
extension type HlsBufferData._(JSObject _) implements JSObject {
  external HlsTracks get tracks;
}

extension type HlsTracks._(JSObject _) implements JSObject {
  external JSObject? get audio;

  /// Sound and video in one.
  external JSObject? get audiovideo;
}

/// Sent with the `hlsError` event.
extension type HlsErrorData._(JSObject _) implements JSObject {
  /// True when hls.js has given up.
  external bool get fatal;
  external String get details;
}
