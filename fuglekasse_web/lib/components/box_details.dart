import 'package:fuglekasse_client/fuglekasse_client.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../language.dart';

/// Where a box is, and whether it is hidden from visitors. Only the admin gets
/// to see those that are.
class BoxDetails extends StatelessComponent {
  const BoxDetails({required this.box, super.key});

  final Birdhouse box;

  @override
  Component build(BuildContext context) {
    final details = [
      ?box.area,
      if (box.visibility == BirdhouseVisibility.private) context.texts.hiddenFromVisitors,
    ];
    return details.isEmpty ? const .empty() : p(classes: 'muted', [.text(details.join(' · '))]);
  }
}
