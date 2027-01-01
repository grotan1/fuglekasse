import 'package:fuglekasse_client/fuglekasse_client.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/js_interop.dart';
import 'package:universal_web/web.dart' as web;

import '../language.dart';
import 'live_player.dart';

/// The top of a box in the list: live video when its camera is online, and
/// otherwise the newest picture.
///
/// Video only plays while it is on the screen, since each one uses as much
/// bandwidth as on the page of the box.
class LiveCover extends StatefulComponent {
  const LiveCover({required this.summary, super.key});

  final BirdhouseSummary summary;

  @override
  State<LiveCover> createState() => _LiveCoverState();
}

class _LiveCoverState extends State<LiveCover> {
  final _coverKey = GlobalNodeKey<web.HTMLDivElement>();
  web.IntersectionObserver? _observer;
  var _onScreen = false;

  @override
  void initState() {
    super.initState();
    context.binding.addPostFrameCallback(() {
      final cover = _coverKey.currentNode;
      if (!mounted || cover == null) return;
      _observer = web.IntersectionObserver(_onChange.toJS)..observe(cover);
    });
  }

  void _onChange(JSArray<web.IntersectionObserverEntry> entries, web.IntersectionObserver _) {
    final onScreen = entries.toDart.last.isIntersecting;
    if (mounted && onScreen != _onScreen) setState(() => _onScreen = onScreen);
  }

  @override
  void dispose() {
    _observer?.disconnect();
    super.dispose();
  }

  @override
  Component build(BuildContext context) {
    final BirdhouseSummary(:birdhouse, :picture, :hasCamera, :online) = component.summary;
    final empty = !online && picture == null;
    return div(key: _coverKey, classes: empty ? 'cover empty' : 'cover', [
      if (online && _onScreen)
        LivePlayer(slug: birdhouse.slug, preview: true, poster: picture?.url)
      else ...[
        if (picture != null) img(src: picture.thumbnailUrl, alt: ''),
        if (!online) span(classes: 'badge', [.text(hasCamera ? context.texts.offline : context.texts.noCamera)]),
      ],
    ]);
  }
}
