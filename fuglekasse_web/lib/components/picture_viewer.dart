import 'package:fuglekasse_client/fuglekasse_client.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/web.dart' as web;

import '../language.dart';
import 'icon_button.dart';

/// When a picture was taken and why, and by which camera if [all] are not from
/// the same one.
String pictureCaption(Picture picture, List<Picture> all, Texts texts) => [
  texts.time(picture.takenAt),
  if (all.any((other) => other.cameraName != picture.cameraName)) picture.cameraName,
  if (picture.videoSeconds case final seconds?) texts.shortSeconds(seconds) else if (picture.isMotion) texts.isMoving,
].join(' · ');

/// What to call [picture], which can be from a clip.
String pictureName(
  Picture picture,
  String Function(String when) ifPicture,
  String Function(String when) ifClip,
  Texts texts,
) => (picture.videoUrl == null ? ifPicture : ifClip)(texts.when(picture.takenAt));

/// A picture or clip that fills the window, with a strip of the others below. The arrows
/// follow the order of the list, and a tap on the picture closes it.
class PictureViewer extends StatefulComponent {
  const PictureViewer({
    required this.pictures,
    required this.captionOf,
    required this.index,
    required this.onChoose,
    required this.onClose,
    this.error,
    this.onDelete,
    this.onAddToDiary,
    super.key,
  });

  final List<Picture> pictures;

  /// The text below a picture.
  final String Function(Picture picture) captionOf;

  /// The picture that is shown.
  final int index;

  /// Why the last picture was not deleted.
  final Message? error;

  /// Null if the visitor may not delete pictures.
  final void Function(Picture picture)? onDelete;

  /// Null if the visitor may not change the diary, or if this is the diary.
  final void Function(Picture picture)? onAddToDiary;
  final void Function(int index) onChoose;
  final void Function() onClose;

  @override
  State<PictureViewer> createState() => _PictureViewerState();
}

class _PictureViewerState extends State<PictureViewer> {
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
  void didUpdateComponent(PictureViewer oldComponent) {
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
    final PictureViewer(:pictures, :index) = component;
    final picture = pictures[index];
    final name = pictureName(picture, texts.pictureTaken, texts.clipFrom, texts);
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
        div(classes: 'caption', [
          p([.text(component.captionOf(picture))]),
          if (component.onAddToDiary case final onAddToDiary?)
            button(
              classes: 'plain',
              events: {
                'click': (event) {
                  event.stopPropagation();
                  onAddToDiary(picture);
                },
              },
              [.text(texts.addToDiary)],
            ),
        ]),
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
                  'aria-label': pictureName(picture, texts.showPictureTaken, texts.showClipFrom, texts),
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
