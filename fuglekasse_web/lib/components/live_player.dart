import 'dart:async';

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/js_interop.dart';
import 'package:universal_web/web.dart' as web;

import '../api.dart';
import 'hls.dart';

/// Plays the live video of a box and keeps trying to reconnect when it is lost.
class LivePlayer extends StatefulComponent {
  const LivePlayer({required this.slug, this.preview = false, this.poster, super.key});

  final String slug;

  /// Leaves out the buttons, for use inside a link.
  final bool preview;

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
  Timer? _retry;

  @override
  void initState() {
    super.initState();
    context.binding.addPostFrameCallback(_connect);
  }

  /// Asks for the address each time, since the camera may have been replaced.
  Future<void> _connect() async {
    final String url;
    try {
      final stream = await api.stream.open(component.slug);
      if (stream == null) return _onLost();
      url = stream.hlsUrl;
    } catch (_) {
      return _onLost();
    }

    final video = _videoKey.currentNode;
    if (!mounted || video == null) return;

    // Browsers only start video by themselves when it is muted. The attribute
    // alone is not enough for elements created by a script.
    video.muted = true;

    if (Hls.isSupported()) {
      final hls = _hls = Hls();
      hls.on('hlsError', _onHlsError.toJS);
      hls.loadSource(url);
      hls.attachMedia(video);
    } else {
      video.src = url;
    }
  }

  void _onHlsError(JSAny? event, HlsErrorData error) {
    if (error.fatal) _onLost();
  }

  void _onPlaying() {
    _retryDelay = _firstRetry;
    if (_status != _Status.live) setState(() => _status = _Status.live);
  }

  void _onLost() {
    if (!mounted || (_retry?.isActive ?? false)) return;
    _hls?.destroy();
    _hls = null;
    setState(() => _status = _Status.lost);

    _retry = Timer(_retryDelay, _connect);
    _retryDelay *= 2;
    if (_retryDelay > _slowestRetry) _retryDelay = _slowestRetry;
  }

  @override
  void dispose() {
    _retry?.cancel();
    _hls?.destroy();
    super.dispose();
  }

  @override
  Component build(BuildContext context) {
    return div(classes: 'player', [
      video(
        key: _videoKey,
        autoplay: true,
        controls: !component.preview,
        poster: component.poster,
        muted: true,
        attributes: {'playsinline': ''},
        events: {
          'playing': (_) => _onPlaying(),
          'error': (_) => _onLost(),
        },
        [],
      ),
      span(
        classes: 'badge ${_status.name}',
        attributes: {'role': 'status'},
        [
          .text(switch (_status) {
            _Status.connecting => 'Kobler til…',
            _Status.live => 'Direkte',
            _Status.lost => 'Mistet signalet, prøver igjen…',
          }),
        ],
      ),
    ]);
  }
}
