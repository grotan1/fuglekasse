import 'package:fuglekasse_client/fuglekasse_client.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/web.dart' as web;

import '../api.dart';
import '../language.dart';
import 'field.dart';
import 'time_lapse.dart';

/// What happens to pictures after the first days, when all are kept.
enum _Older {
  hourlyForever,
  hourlyForDays,
  delete;

  String label(Texts texts) => switch (this) {
    hourlyForever => texts.keepHourlyForever,
    hourlyForDays => texts.keepHourlyForDays,
    delete => texts.deleteOlder,
  };
}

/// Adds a bird box, or changes [box].
///
/// Everything about what is saved from a box and shown to visitors is here. How
/// a camera films is in the form of the camera.
class BirdhouseForm extends StatefulComponent {
  const BirdhouseForm({
    required this.box,
    required this.cameras,
    required this.onSaved,
    required this.onCancel,
    super.key,
  });

  final Birdhouse? box;

  /// Those in [box].
  final List<AdminCamera> cameras;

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
  late var _motionInterval = '${_box.motionPictureSeconds}';
  late var _keepAll = '${_box.keepAllDays}';
  late var _older = switch (_box.keepHourlyDays) {
    null => _Older.hourlyForever,
    0 => _Older.delete,
    _ => _Older.hourlyForDays,
  };
  // Suggests a year if it is chosen later.
  late var _keepHourly = '${_older == _Older.hourlyForDays ? _box.keepHourlyDays : 365}';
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

  Future<void> _save() async {
    final Birdhouse changed;
    try {
      changed = _filledIn();
    } on InvalidInputException catch (exception) {
      return setState(() => _error = (texts) => texts.refusal(exception));
    }
    final before = component.box;
    if (before != null && _keepsLess(before, changed) && !web.window.confirm(context.texts.confirmKeepLess)) {
      return;
    }
    await _run(() => api.admin.saveBirdhouse(changed), failed: (texts) => texts.boxNotSaved);
  }

  /// The box with the numbers that are written. Those that are hidden now are
  /// left as they were, also if something wrong was written.
  Birdhouse _filledIn() {
    var box = _box.copyWith(
      // 0 is turned off, and that is done with the checkbox.
      pictureIntervalMinutes: _regular
          ? _number(_interval, InputProblem.pictureIntervalOutOfRange, 1, 1440, notZero: true)
          : 0,
      keepAllDays: _number(_keepAll, InputProblem.keepAllDaysOutOfRange, 1, 3650),
      keepHourlyDays: switch (_older) {
        _Older.hourlyForever => null,
        _Older.hourlyForDays => _number(
          _keepHourly,
          InputProblem.keepHourlyDaysOutOfRange,
          1,
          3650,
          notZero: true,
        ),
        _Older.delete => 0,
      },
    );
    if (box.motionPictures) {
      box = box.copyWith(
        motionPictureSeconds: _number(_motionInterval, InputProblem.motionIntervalOutOfRange, 5, 3600),
      );
    }
    if (box.recordClips) {
      box = box.copyWith(
        clipSeconds: _number(_clipSeconds, InputProblem.clipSecondsOutOfRange, 10, 60),
        clipPauseMinutes: _number(_clipPause, InputProblem.clipPauseOutOfRange, 1, 1440),
        keepClipsDays: _number(_keepClips, InputProblem.keepClipsOutOfRange, 1, 3650),
      );
    }
    return box;
  }

  /// Whether saving deletes pictures or clips that would have been kept.
  static bool _keepsLess(Birdhouse before, Birdhouse after) {
    // Later than any picture can be.
    const forever = 1 << 30;
    int lastDay(Birdhouse box) => switch (box.keepHourlyDays) {
      null => forever,
      final days => box.keepAllDays + days,
    };
    return after.keepAllDays < before.keepAllDays ||
        lastDay(after) < lastDay(before) ||
        after.keepClipsDays < before.keepClipsDays;
  }

  /// The server checks the limits. They are only here for something that is not a
  /// number.
  static int _number(String text, InputProblem problem, double lowest, double highest, {bool notZero = false}) =>
      switch (int.tryParse(text.trim())) {
        final number? when !(notZero && number == 0) => number,
        _ => throw InvalidInputException(problem: problem, lowest: lowest, highest: highest),
      };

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
        FormSection(
          name: texts.aboutBox,
          fields: [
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
          ],
        ),
        FormSection(
          name: texts.forVisitors,
          fields: [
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
              details: [
                ChoiceField(
                  name: texts.filmInterval,
                  hint: texts.filmIntervalHint,
                  value: _box.filmInterval,
                  choices: {
                    for (final choice in FilmInterval.values)
                      choice: texts.filmChoice(choice.minutes, _filmSeconds(choice)),
                  },
                  onChange: (value) => setState(() => _box = _box.copyWith(filmInterval: value)),
                ),
                ?_tooFewPictures(texts),
              ],
            ),
          ],
        ),
        FormSection(name: texts.pictures, about: texts.picturesAbout, fields: _pictureFields(texts)),
        FormSection(name: texts.videoClips, about: texts.videoClipsAbout, fields: _clipFields(texts)),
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

  List<Component> _pictureFields(Texts texts) => [
    CheckField(
      name: texts.takeRegularly,
      hint: texts.takeRegularlyHint,
      value: _regular,
      onChange: (value) => setState(() => _regular = value),
      details: [
        NumberField(
          name: texts.timeBetween,
          unit: texts.minutes,
          value: _interval,
          // Changes what is said about the film.
          onInput: (value) => setState(() => _interval = value),
        ),
      ],
    ),
    CheckField(
      name: texts.takePicturesOfMovement,
      hint: texts.takePicturesOfMovementHint,
      value: _box.motionPictures,
      onChange: (value) => setState(() => _box = _box.copyWith(motionPictures: value)),
      details: [
        ?_notWatching(texts),
        NumberField(
          name: texts.timeBetweenMovement,
          unit: texts.seconds,
          hint: texts.timeBetweenMovementHint,
          value: _motionInterval,
          onInput: (value) => _motionInterval = value,
        ),
      ],
    ),
    NumberField(
      name: texts.keepAllFor,
      unit: texts.days,
      value: _keepAll,
      onInput: (value) => _keepAll = value,
    ),
    ChoiceField(
      name: texts.whenOlder,
      value: _older,
      choices: {for (final choice in _Older.values) choice: choice.label(texts)},
      onChange: (value) => setState(() => _older = value),
    ),
    if (_older == _Older.hourlyForDays)
      NumberField(
        name: texts.keepHourlyFor,
        unit: texts.moreDays,
        value: _keepHourly,
        onInput: (value) => _keepHourly = value,
      ),
  ];

  List<Component> _clipFields(Texts texts) => [
    CheckField(
      name: texts.recordClips,
      hint: texts.recordClipsHint,
      value: _box.recordClips,
      onChange: (value) => setState(() => _box = _box.copyWith(recordClips: value)),
      details: [
        ?_notWatching(texts),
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
    ),
  ];

  /// How long the film from a whole day is.
  static int _filmSeconds(FilmInterval every) {
    final pictures = const Duration(days: 1).inMinutes ~/ every.minutes;
    return ((filmPace(pictures) * pictures).inMilliseconds / 1000).round();
  }

  /// Tells that the film cannot have as many pictures as chosen.
  Component? _tooFewPictures(Texts texts) {
    final minutes = _regular ? int.tryParse(_interval.trim()) : null;
    if (_regular && (minutes == null || minutes <= _box.filmInterval.minutes)) return null;
    return p(classes: 'help', [.text(texts.filmHasFewer(minutes))]);
  }

  /// Tells which cameras give nothing, since they do not look for movement.
  Component? _notWatching(Texts texts) {
    final names = [
      for (final camera in component.cameras)
        if (camera.enabled && !camera.motionEnabled) camera.name,
    ];
    return names.isEmpty ? null : p(classes: 'help', [.text(texts.camerasNotWatching(names))]);
  }
}
