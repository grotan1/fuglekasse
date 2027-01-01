import 'package:fuglekasse_client/fuglekasse_client.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/web.dart' as web;

import '../api.dart';
import '../language.dart';
import 'field.dart';

/// Adds a bird box, or changes [box].
class BirdhouseForm extends StatefulComponent {
  const BirdhouseForm({required this.box, required this.onSaved, required this.onCancel, super.key});

  final Birdhouse? box;

  /// Called with the saved box, or with null when it has been removed.
  final void Function(Birdhouse? saved) onSaved;
  final void Function() onCancel;

  @override
  State<BirdhouseForm> createState() => _BirdhouseFormState();
}

class _BirdhouseFormState extends State<BirdhouseForm> {
  late Birdhouse _box = component.box ?? Birdhouse(name: '', slug: '');
  late var _ownSlug = component.box != null;
  late var _regular = _box.pictureIntervalMinutes > 0;
  // Suggests the normal interval if it is turned on again.
  late var _interval = switch (_box.pictureIntervalMinutes) {
    0 => '${Birdhouse(name: '', slug: '').pictureIntervalMinutes}',
    final minutes => '$minutes',
  };
  late var _clipSeconds = '${_box.clipSeconds}';
  late var _clipPause = '${_box.clipPauseMinutes}';
  late var _keepClips = '${_box.keepClipsDays}';
  var _busy = false;
  Message? _error;

  void _rename(String name) => setState(() {
    _box = _box.copyWith(name: name, slug: _ownSlug ? _box.slug : _slugFrom(name));
  });

  static String _slugFrom(String name) => name
      .toLowerCase()
      .replaceAll('æ', 'ae')
      .replaceAll('ø', 'o')
      .replaceAll('å', 'a')
      .replaceAll(RegExp('[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-|-$'), '');

  Future<void> _save() => _run(() {
    final interval = _regular ? int.tryParse(_interval.trim()) : 0;
    // The server takes 0 for turned off, and that is done with the checkbox.
    if (interval == null || (_regular && interval == 0)) {
      throw InvalidInputException(problem: InputProblem.pictureIntervalOutOfRange, lowest: 1, highest: 1440);
    }
    var box = _box.copyWith(pictureIntervalMinutes: interval);
    // Otherwise what is saved stays, also if something wrong was written.
    if (box.recordClips) {
      box = box.copyWith(
        clipSeconds: _number(_clipSeconds, InputProblem.clipSecondsOutOfRange, 10, 60),
        clipPauseMinutes: _number(_clipPause, InputProblem.clipPauseOutOfRange, 1, 1440),
        keepClipsDays: _number(_keepClips, InputProblem.keepClipsOutOfRange, 1, 3650),
      );
    }
    return api.admin.saveBirdhouse(box);
  }, failed: (texts) => texts.boxNotSaved);

  /// The server checks the limits. They are only here for something that is not a
  /// number.
  static int _number(String text, InputProblem problem, double lowest, double highest) =>
      int.tryParse(text.trim()) ?? (throw InvalidInputException(problem: problem, lowest: lowest, highest: highest));

  Future<void> _remove(Birdhouse box) async {
    if (!web.window.confirm(context.texts.confirmDeleteBox(box.name))) {
      return;
    }
    await _run(() async {
      await api.admin.deleteBirdhouse(box.id!);
      return null;
    }, failed: (texts) => texts.boxNotDeleted);
  }

  Future<void> _run(Future<Birdhouse?> Function() work, {required Message failed}) async {
    if (_busy) return;
    setState(() => _busy = true);
    Birdhouse? saved;
    Message? error;
    try {
      saved = await work();
    } on InvalidInputException catch (exception) {
      error = (texts) => texts.refusal(exception);
    } catch (_) {
      error = failed;
    }
    if (!mounted) return;
    if (error == null) return component.onSaved(saved);
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  @override
  Component build(BuildContext context) {
    final texts = context.texts;
    return form(
      events: {
        'submit': (event) {
          event.preventDefault();
          _save();
        },
      },
      [
        h2([.text(component.box == null ? texts.newBox : texts.editBox)]),
        div(classes: 'fields', [
          Field(
            name: texts.boxName,
            placeholder: texts.boxNameExample,
            required: true,
            value: _box.name,
            onInput: _rename,
          ),
          Field(
            name: texts.place,
            placeholder: texts.placeExample,
            hint: texts.placeHint,
            value: _box.area ?? '',
            onInput: (value) => _box = _box.copyWith(area: value),
          ),
        ]),
        Field(
          name: texts.description,
          placeholder: texts.descriptionExample,
          value: _box.description ?? '',
          onInput: (value) => _box = _box.copyWith(description: value),
        ),
        Field(
          name: texts.webAddress,
          hint: texts.webAddressHint('${web.window.location.origin}/box/${_box.slug}'),
          required: true,
          value: _box.slug,
          onInput: (value) => setState(() {
            _ownSlug = true;
            _box = _box.copyWith(slug: value);
          }),
        ),
        CheckField(
          name: texts.showToAll,
          hint: texts.showToAllHint,
          value: _box.visibility == BirdhouseVisibility.public,
          onChange: (value) => setState(() {
            _box = _box.copyWith(
              visibility: value ? BirdhouseVisibility.public : BirdhouseVisibility.private,
            );
          }),
        ),
        CheckField(
          name: texts.showDayByDay,
          hint: texts.showDayByDayHint,
          value: _box.showDayByDay,
          onChange: (value) => setState(() => _box = _box.copyWith(showDayByDay: value)),
        ),
        CheckField(
          name: texts.takeRegularly,
          hint: texts.takeRegularlyHint,
          value: _regular,
          onChange: (value) => setState(() => _regular = value),
        ),
        if (_regular)
          NumberField(
            name: texts.timeBetween,
            unit: texts.minutes,
            value: _interval,
            onInput: (value) => _interval = value,
          ),
        CheckField(
          name: texts.recordClips,
          hint: texts.recordClipsHint,
          value: _box.recordClips,
          onChange: (value) => setState(() => _box = _box.copyWith(recordClips: value)),
        ),
        if (_box.recordClips) ...[
          NumberField(
            name: texts.longestClip,
            unit: texts.seconds,
            hint: texts.longestClipHint,
            value: _clipSeconds,
            onInput: (value) => _clipSeconds = value,
          ),
          NumberField(
            name: texts.timeBetweenClips,
            unit: texts.minutes,
            hint: texts.timeBetweenClipsHint,
            value: _clipPause,
            onInput: (value) => _clipPause = value,
          ),
          NumberField(
            name: texts.keepClipsFor,
            unit: texts.days,
            value: _keepClips,
            onInput: (value) => _keepClips = value,
          ),
        ],
        if (_error case final error?) p(classes: 'error', attributes: {'role': 'alert'}, [.text(error(texts))]),
        div(classes: 'choices', [
          button(type: ButtonType.submit, disabled: _busy, [
            .text(component.box == null ? texts.saveAndAddCamera : texts.saveBox),
          ]),
          button(type: ButtonType.button, classes: 'plain', onClick: component.onCancel, [.text(texts.cancel)]),
          if (component.box case final box?)
            button(
              type: ButtonType.button,
              classes: 'plain danger',
              disabled: _busy,
              onClick: () => _remove(box),
              [.text(texts.deleteBox)],
            ),
        ]),
      ],
    );
  }
}
