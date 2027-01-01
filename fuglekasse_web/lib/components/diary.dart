import 'package:fuglekasse_client/fuglekasse_client.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../api.dart';
import '../language.dart';
import 'diary_form.dart';
import 'icon_button.dart';
import 'picture_viewer.dart';

/// What has happened in a box, newest first. Left out for visitors when there is
/// nothing in it.
class Diary extends StatefulComponent {
  const Diary({
    required this.slug,
    required this.deletions,
    required this.adding,
    required this.onAdded,
    required this.onShowDay,
    super.key,
  });

  final String slug;

  /// The diary is fetched again when this changes.
  final int deletions;

  /// The picture or clip that the admin is adding now.
  final Picture? adding;

  /// Called when the admin has added it, or does not want to after all.
  final void Function() onAdded;

  /// Shows the day when something happened. Null if that is turned off.
  final void Function(DiaryNote note)? onShowDay;

  @override
  State<Diary> createState() => _DiaryState();
}

class _DiaryState extends State<Diary> {
  static const _atOnce = 5;

  List<DiaryNote>? _notes;
  var _wanted = _atOnce;
  Message? _error;

  /// The id of the one whose picture fills the window.
  int? _open;

  /// The id of the one that is being changed.
  int? _editing;

  /// Goes up with each load, so that a slow answer does not replace a newer one.
  var _loads = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateComponent(Diary oldComponent) {
    super.didUpdateComponent(oldComponent);
    if (component.deletions != oldComponent.deletions) _load();
    if (component.adding case final adding? when adding != oldComponent.adding) {
      _error = null;
      // One that is there already is changed instead.
      _editing = _notes?.where((note) => note.picture?.key == adding.key).firstOrNull?.id;
    }
  }

  Future<void> _load() async {
    final load = ++_loads;
    List<DiaryNote> notes;
    try {
      notes = await api.diary.list(component.slug);
    } catch (_) {
      // The rest of the page says so if there is no contact with the server.
      return;
    }
    if (mounted && load == _loads) setState(() => _notes = notes);
  }

  void _closeForm() {
    setState(() => _editing = null);
    if (component.adding != null) component.onAdded();
  }

  void _onSaved() {
    _closeForm();
    _load();
  }

  void _onSignedOut() {
    setState(() => _error = (texts) => texts.signInAgain);
    _closeForm();
  }

  DiaryForm _form(Picture? picture, DiaryNote? note) => DiaryForm(
    key: ValueKey('form ${note?.id ?? picture?.key}'),
    picture: picture,
    note: note,
    onSaved: _onSaved,
    onCancel: _closeForm,
    onSignedOut: _onSignedOut,
  );

  @override
  Component build(BuildContext context) {
    final texts = context.texts;
    final notes = _notes ?? const [];
    // The server checks it again.
    final isAdmin = api.auth.isAuthenticated;
    final adding = _editing == null ? component.adding : null;
    if (notes.isEmpty && adding == null && _error == null && (!isAdmin || _notes == null)) return const .empty();

    // One that is being changed is shown even if it is further down.
    final editedPlace = notes.indexWhere((note) => note.id == _editing);
    final shown = notes.take(editedPlace < _wanted ? _wanted : editedPlace + 1).toList();
    final withPicture = [
      for (final note in notes)
        if (note.picture != null) note,
    ];
    final open = withPicture.indexWhere((note) => note.id == _open);
    return section(classes: 'diary', [
      h2([.text(texts.diary)]),
      if (_error case final error?) p(classes: 'error', attributes: {'role': 'alert'}, [.text(error(texts))]),
      if (adding != null) div(key: const ValueKey('adding'), classes: 'panel', [_form(adding, null)]),
      if (notes.isNotEmpty)
        div(key: const ValueKey('notes'), classes: 'panel', [
          ul([
            for (final note in shown)
              li(key: ValueKey(note.id), [
                if (note.id == _editing && isAdmin)
                  _form(note.picture, note)
                else
                  _entry(note, texts, isAdmin: isAdmin),
              ]),
          ]),
          if (shown.length < notes.length)
            button(
              classes: 'plain',
              onClick: () => setState(() => _wanted = shown.length + _atOnce),
              [.text(texts.showMore)],
            ),
        ])
      else if (adding == null && isAdmin)
        div(classes: 'panel', [
          p(classes: 'muted', [.text(texts.diaryEmpty)]),
        ]),
      if (open >= 0)
        PictureViewer(
          pictures: [for (final note in withPicture) note.picture!],
          captionOf: (picture) {
            final note = withPicture.firstWhere((note) => note.picture!.key == picture.key);
            return '${texts.diaryKind(note.kind)} · ${texts.dateAndTime(note.happenedAt)}';
          },
          index: open,
          onChoose: (index) => setState(() => _open = withPicture[index].id),
          onClose: () => setState(() => _open = null),
        ),
    ]);
  }

  Component _entry(DiaryNote note, Texts texts, {required bool isAdmin}) {
    final name = texts.diaryKind(note.kind);
    final when = texts.dateAndTime(note.happenedAt);
    final picture = note.picture;
    final onShowDay = component.onShowDay;
    return div(classes: 'entry', [
      if (picture != null)
        button(
          classes: 'picture',
          attributes: {'aria-label': pictureName(picture, texts.showPictureTaken, texts.showClipFrom, texts)},
          onClick: () => setState(() => _open = note.id),
          [
            img(src: picture.thumbnailUrl, alt: '', loading: MediaLoading.lazy),
            if (picture.videoUrl != null) const Drawing(Drawing.play),
          ],
        ),
      div([
        h3([.text(name)]),
        small(classes: 'muted', [.text(when)]),
        if (note.note case final text?) p([.text(text)]),
        if (onShowDay != null || isAdmin)
          div(classes: 'choices', [
            if (onShowDay != null)
              button(
                classes: 'plain',
                attributes: {'aria-label': '${texts.showDay} $when'},
                onClick: () => onShowDay(note),
                [.text(texts.showDay)],
              ),
            if (isAdmin)
              button(
                classes: 'plain',
                attributes: {'aria-label': '${texts.change} $name $when'},
                onClick: () {
                  if (component.adding != null) component.onAdded();
                  setState(() {
                    _error = null;
                    _editing = note.id;
                  });
                },
                [.text(texts.change)],
              ),
          ]),
      ]),
    ]);
  }
}
