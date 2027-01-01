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

enum _Choice {
  last20(limit: 20),
  last5Hours(limit: 100, within: Duration(hours: 5)),
  movement(limit: 20, onlyMotion: true),
  clips(limit: 20);

  const _Choice({required this.limit, this.within, this.onlyMotion = false});

  final int limit;
  final Duration? within;
  final bool onlyMotion;

  String label(Texts texts) => switch (this) {
    last20 => texts.last20,
    last5Hours => texts.last5Hours,
    movement => texts.movement,
    clips => texts.clips,
  };

  /// Shown when there are no pictures.
  String empty(Texts texts) => switch (this) {
    last20 => texts.noPictures,
    last5Hours => texts.noPicturesLast5Hours,
    movement => texts.noMovement,
    clips => texts.noClips,
  };
}

/// When a picture was taken and why, and by which camera if [all] are not from
/// the same one.
String _caption(Picture picture, List<Picture> all, Texts texts) => [
  texts.time(picture.takenAt),
  if (all.any((other) => other.cameraName != picture.cameraName)) picture.cameraName,
  if (picture.videoSeconds case final seconds?) texts.shortSeconds(seconds) else if (picture.isMotion) texts.isMoving,
].join(' · ');

/// Still pictures or video clips from a box, newest first.
class Gallery extends StatefulComponent {
  const Gallery({required this.slug, required this.recordsClips, required this.deletions, super.key});

  final String slug;

  /// Whether the box saves new video clips.
  final bool recordsClips;

  /// The pictures are fetched again when this changes.
  final int deletions;

  @override
  State<Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<Gallery> {
  static const _choiceName = 'choice_pictures';

  /// The server gives no more than this.
  static const _mostAtOnce = 100;

  late var _choice = switch (_Choice.values.asNameMap()[BrowserStorage.read(_choiceName)]) {
    null => _Choice.last20,
    // It was made on the page of another box.
    _Choice.clips when !_hasClips => _Choice.last20,
    final choice => choice,
  };

  /// Older clips can still be seen after the admin has turned new ones off.
  late var _hasClips = component.recordsClips;
  List<Picture>? _pictures;

  /// How many pictures to show. Goes up when the visitor asks for more.
  late var _wanted = _choice.limit;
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
    if (!_hasClips) _lookForClips();
    _refresh = Timer.periodic(const Duration(minutes: 1), (_) {
      // Not while the visitor looks at a picture or at older ones.
      if (_open == null && _wanted == _choice.limit) _load();
    });
  }

  @override
  void didUpdateComponent(Gallery oldComponent) {
    super.didUpdateComponent(oldComponent);
    if (component.deletions != oldComponent.deletions) _load();
  }

  Future<void> _lookForClips() async {
    try {
      final clips = await api.clip.list(component.slug, limit: 1);
      if (mounted && clips.isNotEmpty) setState(() => _hasClips = true);
    } catch (_) {
      // Then they are not offered.
    }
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
        final next = choice == _Choice.clips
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
    _wanted += _choice.limit;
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
    // Only the admin has an account. The server checks it again.
    final onDelete = api.auth.isAuthenticated ? _delete : null;
    return section(key: _sectionKey, classes: 'gallery', styles: Styles(minHeight: _minHeight?.px), [
      div(classes: 'row', [
        h2([.text(texts.pictures)]),
        div(classes: 'choices', [
          for (final choice in _Choice.values)
            if (choice != _Choice.clips || _hasClips)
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
        p(classes: 'message', [.text(_choice.empty(texts))])
      else ...[
        ul(classes: _changing ? 'thumbnails changing' : 'thumbnails', [
          for (final (index, picture) in pictures.indexed)
            li(key: ValueKey(picture.url), [
              button(
                onClick: () => setState(() => _open = index),
                [
                  img(src: picture.thumbnailUrl, alt: '', loading: MediaLoading.lazy),
                  if (picture.videoUrl != null) const Drawing(Drawing.play),
                  span([.text(_caption(picture, pictures, texts))]),
                ],
              ),
              if (onDelete != null)
                IconButton(
                  name: _nameOf(picture, texts.deletePictureTaken, texts.deleteClipFrom, texts),
                  shape: 'M6 6l12 12M18 6L6 18',
                  onClick: (_) => onDelete(picture),
                ),
            ]),
        ]),
        if (_mayHaveMore) button(classes: 'plain', disabled: _changing, onClick: _showMore, [.text(texts.showMore)]),
        if (_open case final open?)
          _Viewer(
            pictures: pictures,
            index: open,
            error: _deleteError,
            onDelete: onDelete,
            onChoose: (index) => setState(() => _open = index),
            onClose: () => setState(() => _open = null),
          ),
      ],
    ]);
  }
}

/// What to call [picture], which can be from a clip.
String _nameOf(
  Picture picture,
  String Function(String when) ifPicture,
  String Function(String when) ifClip,
  Texts texts,
) => (picture.videoUrl == null ? ifPicture : ifClip)(texts.when(picture.takenAt));

/// A picture or clip that fills the window, with a strip of the others below. The arrows
/// follow the order of the list, and a tap on the picture closes it.
class _Viewer extends StatefulComponent {
  const _Viewer({
    required this.pictures,
    required this.index,
    required this.error,
    required this.onDelete,
    required this.onChoose,
    required this.onClose,
  });

  final List<Picture> pictures;

  /// The picture that is shown.
  final int index;

  /// Why the last picture was not deleted.
  final Message? error;

  /// Null if the visitor may not delete pictures.
  final void Function(Picture picture)? onDelete;
  final void Function(int index) onChoose;
  final void Function() onClose;

  @override
  State<_Viewer> createState() => _ViewerState();
}

class _ViewerState extends State<_Viewer> {
  final _dialogKey = GlobalNodeKey<web.HTMLDialogElement>();
  final _stripKey = GlobalNodeKey<web.HTMLDivElement>();

  /// The browser marks the dialog as open. Jaspr must know, or it removes the
  /// mark again the next time it builds this.
  var _shown = false;

  /// The clip that the browser could not play.
  String? _notPlayed;

  @override
  void initState() {
    super.initState();
    context.binding.addPostFrameCallback(() {
      if (!mounted) return;
      _dialogKey.currentNode?.showModal();
      _centerInStrip('instant');
      setState(() => _shown = true);
    });
  }

  @override
  void didUpdateComponent(_Viewer oldComponent) {
    super.didUpdateComponent(oldComponent);
    if (component.index == oldComponent.index) return;
    context.binding.addPostFrameCallback(() => _centerInStrip('smooth'));
  }

  /// Scrolls only the strip, never the page behind.
  void _centerInStrip(String behavior) {
    final strip = _stripKey.currentNode;
    final current = strip?.children.item(component.index) as web.HTMLElement?;
    if (strip == null || current == null) return;
    strip.scrollTo(
      web.ScrollToOptions(
        left: current.offsetLeft - (strip.clientWidth - current.offsetWidth) / 2,
        behavior: behavior,
      ),
    );
  }

  /// Does nothing past the ends of the list.
  void _go(int index) {
    if (index >= 0 && index < component.pictures.length) component.onChoose(index);
  }

  void _onKey(web.Event event) {
    final step = switch ((event as web.KeyboardEvent).key) {
      'ArrowLeft' => -1,
      'ArrowRight' => 1,
      _ => 0,
    };
    if (step == 0) return;
    // Otherwise the browser also scrolls the strip.
    event.preventDefault();
    _go(component.index + step);
  }

  @override
  Component build(BuildContext context) {
    final texts = context.texts;
    final _Viewer(:pictures, :index) = component;
    final picture = pictures[index];
    final name = _nameOf(picture, texts.pictureTaken, texts.clipFrom, texts);
    final isClip = picture.videoUrl != null;
    return dialog(
      key: _dialogKey,
      open: _shown,
      classes: 'viewer',
      attributes: {'aria-label': name},
      events: {
        'close': (_) => component.onClose(),
        'click': (_) => _dialogKey.currentNode?.close(),
        'keydown': _onKey,
      },
      [
        div(classes: 'stage', [
          if (picture.videoUrl case final videoUrl?)
            video(
              // A new one each time, or the one before goes on until this is here.
              key: ValueKey(videoUrl),
              src: videoUrl,
              poster: picture.url,
              autoplay: true,
              controls: true,
              attributes: {'playsinline': '', 'aria-label': name},
              events: {
                // The buttons of the video must not close the viewer.
                'click': (event) => event.stopPropagation(),
                'error': (_) => setState(() => _notPlayed = videoUrl),
              },
              [],
            )
          else
            img(src: picture.url, alt: name),
          // A click on this one also reaches the dialog, which closes.
          IconButton(classes: 'close', name: texts.close, shape: 'M6 6l12 12M18 6L6 18'),
          if (component.onDelete case final onDelete?)
            IconButton(
              classes: 'delete',
              name: isClip ? texts.deleteClip : texts.deletePicture,
              shape: 'M4 7h16M9 7V4h6v3M6 7l1 13h10l1-13M10 11v5M14 11v5',
              onClick: (event) {
                event.stopPropagation();
                onDelete(picture);
              },
            ),
          _arrow('previous', isClip ? texts.previousClip : texts.previousPicture, Drawing.left, index - 1),
          _arrow('next', isClip ? texts.nextClip : texts.nextPicture, Drawing.right, index + 1),
        ]),
        p([.text(_caption(picture, pictures, texts))]),
        if (_notPlayed case final url? when url == picture.videoUrl)
          p(
            key: const ValueKey('not played'),
            classes: 'error',
            attributes: {'role': 'alert'},
            [.text(texts.clipNotPlayed)],
          ),
        if (component.error case final error?)
          p(key: const ValueKey('error'), classes: 'error', attributes: {'role': 'alert'}, [.text(error(texts))]),
        div(
          key: _stripKey,
          classes: 'strip',
          // A tap between two pictures must not close the viewer.
          events: {'click': (event) => event.stopPropagation()},
          [
            for (final (place, picture) in pictures.indexed)
              button(
                key: ValueKey(picture.url),
                attributes: {
                  'aria-label': _nameOf(picture, texts.showPictureTaken, texts.showClipFrom, texts),
                  if (place == index) 'aria-current': 'true',
                },
                onClick: () => _go(place),
                [img(src: picture.thumbnailUrl, alt: '', loading: MediaLoading.lazy)],
              ),
          ],
        ),
      ],
    );
  }

  /// Not disabled at the ends of the list, since the browser would then stop
  /// listening to the arrow keys.
  Component _arrow(String classes, String name, String shape, int target) => IconButton(
    classes: classes,
    name: name,
    shape: shape,
    attributes: {'aria-disabled': '${target < 0 || target >= component.pictures.length}'},
    onClick: (event) {
      event.stopPropagation();
      _go(target);
    },
  );
}
