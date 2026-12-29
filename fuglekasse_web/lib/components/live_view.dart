import 'dart:async';

import 'package:fuglekasse_client/fuglekasse_client.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../api.dart';
import '../format.dart';
import 'live_player.dart';
import 'loader.dart';

/// Live video from a box when its camera is online, and otherwise the last
/// picture. Changes by itself when the camera goes on or off.
class LiveView extends StatefulComponent {
  const LiveView({required this.slug, required this.onGone, super.key});

  final String slug;

  /// Called when visitors may no longer see the box.
  final void Function() onGone;

  @override
  State<LiveView> createState() => _LiveViewState();
}

class _LiveViewState extends State<LiveView> {
  static const _retryDelay = Duration(seconds: 5);

  BoxStatus? _status;
  var _failed = false;
  StreamSubscription<BoxStatus>? _subscription;
  Timer? _retry;

  @override
  void initState() {
    super.initState();
    _watch();
  }

  void _watch() {
    _subscription = api.stream
        .watchStatus(component.slug)
        .listen(
          (status) => setState(() {
            _status = status;
            _failed = false;
          }),
          onError: (_) => _onLost(),
          onDone: _onEnded,
          cancelOnError: true,
        );
  }

  /// The server ends the stream when the box is hidden or removed. It also ends
  /// when the server restarts, so ask before giving up.
  Future<void> _onEnded() async {
    try {
      if (await api.birdhouse.getBySlug(component.slug) == null) {
        if (mounted) component.onGone();
        return;
      }
    } catch (_) {
      // The server is away. Try again below.
    }
    _onLost();
  }

  void _onLost() {
    if (!mounted) return;
    setState(() => _failed = true);
    _retry = Timer(_retryDelay, _watch);
  }

  @override
  void dispose() {
    _retry?.cancel();
    unawaited(_subscription?.cancel());
    super.dispose();
  }

  @override
  Component build(BuildContext context) {
    final status = _status;
    if (status == null) {
      // Video may work even if the status does not.
      return _failed ? LivePlayer(slug: component.slug) : div(classes: 'player', []);
    }
    if (!status.hasCamera) {
      return p(classes: 'message', [.text('Kassen har ikke noe kamera akkurat nå.')]);
    }
    return .fragment([
      if (status.online) LivePlayer(slug: component.slug) else _Offline(slug: component.slug),
      p(classes: 'muted', [
        .text(
          status.online
              ? '${status.viewers} ser på nå${status.moving ? ' · Noe beveger seg' : ''}'
              : switch (status.lastSeenAt) {
                  final time? =>
                    'Kameraet er frakoblet, sist sett ${formatWhen(time)}. Videoen starter av seg selv når det er tilbake.',
                  null => 'Kameraet har ikke sendt video ennå.',
                },
        ),
      ]),
    ]);
  }
}

/// The last picture from a camera that is not sending video.
class _Offline extends StatelessComponent {
  const _Offline({required this.slug});

  final String slug;

  @override
  Component build(BuildContext context) {
    return div(classes: 'player offline', [
      Loader(
        load: () => api.snapshot.list(slug, limit: 1, onlyMotion: false),
        builder: (pictures) => .fragment([
          for (final picture in pictures)
            img(src: picture.url, alt: 'Det siste bildet, tatt ${formatWhen(picture.takenAt)}'),
        ]),
      ),
      span(classes: 'badge', attributes: {'role': 'status'}, [.text('Frakoblet')]),
    ]);
  }
}
