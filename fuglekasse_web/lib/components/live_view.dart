import 'dart:async';

import 'package:fuglekasse_client/fuglekasse_client.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/js_interop.dart';
import 'package:universal_web/web.dart' as web;

import '../api.dart';
import '../browser_storage.dart';
import '../language.dart';
import 'field.dart';
import 'icon_button.dart';
import 'live_player.dart';
import 'loader.dart';

extension type _Document(JSObject _) implements JSObject {
  external bool? get fullscreenEnabled;
}

/// Whether other things than a video can fill the screen. They cannot on
/// iPhones, where the property is missing.
final _canEnlargePage = _Document(web.document).fullscreenEnabled ?? false;

extension type _Video(JSObject _) implements JSObject {
  /// False until the video has begun to load. Missing in some browsers.
  external bool? get webkitSupportsFullscreen;
  external void webkitEnterFullscreen();
}

/// Whether a video can fill the screen by itself. Used where other things cannot,
/// as on iPhones.
final _canEnlargeVideo = _Video(web.HTMLVideoElement()).webkitSupportsFullscreen != null;

/// Live video from a camera in a box when it is online, and otherwise its last
/// picture. Changes by itself when the camera goes on or off.
class LiveView extends StatefulComponent {
  const LiveView({required this.slug, required this.onGone, required this.onPicturesDeleted, super.key});

  final String slug;

  /// Called when visitors may no longer see the box.
  final void Function() onGone;

  /// Called when pictures of the box have been deleted, or may have been while
  /// the server could not be reached.
  final void Function() onPicturesDeleted;

  @override
  State<LiveView> createState() => _LiveViewState();
}

class _LiveViewState extends State<LiveView> {
  static const _retryDelay = Duration(seconds: 5);

  BoxStatus? _status;

  /// The camera that is shown.
  int? _cameraId;

  /// The one in a small window on top of it, if any.
  int? _smallId;

  /// The video with the small window on top.
  final _screenKey = GlobalNodeKey<web.HTMLDivElement>();
  var _fullscreen = false;
  var _failed = false;

  /// Goes up to get the last picture again.
  var _deletions = 0;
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
          _onStatus,
          onError: (_) => _onLost(),
          onDone: _onEnded,
          cancelOnError: true,
        );
  }

  void _onStatus(BoxStatus status) {
    final before = _status;
    final deleted = _failed || (before != null && status.pictureDeletions != before.pictureDeletions);
    setState(() {
      if (before == null) _useEarlierChoices(status.cameras);
      _status = status;
      if (!status.cameras.any((camera) => camera.id == _cameraId)) {
        final online = status.cameras.where((camera) => camera.online);
        _cameraId = (online.firstOrNull ?? status.cameras.firstOrNull)?.id;
      }
      if (_smallId == _cameraId || !status.cameras.any((camera) => camera.id == _smallId)) {
        _smallId = null;
      }
      _failed = false;
      if (deleted) _deletions++;
    });
    if (deleted) component.onPicturesDeleted();
  }

  String get _cameraChoice => 'choice_camera_${component.slug}';
  String get _smallChoice => 'choice_small_${component.slug}';

  /// Starts with what the visitor chose the last time. A camera that is offline
  /// is not shown first, but is still remembered.
  void _useEarlierChoices(List<CameraStatus> cameras) {
    final chosen = BrowserStorage.read(_cameraChoice);
    _cameraId = cameras.where((camera) => camera.online && '${camera.id}' == chosen).firstOrNull?.id;
    _smallId = int.tryParse(BrowserStorage.read(_smallChoice) ?? '');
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

  /// Shows another camera. If it is in the small window, the two change places.
  void _choose(int cameraId) {
    if (cameraId == _cameraId) return;
    if (cameraId == _smallId) _chooseSmall(_cameraId);
    setState(() => _cameraId = cameraId);
    BrowserStorage.save(_cameraChoice, '$cameraId');
  }

  /// Shows a camera in the small window, or none.
  void _chooseSmall(int? cameraId) {
    setState(() => _smallId = cameraId);
    BrowserStorage.save(_smallChoice, cameraId?.toString());
  }

  /// The button of the browser only enlarges the video itself, and not the small
  /// window on top of it. On iPhones nothing else is possible.
  void _toggleFullscreen() {
    if (!_canEnlargePage) {
      final video = _screenKey.currentNode?.querySelector(':scope > div:not(.small) video');
      if (video != null && (_Video(video).webkitSupportsFullscreen ?? false)) {
        _Video(video).webkitEnterFullscreen();
      }
    } else if (_fullscreen) {
      web.document.exitFullscreen();
    } else {
      _screenKey.currentNode?.requestFullscreen();
    }
  }

  void _onFullscreenChange() {
    final screen = _screenKey.currentNode;
    setState(() => _fullscreen = screen != null && web.document.fullscreenElement == screen);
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
    final texts = context.texts;
    final status = _status;
    if (status == null) {
      // Video may work even if the status does not.
      return _failed ? LivePlayer(slug: component.slug) : div(classes: 'player', []);
    }
    final BoxStatus(:cameras, :viewers) = status;
    final camera = cameras.where((camera) => camera.id == _cameraId).firstOrNull;
    if (camera == null) {
      return p(classes: 'message', [.text(texts.boxHasNoCamera)]);
    }
    final others = cameras.where((other) => other.id != camera.id).toList();
    return .fragment([
      div(
        key: _screenKey,
        classes: 'screen',
        events: {'fullscreenchange': (_) => _onFullscreenChange()},
        [
          // Always in the same order, so that both videos keep playing when they
          // change places.
          for (final shown in cameras)
            if (shown.id == camera.id || shown.id == _smallId)
              div(
                key: ValueKey('${shown.id} ${shown.online}'),
                classes: shown.id == camera.id ? null : 'small',
                [
                  if (shown.online)
                    LivePlayer(
                      slug: component.slug,
                      cameraId: shown.id,
                      preview: shown.id != camera.id,
                      ownButtons: _canEnlargePage || _canEnlargeVideo,
                    )
                  else
                    _Offline(key: ValueKey(_deletions), slug: component.slug, cameraId: shown.id),
                  if (shown.id != camera.id)
                    button(
                      attributes: {'aria-label': texts.showLarge(shown.name), 'title': shown.name},
                      onClick: () => _choose(shown.id),
                      [],
                    ),
                ],
              ),
          if (_canEnlargePage ? camera.online || _smallId != null || _fullscreen : _canEnlargeVideo && camera.online)
            IconButton(
              key: const ValueKey('fullscreen'),
              classes: 'fullscreen',
              name: _fullscreen ? texts.exitFullscreen : texts.fullscreen,
              shape: _fullscreen ? 'M9 4v5H4M15 4v5h5M9 20v-5H4M15 20v-5h5' : 'M4 9V4h5M20 9V4h-5M4 15v5h5M20 15v5h-5',
              onClick: (_) => _toggleFullscreen(),
            ),
        ],
      ),
      if (cameras.length > 1)
        div(
          classes: 'choices',
          attributes: {'role': 'group', 'aria-label': texts.chooseCamera},
          [
            for (final choice in cameras)
              button(
                key: ValueKey(choice.id),
                classes: 'plain status ${choice.online ? 'on' : 'off'}',
                attributes: {'aria-pressed': '${choice.id == camera.id}'},
                onClick: () => _choose(choice.id),
                [
                  .text(
                    [
                      choice.name,
                      if (!choice.online) texts.isOffline else if (choice.moving) texts.isMoving,
                    ].join(' · '),
                  ),
                ],
              ),
          ],
        ),
      if (others case [final other])
        CheckField(
          name: texts.smallWindow,
          hint: texts.smallWindowForOther,
          value: _smallId != null,
          onChange: (value) => _chooseSmall(value ? other.id : null),
        )
      else if (others.isNotEmpty)
        ChoiceField(
          name: texts.smallWindow,
          hint: texts.smallWindowForMany,
          value: _smallId,
          choices: {
            null: texts.smallWindowOff,
            for (final other in others) other.id: [other.name, if (!other.online) texts.isOffline].join(' · '),
          },
          onChange: _chooseSmall,
        ),
      p(classes: 'muted', [
        .text(
          camera.online
              ? [texts.watchingNow(viewers), if (camera.moving) texts.somethingMoves].join(' · ')
              : switch (camera.lastSeenAt) {
                  final time? => texts.offlineSince(texts.when(time)),
                  null => texts.noVideoSoFar,
                },
        ),
      ]),
    ]);
  }
}

/// The last picture from a camera that is not sending video.
class _Offline extends StatelessComponent {
  const _Offline({required this.slug, required this.cameraId, super.key});

  final String slug;
  final int cameraId;

  @override
  Component build(BuildContext context) {
    final texts = context.texts;
    return div(classes: 'player offline', [
      Loader(
        load: () => api.snapshot.list(slug, limit: 1, onlyMotion: false, cameraId: cameraId),
        builder: (pictures) => .fragment([
          for (final picture in pictures) img(src: picture.url, alt: texts.lastPicture(texts.when(picture.takenAt))),
        ]),
      ),
      span(classes: 'badge', attributes: {'role': 'status'}, [.text(texts.offline)]),
    ]);
  }
}
