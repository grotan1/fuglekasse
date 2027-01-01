import 'package:fuglekasse_client/fuglekasse_client.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/web.dart' as web;

import '../api.dart';
import '../language.dart';
import 'field.dart';

/// What the admin writes in the diary about [picture], or changes in [note].
class DiaryForm extends StatefulComponent {
  const DiaryForm({
    required this.picture,
    required this.note,
    required this.onSaved,
    required this.onCancel,
    required this.onSignedOut,
    super.key,
  });

  /// Null if it has been deleted.
  final Picture? picture;

  /// Null for something new.
  final DiaryNote? note;
  final void Function() onSaved;
  final void Function() onCancel;

  /// Called when nothing could be saved since the admin is not signed in now.
  final void Function() onSignedOut;

  @override
  State<DiaryForm> createState() => _DiaryFormState();
}

enum _Work { saving, deleting }

class _DiaryFormState extends State<DiaryForm> {
  late var _kind = component.note?.kind ?? DiaryKind.visit;
  late var _text = component.note?.note ?? '';
  _Work? _busy;
  Message? _error;

  final _formKey = GlobalNodeKey<web.HTMLFormElement>();

  @override
  void initState() {
    super.initState();
    context.binding.addPostFrameCallback(() {
      if (!mounted) return;
      final form = _formKey.currentNode;
      (form?.querySelector('select') as web.HTMLElement?)?.focus(web.FocusOptions(preventScroll: true));
      form?.scrollIntoView(web.ScrollIntoViewOptions(behavior: 'smooth', block: 'center'));
    });
  }

  Future<void> _run(_Work what, Future<void> Function() work) async {
    if (_busy != null) return;
    setState(() {
      _busy = what;
      _error = null;
    });
    Message? error;
    try {
      await work();
    } on InvalidInputException catch (exception) {
      error = (texts) => texts.refusal(exception);
    } on ServerpodClientUnauthorized {
      await api.auth.signOutDevice();
      if (mounted) component.onSignedOut();
      return;
    } catch (_) {
      error = (texts) => texts.somethingWentWrong;
    }
    if (!mounted) return;
    setState(() {
      _busy = null;
      _error = error;
    });
    if (error == null) component.onSaved();
  }

  void _save() {
    final text = _text.trim().isEmpty ? null : _text;
    _run(_Work.saving, () async {
      if (component.note case final note?) {
        await api.admin.changeDiary(note.id, _kind, text);
      } else {
        await api.admin.addToDiary(component.picture!.key, _kind, text);
      }
    });
  }

  void _delete(DiaryNote note) {
    final texts = context.texts;
    final name = texts.diaryKind(note.kind);
    if (!web.window.confirm(texts.confirmDeleteFromDiary(name, texts.dateAndTime(note.happenedAt)))) return;
    _run(_Work.deleting, () => api.admin.removeFromDiary(note.id));
  }

  @override
  Component build(BuildContext context) {
    final texts = context.texts;
    final DiaryForm(:picture, :note) = component;
    final busy = _busy != null;
    return form(
      key: _formKey,
      events: {
        'submit': (event) {
          event.preventDefault();
          _save();
        },
      },
      [
        h3([.text(note == null ? texts.addToDiary : texts.editDiary)]),
        div(classes: 'entry', [
          if (picture != null) img(src: picture.thumbnailUrl, alt: ''),
          div([
            ChoiceField(
              name: texts.whatHappened,
              value: _kind,
              choices: {for (final kind in DiaryKind.values) kind: texts.diaryKind(kind)},
              onChange: (value) => setState(() => _kind = value),
            ),
            Field(
              name: texts.diaryText,
              placeholder: texts.diaryTextExample,
              hint: texts.diaryTextHint,
              value: _text,
              onInput: (value) => _text = value,
            ),
          ]),
        ]),
        if (_error case final error?) p(classes: 'error', attributes: {'role': 'alert'}, [.text(error(texts))]),
        div(classes: 'choices', [
          button(type: ButtonType.submit, disabled: busy, [
            .text(_busy == _Work.saving ? texts.saving : texts.saveDiary),
          ]),
          button(type: ButtonType.button, classes: 'plain', onClick: component.onCancel, [.text(texts.cancel)]),
          if (note != null)
            button(
              type: ButtonType.button,
              classes: 'plain danger',
              disabled: busy,
              onClick: () => _delete(note),
              [.text(_busy == _Work.deleting ? texts.deleting : texts.deleteFromDiary)],
            ),
        ]),
      ],
    );
  }
}
