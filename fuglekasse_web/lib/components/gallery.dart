import 'dart:async';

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

/// When a picture was taken and why, and by which camera if [all] are not from
/// the same one.
String _caption(Picture picture, List<Picture> all, Texts texts) => [
  texts.time(picture.takenAt),
  if (all.any((other) => other.cameraName != picture.cameraName)) picture.cameraName,
  if (picture.isMotion) texts.isMoving,
].join(' · ');

/// Still pictures from a box, newest first.
class Gallery extends StatefulComponent {
  const Gallery({required this.slug, super.key});

  final String slug;

  @override
  State<Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<Gallery> {
  static const _choiceName = 'choice_pictures';

  var _choice = _Choice.values.asNameMap()[BrowserStorage.read(_choiceName)] ?? _Choice.last20;
  List<Picture>? _pictures;
  var _mayHaveMore = false;
  var _failed = false;

  /// True while [_pictures] still belong to the choice made before. They stay
  /// until the new ones are here, so that the page does not jump.
  var _changing = false;
  int? _open;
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
      if (_open == null && (_pictures?.length ?? 0) <= _choice.limit) _load();
    });
  }

  Future<void> _load({bool more = false}) async {
    final load = ++_loads;
    final choice = _choice;
    final earlier = more ? _pictures! : const <Picture>[];
    try {
      final loaded = await api.snapshot.list(
        component.slug,
        limit: choice.limit,
        within: choice.within,
        onlyMotion: choice.onlyMotion,
        before: earlier.lastOrNull?.takenAt,
      );
      if (!mounted || load != _loads) return;
      setState(() {
        _pictures = [...earlier, ...loaded];
        _mayHaveMore = loaded.length == choice.limit;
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
      if (_pictures?.isEmpty ?? false) _pictures = null;
      _changing = true;
      _open = null;
    });
    _load();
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
    return section(key: _sectionKey, classes: 'gallery', styles: Styles(minHeight: _minHeight?.px), [
      div(classes: 'row', [
        h2([.text(texts.pictures)]),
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
                  span([.text(_caption(picture, pictures, texts))]),
                ],
              ),
            ]),
        ]),
        if (_mayHaveMore)
          button(classes: 'plain', disabled: _changing, onClick: () => _load(more: true), [.text(texts.showMore)]),
        if (_open case final open?)
          _Viewer(
            pictures: pictures,
            index: open,
            onChoose: (index) => setState(() => _open = index),
            onClose: () => setState(() => _open = null),
          ),
      ],
    ]);
  }
}

/// A picture that fills the window, with a strip of the others below. The arrows
/// follow the order of the list, and a tap on the picture closes it.
class _Viewer extends StatefulComponent {
  const _Viewer({required this.pictures, required this.index, required this.onChoose, required this.onClose});

  final List<Picture> pictures;

  /// The picture that is shown.
  final int index;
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
    final Picture(:url, :takenAt) = pictures[index];
    return dialog(
      key: _dialogKey,
      open: _shown,
      classes: 'viewer',
      attributes: {'aria-label': texts.pictureTaken(texts.when(takenAt))},
      events: {
        'close': (_) => component.onClose(),
        'click': (_) => _dialogKey.currentNode?.close(),
        'keydown': _onKey,
      },
      [
        div(classes: 'stage', [
          img(src: url, alt: texts.pictureTaken(texts.when(takenAt))),
          // A click on this one also reaches the dialog, which closes.
          IconButton(classes: 'close', name: texts.close, shape: 'M6 6l12 12M18 6L6 18'),
          _arrow('previous', texts.previousPicture, 'M15 5l-7 7 7 7', index - 1),
          _arrow('next', texts.nextPicture, 'M9 5l7 7-7 7', index + 1),
        ]),
        p([.text(_caption(pictures[index], pictures, texts))]),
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
                  'aria-label': texts.showPictureTaken(texts.when(picture.takenAt)),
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
