import 'dart:async';
import 'dart:math';

import 'package:fuglekasse_client/fuglekasse_client.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/web.dart' as web;

import '../api.dart';
import '../language.dart';
import 'activity_chart.dart';
import 'icon_button.dart';
import 'time_lapse.dart';

/// A wish to see the day of [time], from elsewhere on the page. Make a new one each
/// time, also for the same day.
class DayRequest {
  const DayRequest(this.time, this.cameraId);

  final DateTime time;

  /// Null for any camera.
  final int? cameraId;
}

/// One day in a box: a time-lapse, and when there was movement. Starts with today.
class DayView extends StatefulComponent {
  const DayView({required this.slug, required this.deletions, this.request, super.key});

  final String slug;

  /// The day is fetched again when this changes.
  final int deletions;

  /// This day is shown when it changes.
  final DayRequest? request;

  @override
  State<DayView> createState() => _DayViewState();
}

class _DayViewState extends State<DayView> {
  /// Midnight where the visitor is.
  var _day = _midnight(DateTime.now());
  int? _cameraId;

  /// The time to show when the day is here.
  DateTime? _wantedTime;
  DayHistory? _history;
  var _failed = false;

  /// Whether this was turned off for the box after the page was opened.
  var _turnedOff = false;

  /// True while [_history] is still from the choice made before. It stays until
  /// the new one is here, so that the page does not jump.
  var _changing = false;
  var _index = 0;
  var _playing = false;
  late final Timer _refresh;

  final _sectionKey = GlobalNodeKey<web.HTMLElement>();

  /// Goes up with each load, so that a slow answer to an earlier choice does not
  /// replace a newer one.
  var _loads = 0;

  @override
  void initState() {
    super.initState();
    _load();
    _refresh = Timer.periodic(const Duration(minutes: 5), (_) {
      // Only today gets more, and not while the visitor looks at something.
      if (_isToday && !_playing && _atEnd) _load();
    });
  }

  @override
  void didUpdateComponent(DayView oldComponent) {
    super.didUpdateComponent(oldComponent);
    if (component.request case final request? when !identical(request, oldComponent.request)) {
      _day = _midnight(request.time.toLocal());
      _cameraId = request.cameraId ?? _cameraId;
      _wantedTime = request.time;
      _playing = false;
      _changing = true;
      _load();
      _sectionKey.currentNode?.scrollIntoView(web.ScrollIntoViewOptions(behavior: 'smooth'));
    } else if (component.deletions != oldComponent.deletions) {
      _load();
    }
  }

  @override
  void dispose() {
    _refresh.cancel();
    super.dispose();
  }

  static DateTime _midnight(DateTime time) => DateTime(time.year, time.month, time.day);

  /// Not 24 hours later, since the clocks may change in between.
  static DateTime _moved(DateTime day, int days) => DateTime(day.year, day.month, day.day + days);

  bool get _isToday => _day == _midnight(DateTime.now());
  bool get _atEnd => _index >= (_history?.frames.length ?? 0) - 1;

  Future<void> _load() async {
    final load = ++_loads;
    DayHistory? history;
    var failed = false;
    try {
      history = await api.history.day(
        component.slug,
        from: _day.toUtc(),
        to: _moved(_day, 1).toUtc(),
        cameraId: _cameraId,
      );
    } catch (_) {
      failed = true;
    }
    if (!mounted || load != _loads) return;
    // Where the visitor is in the day, if it is the same one as before.
    final place = _wantedTime ?? (_changing || _atEnd ? null : _history!.frames[_index].takenAt);
    setState(() {
      // What is shown already is better than nothing, if it is the right day.
      if (!failed || _changing) _history = history;
      _failed = failed;
      _turnedOff = !failed && history == null;
      _changing = false;
      _wantedTime = null;
      if (history != null) {
        // The last picture, until the visitor plays the day.
        final index = place == null ? -1 : history.frames.indexWhere((frame) => !frame.takenAt.isBefore(place));
        _index = index >= 0 ? index : max(0, history.frames.length - 1);
      }
    });
  }

  void _show(DateTime day, {int? cameraId}) {
    setState(() {
      _day = day;
      _cameraId = cameraId ?? _cameraId;
      _wantedTime = null;
      _playing = false;
      _changing = true;
    });
    _load();
  }

  void _onDate(String value) {
    // Empty while the visitor is writing.
    final date = DateTime.tryParse(value);
    if (date == null) return;
    final day = _midnight(date);
    if (!day.isAfter(DateTime.now()) && day != _day) _show(day);
  }

  int _hourOf(TimeLapseFrame frame) => frame.takenAt.difference(_day).inHours;

  void _goTo(int hour) {
    final index = _history!.frames.indexWhere((frame) => _hourOf(frame) >= hour);
    if (index >= 0) setState(() => _index = index);
  }

  static String _dateValue(DateTime day) => day.toIso8601String().substring(0, 10);

  @override
  Component build(BuildContext context) {
    final texts = context.texts;
    final history = _history;
    if (_turnedOff) return .fragment([]);
    return section(key: _sectionKey, classes: 'day', [
      div(classes: 'row', [
        h2([.text(texts.dayByDay)]),
        div(classes: 'pick', [
          if (history != null && history.cameras.length > 1)
            select(
              attributes: {'aria-label': texts.chooseCamera},
              value: '${history.cameraId}',
              onChange: (chosen) => _show(_day, cameraId: int.parse(chosen.first)),
              [
                for (final camera in history.cameras)
                  option(value: '${camera.id}', selected: camera.id == history.cameraId, [.text(camera.name)]),
              ],
            ),
          div([
            _step(Drawing.left, texts.previousDay, -1),
            input(
              type: InputType.date,
              value: _dateValue(_day),
              attributes: {'aria-label': texts.day, 'max': _dateValue(DateTime.now())},
              events: {'change': (event) => _onDate((event.target as web.HTMLInputElement).value)},
            ),
            _step(Drawing.right, texts.nextDay, 1),
          ]),
        ]),
      ]),
      if (history != null)
        div(classes: _changing ? 'parts changing' : 'parts', _parts(history, texts))
      else
        p(classes: 'message', [.text(_failed ? texts.dayFailed : texts.loading)]),
    ]);
  }

  Component _step(String shape, String name, int days) => button(
    classes: 'plain',
    attributes: {'aria-label': name, 'title': name},
    disabled: days > 0 && _isToday,
    onClick: () => _show(_moved(_day, days)),
    [Drawing(shape)],
  );

  List<Component> _parts(DayHistory history, Texts texts) {
    if (history.cameraId == null) {
      return [
        p(classes: 'message', [.text(texts.nothingSaved)]),
      ];
    }
    final frames = history.frames;
    return [
      div(classes: 'panel', [
        if (frames.isEmpty)
          p(classes: 'muted', [.text(texts.noPicturesThisDay)])
        else
          TimeLapse(
            frames: frames,
            index: _index,
            playing: _playing,
            onSeek: (index) => setState(() => _index = index),
            onPlaying: (playing) => setState(() => _playing = playing),
          ),
      ]),
      div(classes: 'panel', [
        if (history.watchedMovement)
          ActivityChart(
            dayStart: _day,
            hourCount: (_moved(_day, 1).difference(_day).inMinutes / 60).ceil(),
            hours: history.hours,
            current: frames.isEmpty ? null : _hourOf(frames[_index]),
            onChoose: _goTo,
          )
        else
          p(classes: 'muted', [.text(texts.movementNotWatched)]),
      ]),
    ];
  }
}
