import 'dart:async';

import 'package:fuglekasse_client/fuglekasse_client.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/web.dart' as web;

import '../api.dart';
import '../format.dart';

enum _Choice {
  last20('Last 20', limit: 20),
  last5Hours('Last 5 hours', limit: 100, within: Duration(hours: 5)),
  movement('Only movement', limit: 20, onlyMotion: true);

  const _Choice(this.label, {required this.limit, this.within, this.onlyMotion = false});

  final String label;
  final int limit;
  final Duration? within;
  final bool onlyMotion;
}

/// Still pictures from a box, newest first.
class Gallery extends StatefulComponent {
  const Gallery({required this.slug, super.key});

  final String slug;

  @override
  State<Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<Gallery> {
  var _choice = _Choice.last20;
  List<Picture>? _pictures;
  var _mayHaveMore = false;
  var _failed = false;
  int? _open;
  late final Timer _refresh;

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
      });
    } catch (_) {
      if (mounted && load == _loads) setState(() => _failed = true);
    }
  }

  void _choose(_Choice choice) {
    setState(() {
      _choice = choice;
      _pictures = null;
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
    final pictures = _pictures;
    return section(classes: 'gallery', [
      div(classes: 'row', [
        h2([.text('Pictures')]),
        div(classes: 'choices', [
          for (final choice in _Choice.values)
            button(
              classes: 'plain',
              attributes: {'aria-pressed': '${choice == _choice}'},
              onClick: () => _choose(choice),
              [.text(choice.label)],
            ),
        ]),
      ]),
      if (_failed && pictures == null)
        p(classes: 'message', [.text('Could not load the pictures.')])
      else if (pictures == null)
        p(classes: 'message', [.text('Loading…')])
      else if (pictures.isEmpty)
        p(classes: 'message', [
          .text(_choice.onlyMotion ? 'No movement has been seen yet.' : 'No pictures here yet.'),
        ])
      else ...[
        ul(classes: 'thumbnails', [
          for (final (index, picture) in pictures.indexed)
            li(key: ValueKey(picture.url), [
              button(
                onClick: () => setState(() => _open = index),
                [
                  img(src: picture.thumbnailUrl, alt: '', loading: MediaLoading.lazy),
                  span([.text('${formatTime(picture.takenAt)}${picture.isMotion ? ' · movement' : ''}')]),
                ],
              ),
            ]),
        ]),
        if (_mayHaveMore) button(classes: 'plain', onClick: () => _load(more: true), [.text('Show more')]),
        if (_open case final open?)
          _Viewer(
            picture: pictures[open],
            // The list goes from new to old.
            onNewer: open > 0 ? () => setState(() => _open = open - 1) : null,
            onOlder: open < pictures.length - 1 ? () => setState(() => _open = open + 1) : null,
            onClose: () => setState(() => _open = null),
          ),
      ],
    ]);
  }
}

/// A full-size picture on top of the page.
class _Viewer extends StatefulComponent {
  const _Viewer({required this.picture, required this.onNewer, required this.onOlder, required this.onClose});

  final Picture picture;
  final void Function()? onNewer;
  final void Function()? onOlder;
  final void Function() onClose;

  @override
  State<_Viewer> createState() => _ViewerState();
}

class _ViewerState extends State<_Viewer> {
  final _dialogKey = GlobalNodeKey<web.HTMLDialogElement>();

  /// The browser marks the dialog as open. Jaspr must know, or it removes the
  /// mark again the next time it builds this.
  var _shown = false;

  @override
  void initState() {
    super.initState();
    context.binding.addPostFrameCallback(() {
      if (!mounted) return;
      _dialogKey.currentNode?.showModal();
      setState(() => _shown = true);
    });
  }

  void _onKey(web.Event event) {
    switch ((event as web.KeyboardEvent).key) {
      case 'ArrowLeft':
        component.onOlder?.call();
      case 'ArrowRight':
        component.onNewer?.call();
    }
  }

  @override
  Component build(BuildContext context) {
    final time = formatTime(component.picture.takenAt);
    return dialog(
      key: _dialogKey,
      open: _shown,
      classes: 'viewer',
      attributes: {'aria-label': 'Picture from $time'},
      events: {'close': (_) => component.onClose(), 'keydown': _onKey},
      [
        img(src: component.picture.url, alt: 'Picture taken $time'),
        div(classes: 'row', [
          span([.text(time)]),
          div(classes: 'choices', [
            button(disabled: component.onOlder == null, onClick: component.onOlder, [.text('Older')]),
            button(disabled: component.onNewer == null, onClick: component.onNewer, [.text('Newer')]),
            button(onClick: () => _dialogKey.currentNode?.close(), [.text('Close')]),
          ]),
        ]),
      ],
    );
  }
}
