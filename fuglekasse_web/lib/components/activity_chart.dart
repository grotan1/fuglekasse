import 'dart:math' show max;

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/web.dart' as web;

import '../language.dart';

/// How many minutes something moved in each hour of a day, as columns. A tap on
/// an hour goes to it in the time-lapse.
class ActivityChart extends StatefulComponent {
  const ActivityChart({
    required this.dayStart,
    required this.hourCount,
    required this.hours,
    required this.current,
    required this.onChoose,
    super.key,
  });

  final DateTime dayStart;

  /// 24, apart from when the clocks change.
  final int hourCount;

  /// The minutes in each hour so far. Null where nothing is known.
  final List<int?> hours;

  /// The hour that the time-lapse is in.
  final int? current;
  final void Function(int hour) onChoose;

  @override
  State<ActivityChart> createState() => _ActivityChartState();
}

class _ActivityChartState extends State<ActivityChart> {
  final _plotKey = GlobalNodeKey<web.HTMLDivElement>();

  /// The hour that the Tab key goes to. The arrow keys go on from there, so that
  /// it does not take 24 steps to get past the chart.
  var _reachable = 0;

  /// What the clock shows when [hour] starts, such as "07".
  String _clock(int hour) => '${component.dayStart.add(Duration(hours: hour)).hour}'.padLeft(2, '0');

  /// Such as "14–15".
  String _span(int hour) => '${_clock(hour)}–${_clock(hour + 1)}';

  void _onKey(web.Event event) {
    final last = component.hours.length - 1;
    final target = switch ((event as web.KeyboardEvent).key) {
      'ArrowLeft' => _reachable - 1,
      'ArrowRight' => _reachable + 1,
      'Home' => 0,
      'End' => last,
      _ => null,
    };
    if (target == null) return;
    event.preventDefault();
    if (target < 0 || target > last) return;
    setState(() => _reachable = target);
    (_plotKey.currentNode?.children.item(target) as web.HTMLElement?)?.focus();
  }

  @override
  Component build(BuildContext context) {
    final texts = context.texts;
    final ActivityChart(:hours, :hourCount, :current) = component;
    final known = hours.nonNulls;
    final total = known.fold(0, (sum, minutes) => sum + minutes);
    final highest = known.fold(0, max);
    final most = hours.indexOf(highest);
    final top = const [10, 20, 40, 60].firstWhere((top) => top >= highest);
    final reachable = _reachable < hours.length ? _reachable : 0;

    return .fragment([
      h3([.text(texts.movementPerHour)]),
      p(classes: 'muted', [
        .text(
          total == 0
              ? texts.noMovementThisDay
              : texts.movementThisDay(minutes: total, from: _clock(most), to: _clock(most + 1)),
        ),
      ]),
      div(classes: 'chart', [
        div(
          classes: 'scale',
          attributes: {'aria-hidden': 'true'},
          [
            for (final number in [top, top ~/ 2, 0]) span([.text('$number')]),
          ],
        ),
        div(
          key: _plotKey,
          classes: 'plot',
          attributes: {'role': 'group', 'aria-label': texts.movementPerHour},
          events: {'keydown': _onKey},
          [
            for (var hour = 0; hour < hourCount; hour++)
              if (hour < hours.length)
                _column(hour, hours[hour], top, texts, isCurrent: hour == current, isReachable: hour == reachable)
              else
                // Has not come yet.
                span(key: ValueKey(hour), []),
          ],
        ),
        div(
          classes: 'clock',
          attributes: {'aria-hidden': 'true'},
          [
            for (var hour = 0; hour < hourCount; hour++)
              span([
                if (const {'00', '06', '12', '18'}.contains(_clock(hour))) .text(_clock(hour)),
              ]),
          ],
        ),
      ]),
      if (hours.contains(null))
        p(classes: 'muted', [
          small([.text(texts.unknownHours)]),
        ]),
      details([
        summary([.text(texts.showAsTable)]),
        table([
          thead([
            tr([
              th([.text(texts.hour)]),
              th([.text(texts.minutesWithMovement)]),
            ]),
          ]),
          tbody([
            for (final (hour, minutes) in hours.indexed)
              tr([
                th(attributes: {'scope': 'row'}, [.text(_span(hour))]),
                td([.text(minutes == null ? texts.unknownHour : '$minutes')]),
              ]),
          ]),
        ]),
      ]),
    ]);
  }

  Component _column(
    int hour,
    int? minutes,
    int top,
    Texts texts, {
    required bool isCurrent,
    required bool isReachable,
  }) {
    final value = minutes == null ? texts.unknownHour : texts.shortMinutes(minutes);
    return button(
      key: ValueKey(hour),
      type: ButtonType.button,
      classes: minutes == null ? 'unknown' : null,
      attributes: {
        'aria-label': '${_span(hour)}: $value',
        'tabindex': isReachable ? '0' : '-1',
        if (isCurrent) 'aria-current': 'time',
      },
      events: {
        'click': (_) {
          setState(() => _reachable = hour);
          component.onChoose(hour);
        },
      },
      [
        if (minutes != null && minutes > 0)
          span(
            classes: 'bar',
            styles: Styles(height: (minutes / top * 100).percent),
            [],
          ),
        span(classes: 'tip', [
          strong([.text(value)]),
          .text(_span(hour)),
        ]),
      ],
    );
  }
}
