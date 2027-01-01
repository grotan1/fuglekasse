import 'dart:async';

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/js_interop.dart';
import 'package:universal_web/web.dart' as web;

import '../api.dart';
import '../language.dart';
import 'hls.dart';
import 'icon_button.dart';

extension type _Video(JSObject _) implements JSObject {
  /// Missing in some browsers.
  external _Tracks? get audioTracks;
}

extension type _Tracks(JSObject _) implements JSObject {
  external int get length;
}

/// Plays the live video of a camera and keeps trying to reconnect when it is lost.
class LivePlayer extends StatefulComponent {
  const LivePlayer({
    required this.slug,
    this.cameraId,
    this.preview = false,
    this.ownButtons = false,
    this.poster,
    super.key,
  });

  final String slug;

  /// Null for the first camera that sends video.
  final int? cameraId;

  /// Leaves out the buttons, for use inside a link.
  final bool preview;

  /// Shows our own buttons and not those of the browser. The latter have a
  /// clock, which means nothing for live video, buttons that are shown even when
  /// they do not work, and a fullscreen that leaves out the small window.
  final bool ownButtons;

  /// Address of a picture to show until the video starts.
  final String? poster;

  @override
  State<LivePlayer> createState() => _LivePlayerState();
}

enum _Status { connecting, live, lost }

class _LivePlayerState extends State<LivePlayer> {
  static const _firstRetry = Duration(seconds: 2);
  static const _slowestRetry = Duration(seconds: 30);

  final _videoKey = GlobalNodeKey<web.HTMLVideoElement>();
  var _status = _Status.connecting;
  var _retryDelay = _firstRetry;
  Hls? _hls;

  /// The address in the video element. Jaspr removes attributes it does not know
  /// about each time it updates an element, and without this one the video never
  /// starts if that happens before the browser has begun to load it.
  String? _src;
  Timer? _retry;

  /// Runs for a moment after the video stopped filling the screen on an iPhone.
  Timer? _leftFullscreen;
  var _paused = false;
  var _muted = true;
  var _hasSound = false;

  @override
  void initState() {
    super.initState();
    context.binding.addPostFrameCallback(_connect);
  }

  @override
  void didUpdateComponent(LivePlayer oldComponent) {
    super.didUpdateComponent(oldComponent);
    // Nobody expects sound from the small window.
    if (component.preview) _videoKey.currentNode?.muted = true;
  }

  /// Asks for the address each time, since the camera may have been replaced.
  Future<void> _connect() async {
    final String url;
    try {
      final stream = await api.stream.open(component.slug, cameraId: component.cameraId);
      if (stream == null) return _onLost();
      url = stream.hlsUrl;
    } catch (_) {
      return _onLost();
    }

    final video = _videoKey.currentNode;
    if (!mounted || video == null) return;

    // Browsers only start video by themselves when it is muted, unless the
    // visitor has turned on the sound. The attribute alone is not enough for
    // elements created by a script.
    video.muted = _muted;

    if (Hls.isSupported()) {
      final hls = _hls = Hls();
      hls.on('hlsError', _onHlsError.toJS);
      hls.on('hlsBufferCreated', _onBufferCreated.toJS);
      hls.loadSource(url);
      hls.attachMedia(video);
    } else {
      video.src = url;
    }
    _src = video.getAttribute('src');
  }

  void _onHlsError(JSAny? event, HlsErrorData error) {
    if (error.fatal) _onLost();
  }

  void _onBufferCreated(JSAny? event, HlsBufferData data) {
    final HlsTracks(:audio, :audiovideo) = data.tracks;
    if (mounted) setState(() => _hasSound = audio != null || audiovideo != null);
  }

  void _togglePause() {
    final video = _videoKey.currentNode;
    if (video == null) return;
    _leftFullscreen?.cancel();
    video.paused ? _playLive() : video.pause();
  }

  /// iPhones pause the video when it no longer fills the screen, and once more
  /// about half a second later. Nobody expects that from live video.
  void _onLeftFullscreen() {
    _leftFullscreen?.cancel();
    _leftFullscreen = Timer(const Duration(seconds: 2), () {});
    _playLive();
  }

  void _onPause() {
    if (_leftFullscreen?.isActive ?? false) return _playLive();
    setState(() => _paused = true);
  }

  /// Goes on from now, and not from where it stopped.
  void _playLive() {
    final video = _videoKey.currentNode;
    if (video == null) return;
    if (_hls?.liveSyncPosition case final live?) video.currentTime = live;
    // Stays paused if the browser refuses, and then the button can be used.
    unawaited(video.play().toDart.then((_) {}, onError: (_) {}));
  }

  void _toggleSound() {
    final video = _videoKey.currentNode;
    if (video != null) video.muted = !video.muted;
  }

  void _onPlaying() {
    _retryDelay = _firstRetry;
    // Without hls.js the browser knows whether there is sound.
    final video = _videoKey.currentNode;
    if (_hls == null && video != null) {
      final hasSound = (_Video(video).audioTracks?.length ?? 0) > 0;
      if (hasSound != _hasSound) setState(() => _hasSound = hasSound);
    }
    if (_status != _Status.live) setState(() => _status = _Status.live);
  }

  void _onLost() {
    if (!mounted || (_retry?.isActive ?? false)) return;
    _hls?.destroy();
    _hls = null;
    _src = null;
    setState(() => _status = _Status.lost);

    _retry = Timer(_retryDelay, _connect);
    _retryDelay *= 2;
    if (_retryDelay > _slowestRetry) _retryDelay = _slowestRetry;
  }

  @override
  void dispose() {
    _retry?.cancel();
    _leftFullscreen?.cancel();
    _hls?.destroy();
    super.dispose();
  }

  @override
  Component build(BuildContext context) {
    final texts = context.texts;
    return div(classes: 'player', [
      video(
        key: _videoKey,
        src: _src,
        autoplay: true,
        controls: !component.preview && !component.ownButtons,
        poster: component.poster,
        muted: true,
        attributes: {'playsinline': ''},
        events: {
          'playing': (_) => _onPlaying(),
          'play': (_) => setState(() => _paused = false),
          'pause': (_) => _onPause(),
          'volumechange': (_) => setState(() => _muted = _videoKey.currentNode?.muted ?? true),
          'error': (_) => _onLost(),
          'webkitendfullscreen': (_) => _onLeftFullscreen(),
        },
        [],
      ),
      span(
        classes: 'badge ${_status == _Status.live && _paused ? 'paused' : _status.name}',
        attributes: {'role': 'status'},
        [
          .text(switch (_status) {
            _Status.connecting => texts.connecting,
            _Status.live => _paused ? texts.paused : texts.live,
            _Status.lost => texts.signalLost,
          }),
        ],
      ),
      if (component.ownButtons && !component.preview && _status == _Status.live)
        div(classes: 'controls', [
          if (_hasSound)
            IconButton(
              key: const ValueKey('sound'),
              name: _muted ? texts.turnSoundOn : texts.turnSoundOff,
              shape: _muted
                  ? 'M4 9v6h4l5 4V5L8 9zM17 9.5l5 5M22 9.5l-5 5'
                  : 'M4 9v6h4l5 4V5L8 9zM17 9a4.5 4.5 0 0 1 0 6M19.5 6.5a8 8 0 0 1 0 11',
              onClick: (_) => _toggleSound(),
            ),
          IconButton(
            key: const ValueKey('pause'),
            name: _paused ? texts.resume : texts.pause,
            shape: _paused ? 'M8 5l11 7-11 7z' : 'M8 5v14M16 5v14',
            onClick: (_) => _togglePause(),
          ),
        ]),
    ]);
  }
}
