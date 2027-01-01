import 'package:fuglekasse_client/fuglekasse_client.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../api.dart';
import '../components/box_details.dart';
import '../components/day_view.dart';
import '../components/diary.dart';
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

  /// What the admin is adding to the diary now.
  Picture? _forDiary;

  /// The day that was asked for in the diary.
  DayRequest? _dayRequest;

  void _addToDiary(Picture picture) => setState(() => _forDiary = picture);

  @override
  Component build(BuildContext context) {
    final nothingHere = p(classes: 'message', [.text(context.texts.noSuchBox)]);
    if (_gone) return nothingHere;

    return Loader(
      load: () => api.birdhouse.getBySlug(component.slug),
      builder: (box) {
        if (box == null) return nothingHere;
        // Not a fragment. Jaspr leaves one on the next page if its last part is empty,
        // as the clips can be.
        return div([
          h1([.text(box.name)]),
          BoxDetails(box: box),
          LiveView(
            slug: component.slug,
            onGone: () => setState(() => _gone = true),
            onPicturesDeleted: () => setState(() => _deletions++),
          ),
          if (box.description case final description?) p([.text(description)]),
          Diary(
            slug: component.slug,
            deletions: _deletions,
            adding: _forDiary,
            onAdded: () => setState(() => _forDiary = null),
            onShowDay: box.showDayByDay
                ? (note) => setState(() => _dayRequest = DayRequest(note.happenedAt, note.cameraId))
                : null,
          ),
          if (box.showDayByDay) DayView(slug: component.slug, deletions: _deletions, request: _dayRequest),
          Gallery.pictures(slug: component.slug, deletions: _deletions, onAddToDiary: _addToDiary),
          // Older clips can still be seen after the admin has turned new ones off.
          Gallery.clips(
            slug: component.slug,
            showEmpty: box.recordClips,
            deletions: _deletions,
            onAddToDiary: _addToDiary,
          ),
        ]);
      },
    );
  }
}
