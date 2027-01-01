import 'dart:async';

import 'package:fuglekasse_client/fuglekasse_client.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/web.dart' as web;

import '../language.dart';
import 'icon_button.dart';

/// Plays the pictures from a day like a film. They are only fetched when they
/// are about to be shown.
class TimeLapse extends StatefulComponent {
  const TimeLapse({
    required this.frames,
    required this.index,
    required this.playing,
    required this.onSeek,
    required this.onPlaying,
    super.key,
  });

  final List<TimeLapseFrame> frames;

  /// The picture that is shown.
  final int index;
  final bool playing;
  final void Function(int index) onSeek;
  final void Function(bool playing) onPlaying;

  @override
  State<TimeLapse> createState() => _TimeLapseState();
}

class _TimeLapseState extends State<TimeLapse> {
  /// How many pictures are fetched before they are needed.
  static const _ahead = 15;

  /// The next pictures, on their way or ready.
  final _images = <String, web.HTMLImageElement>{};
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _follow();
  }

  @override
  void didUpdateComponent(TimeLapse oldComponent) {
    super.didUpdateComponent(oldComponent);
    if (oldComponent.frames != component.frames) _images.clear();
    _follow();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// A full day takes about 24 seconds. One with few pictures, such as an old
  /// one, goes slower so that there is time to see them.
  Duration get _pace {
    final perSecond = (component.frames.length / 12).clamp(2, 12);
    return Duration(milliseconds: (1000 / perSecond).round());
  }

  /// Starts or stops the clock to match [TimeLapse.playing].
  void _follow() {
    if (!component.playing) {
      _timer?.cancel();
      _timer = null;
      return;
    }
    _fetchAhead();
    _timer ??= Timer.periodic(_pace, (_) => _next());
  }

  void _fetchAhead() {
    final TimeLapse(:frames, :index) = component;
    final soon = {for (final frame in frames.skip(index + 1).take(_ahead)) frame.url};
    _images.removeWhere((url, _) => !soon.contains(url));
    for (final url in soon) {
      _images.putIfAbsent(url, () => web.HTMLImageElement()..src = url);
    }
  }

  void _next() {
    final next = component.index + 1;
    if (next >= component.frames.length) {
      component.onPlaying(false);
      return;
    }
    // Waits for a slow connection. One that failed is also complete.
    if (_images[component.frames[next].url]?.complete ?? false) component.onSeek(next);
  }

  void _toggle() {
    final atEnd = component.index >= component.frames.length - 1;
    if (!component.playing && atEnd) component.onSeek(0);
    component.onPlaying(!component.playing);
  }

  @override
  Component build(BuildContext context) {
    final texts = context.texts;
    final TimeLapse(:frames, :index, :playing) = component;
    final TimeLapseFrame(:takenAt, :url) = frames[index];
    final time = texts.clock(takenAt);
    return div(classes: 'lapse', [
      div(classes: 'player', [
        img(src: url, alt: texts.pictureTaken(texts.when(takenAt))),
        span(classes: 'badge', [.text(time)]),
      ]),
      div(classes: 'seek', [
        IconButton(
          name: playing ? texts.pause : texts.playDay,
          shape: playing ? 'M8 5v14M16 5v14' : 'M8 5l11 7-11 7z',
          onClick: (_) => _toggle(),
        ),
        input(
          type: InputType.range,
          value: '$index',
          attributes: {
            'min': '0',
            'max': '${frames.length - 1}',
            'aria-label': texts.timeOfDay,
            'aria-valuetext': time,
          },
          events: {
            'input': (event) {
              component.onPlaying(false);
              component.onSeek(int.parse((event.target as web.HTMLInputElement).value));
            },
          },
        ),
      ]),
    ]);
  }
}
