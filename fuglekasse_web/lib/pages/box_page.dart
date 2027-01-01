import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../api.dart';
import '../components/day_view.dart';
import '../components/gallery.dart';
import '../components/live_view.dart';
import '../components/loader.dart';
import '../language.dart';

/// One bird box with live video and still pictures.
class BoxPage extends StatefulComponent {
  const BoxPage({required this.slug, super.key});

  final String slug;

  @override
  State<BoxPage> createState() => _BoxPageState();
}

class _BoxPageState extends State<BoxPage> {
  var _gone = false;

  /// How many pictures the admin has deleted here. The other parts of the page
  /// may show them too, and then get new ones.
  var _deletions = 0;

  @override
  Component build(BuildContext context) {
    final nothingHere = p(classes: 'message', [.text(context.texts.noSuchBox)]);
    if (_gone) return nothingHere;

    return Loader(
      load: () => api.birdhouse.getBySlug(component.slug),
      builder: (box) {
        if (box == null) return nothingHere;
        return .fragment([
          h1([.text(box.name)]),
          if (box.area case final area?) p(classes: 'muted', [.text(area)]),
          LiveView(
            slug: component.slug,
            deletions: _deletions,
            onGone: () => setState(() => _gone = true),
          ),
          if (box.description case final description?) p([.text(description)]),
          if (box.showDayByDay) DayView(slug: component.slug, deletions: _deletions),
          Gallery(slug: component.slug, onDeleted: () => setState(() => _deletions++)),
        ]);
      },
    );
  }
}
