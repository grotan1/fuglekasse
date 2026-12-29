import 'dart:async';

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/js_interop.dart';
import 'package:universal_web/web.dart' as web;

import 'hls.dart';

/// Plays a live HLS stream and keeps trying to reconnect when it is lost.
class LivePlayer extends StatefulComponent {
  const LivePlayer({required this.hlsUrl, super.key});

  final String hlsUrl;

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

  void _connect() {
    final video = _videoKey.currentNode;
    if (!mounted || video == null) return;

    // Browsers only start video by themselves when it is muted. The attribute
    // alone is not enough for elements created by a script.
    video.muted = true;

    if (Hls.isSupported()) {
      final hls = _hls = Hls();
      hls.on('hlsError', _onHlsError.toJS);
      hls.loadSource(component.hlsUrl);
      hls.attachMedia(video);
    } else {
      video.src = component.hlsUrl;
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
        controls: true,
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
            _Status.connecting => 'Connecting…',
            _Status.live => 'Live',
            _Status.lost => 'No signal, trying again…',
          }),
        ],
      ),
    ]);
  }
}
