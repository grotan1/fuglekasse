import 'dart:async';
import 'dart:math';

import 'package:fuglekasse_client/fuglekasse_client.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/web.dart' as web;

import '../api.dart';
import '../browser_storage.dart';
import '../language.dart';
import 'icon_button.dart';
import 'picture_viewer.dart';

enum _Choice {
  last20(limit: 20),
  last5Hours(limit: 100, within: Duration(hours: 5)),
  movement(limit: 20, onlyMotion: true);

  const _Choice({required this.limit, this.within, this.onlyMotion = false});

  final int limit;
  final Duration? within;
  final bool onlyMotion;

  String label(Texts texts) => switch (this) {
    last20 => texts.last20,
    last5Hours => texts.last5Hours,
    movement => texts.movement,
  };

  /// Shown when there are no pictures.
  String empty(Texts texts) => switch (this) {
    last20 => texts.noPictures,
    last5Hours => texts.noPicturesLast5Hours,
    movement => texts.noMovement,
  };
}

/// Still pictures from a box, or its video clips, newest first.
class Gallery extends StatefulComponent {
  const Gallery.pictures({required this.slug, required this.deletions, required this.onAddToDiary, super.key})
    : ofClips = false,
      showEmpty = true;

  const Gallery.clips({
    required this.slug,
    required this.showEmpty,
    required this.deletions,
    required this.onAddToDiary,
    super.key,
  }) : ofClips = true;

  final String slug;
  final bool ofClips;

  /// Whether to say so when there is nothing to show. Otherwise this is left out.
  final bool showEmpty;

  /// The pictures are fetched again when this changes.
  final int deletions;

  /// Called when the admin wants to note in the diary what a picture shows.
  final void Function(Picture picture) onAddToDiary;

  @override
  State<Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<Gallery> {
  static const _choiceName = 'choice_pictures';

  /// The server gives no more than this.
  static const _mostAtOnce = 100;

  /// One line on a wide screen.
  static const _clipsAtOnce = 6;

  /// Which pictures to show. Does not matter for clips.
  var _choice = _Choice.values.asNameMap()[BrowserStorage.read(_choiceName)] ?? _Choice.last20;
  List<Picture>? _pictures;

  int get _limit => component.ofClips ? _clipsAtOnce : _choice.limit;

  /// How many pictures to show. Goes up when the visitor asks for more.
  late var _wanted = _limit;
  var _mayHaveMore = false;
  var _failed = false;

  /// True while [_pictures] still belong to the choice made before. They stay
  /// until the new ones are here, so that the page does not jump.
  var _changing = false;
  int? _open;
  Message? _deleteError;
  late final Timer _refresh;

  final _sectionKey = GlobalNodeKey<web.HTMLElement>();

  /// The lowest height in pixels after another choice, see [_heightToStay].
  double? _minHeight;

  /// Goes up with each load, so that a slow answer to an earlier choice does
  /// not replace a newer one.
  var _loads = 0;

  @override
  void initState() {
    super.initState();
    _load();
    _refresh = Timer.periodic(const Duration(minutes: 1), (_) {
      // Not while the visitor looks at a picture or at older ones.
      if (_open == null && _wanted == _limit) _load();
    });
  }

  @override
  void didUpdateComponent(Gallery oldComponent) {
    super.didUpdateComponent(oldComponent);
    if (component.deletions != oldComponent.deletions) _load();
  }

  /// Gets all that is shown, and not only what is new, since pictures can also
  /// have been deleted.
  Future<void> _load() async {
    final load = ++_loads;
    final choice = _choice;
    final wanted = _wanted;
    final loaded = <Picture>[];
    try {
      var more = true;
      while (more) {
        final limit = min(wanted - loaded.length, _mostAtOnce);
        final before = loaded.lastOrNull?.takenAt;
        final next = component.ofClips
            ? await api.clip.list(component.slug, limit: limit, before: before)
            : await api.snapshot.list(
                component.slug,
                limit: limit,
                within: choice.within,
                onlyMotion: choice.onlyMotion,
                before: before,
              );
        if (!mounted || load != _loads) return;
        loaded.addAll(next);
        more = next.length == limit && loaded.length < wanted;
      }
      setState(() {
        _show(loaded);
        _mayHaveMore = loaded.length == wanted;
        _failed = false;
        _endChange();
      });
    } catch (_) {
      if (!mounted || load != _loads) return;
      setState(() {
        _failed = true;
        if (_changing) _pictures = null;
        _endChange();
      });
    }
  }

  void _endChange() {
    if (_changing) _open = null;
    _changing = false;
  }

  /// How tall this must be for the page to stay where it is when there are fewer
  /// pictures. The browser scrolls up if the page ends above the window's edge.
  double? _heightToStay() {
    final section = _sectionKey.currentNode;
    if (section == null || web.window.scrollY <= 0) return null;
    final others = web.document.documentElement!.scrollHeight - section.offsetHeight;
    return web.window.scrollY + web.window.innerHeight - others;
  }

  void _choose(_Choice choice) {
    BrowserStorage.save(_choiceName, choice.name);
    final minHeight = _heightToStay();
    setState(() {
      _minHeight = minHeight;
      _choice = choice;
      _wanted = choice.limit;
      if (_pictures?.isEmpty ?? false) _pictures = null;
      _changing = true;
      _open = null;
    });
    _load();
  }

  void _showMore() {
    _wanted += _limit;
    _load();
  }

  Future<void> _delete(Picture picture) async {
    final texts = context.texts;
    final when = texts.when(picture.takenAt);
    final isClip = picture.videoUrl != null;
    if (!web.window.confirm(isClip ? texts.confirmDeleteClip(when) : texts.confirmDeletePicture(when))) return;
    setState(() => _deleteError = null);
    Message? error;
    try {
      await (isClip ? api.admin.deleteClip(picture.key) : api.admin.deletePicture(picture.key));
    } on ServerpodClientUnauthorized {
      error = (texts) => texts.signInAgain;
      // Then the buttons for the admin go away.
      await api.auth.signOutDevice();
    } catch (_) {
      error = (texts) => isClip ? texts.clipNotDeleted : texts.pictureNotDeleted;
    }
    if (!mounted) return;
    setState(() {
      _deleteError = error;
      if (error == null) _show([...?_pictures?.where((other) => other.key != picture.key)]);
    });
    // An answer on its way may still have the picture. An earlier one also takes
    // its place.
    if (error == null) _load();
  }

  /// Shows [pictures] instead of those before. If the one that is open is not
  /// among them, the next one is opened.
  void _show(List<Picture> pictures) {
    final before = _pictures;
    _pictures = pictures;
    if (_open case final open? when before != null) {
      final opened = before[open];
      var place = pictures.indexWhere((picture) => picture.key == opened.key);
      if (place < 0) place = pictures.indexWhere((picture) => picture.takenAt.isBefore(opened.takenAt));
      if (place < 0) place = pictures.length - 1;
      _open = place < 0 ? null : place;
    }
  }

  @override
  void dispose() {
    _refresh.cancel();
    super.dispose();
  }

  @override
  Component build(BuildContext context) {
    final texts = context.texts;
    final pictures = _pictures;
    if (!component.showEmpty && (pictures?.isEmpty ?? true)) return const .empty();
    // Only the admin has an account. The server checks it again.
    final isAdmin = api.auth.isAuthenticated;
    final onDelete = isAdmin ? _delete : null;
    return section(key: _sectionKey, classes: 'gallery', styles: Styles(minHeight: _minHeight?.px), [
      div(classes: 'row', [
        h2([.text(component.ofClips ? texts.videoClips : texts.pictures)]),
        if (!component.ofClips)
          div(classes: 'choices', [
            for (final choice in _Choice.values)
              button(
                classes: 'plain',
                attributes: {'aria-pressed': '${choice == _choice}'},
                onClick: () => _choose(choice),
                [.text(choice.label(texts))],
              ),
          ]),
      ]),
      if (_deleteError case final error?) p(classes: 'error', attributes: {'role': 'alert'}, [.text(error(texts))]),
      if (_failed && pictures == null)
        p(classes: 'message', [.text(texts.picturesFailed)])
      else if (pictures == null)
        p(classes: 'message', [.text(texts.loading)])
      else if (pictures.isEmpty)
        p(classes: 'message', [.text(component.ofClips ? texts.noClips : _choice.empty(texts))])
      else ...[
        ul(classes: _changing ? 'thumbnails changing' : 'thumbnails', [
          for (final (index, picture) in pictures.indexed)
            li(key: ValueKey(picture.url), [
              button(
                onClick: () => setState(() => _open = index),
                [
                  img(src: picture.thumbnailUrl, alt: '', loading: MediaLoading.lazy),
                  if (picture.videoUrl != null) const Drawing(Drawing.play),
                  span([.text(pictureCaption(picture, pictures, texts))]),
                ],
              ),
              if (onDelete != null)
                IconButton(
                  name: pictureName(picture, texts.deletePictureTaken, texts.deleteClipFrom, texts),
                  shape: 'M6 6l12 12M18 6L6 18',
                  onClick: (_) => onDelete(picture),
                ),
            ]),
        ]),
        if (_mayHaveMore) button(classes: 'plain', disabled: _changing, onClick: _showMore, [.text(texts.showMore)]),
        if (_open case final open?)
          PictureViewer(
            pictures: pictures,
            captionOf: (picture) => pictureCaption(picture, pictures, texts),
            index: open,
            error: _deleteError,
            onDelete: onDelete,
            onAddToDiary: isAdmin
                ? (picture) {
                    setState(() => _open = null);
                    component.onAddToDiary(picture);
                  }
                : null,
            onChoose: (index) => setState(() => _open = index),
            onClose: () => setState(() => _open = null),
          ),
      ],
    ]);
  }
}
