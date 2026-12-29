import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/web.dart' as web;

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

  /// An SVG path in a square of 24 by 24.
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
        svg(
          viewBox: '0 0 24 24',
          attributes: {'aria-hidden': 'true'},
          [path(d: shape, [])],
        ),
      ],
    );
  }
}
