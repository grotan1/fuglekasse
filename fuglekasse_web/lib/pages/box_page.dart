import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../api.dart';
import '../components/box_details.dart';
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

  /// Goes up when pictures have been deleted, here or by someone else. Then
  /// everything that shows pictures gets them again.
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
          BoxDetails(box: box),
          LiveView(
            slug: component.slug,
            onGone: () => setState(() => _gone = true),
            onPicturesDeleted: () => setState(() => _deletions++),
          ),
          if (box.description case final description?) p([.text(description)]),
          if (box.showDayByDay) DayView(slug: component.slug, deletions: _deletions),
          Gallery.pictures(slug: component.slug, deletions: _deletions),
          // Older clips can still be seen after the admin has turned new ones off.
          Gallery.clips(slug: component.slug, showEmpty: box.recordClips, deletions: _deletions),
        ]);
      },
    );
  }
}
