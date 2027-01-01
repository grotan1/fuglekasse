import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/web.dart' as web;

/// A drawing on a button. The button needs a name of its own.
class Drawing extends StatelessComponent {
  const Drawing(this.shape, {super.key});

  static const left = 'M15 5l-7 7 7 7';
  static const right = 'M9 5l7 7-7 7';
  static const up = 'M5 15l7-7 7 7';
  static const down = 'M5 9l7 7 7-7';
  static const play = 'M8 5l11 7-11 7z';

  /// An SVG path in a square of 24 by 24.
  final String shape;

  @override
  Component build(BuildContext context) => svg(
    viewBox: '0 0 24 24',
    attributes: {'aria-hidden': 'true'},
    [path(d: shape, [])],
  );
}

/// A round button with a drawing, for use on top of pictures and video.
class IconButton extends StatelessComponent {
  const IconButton({
    required this.name,
    required this.shape,
    this.classes = '',
    this.attributes = const {},
    this.onClick,
    super.key,
  });

  /// Read aloud, and shown when the mouse rests on the button.
  final String name;

  /// See [Drawing].
  final String shape;
  final String classes;
  final Map<String, String> attributes;
  final void Function(web.Event event)? onClick;

  @override
  Component build(BuildContext context) {
    return button(
      classes: 'icon $classes',
      attributes: {'aria-label': name, 'title': name, ...attributes},
      events: {'click': ?onClick},
      [
        Drawing(shape),
      ],
    );
  }
}
