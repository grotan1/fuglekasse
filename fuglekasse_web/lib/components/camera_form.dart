import 'dart:convert';

import 'package:fuglekasse_client/fuglekasse_client.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/web.dart' as web;

import '../api.dart';
import '../language.dart';
import 'field.dart';

/// How much of the picture must change before it counts as movement, in percent.
Map<double, String> _sensitivities(Texts texts) => {
  0.25: texts.sensitivityVeryHigh,
  0.5: texts.sensitivityHigh,
  1.0: texts.sensitivityMedium,
  3.0: texts.sensitivityLow,
};

enum _Work { finding, testing, saving, deleting }

/// Adds a camera to a box, or changes [camera]. What is saved when it sees
/// movement is in the form of the box.
class CameraForm extends StatefulComponent {
  const CameraForm({
    required this.birdhouseId,
    required this.camera,
    required this.onSaved,
    required this.onCancel,
    super.key,
  });

  final int birdhouseId;
  final AdminCamera? camera;

  /// Called when the camera has been saved or removed.
  final void Function() onSaved;
  final void Function() onCancel;

  @override
  State<CameraForm> createState() => _CameraFormState();
}

class _CameraFormState extends State<CameraForm> {
  late var _name = component.camera?.name ?? '';
  late var _sourceUrl = component.camera?.sourceUrl ?? '';
  late var _smallSourceUrl = component.camera?.smallSourceUrl ?? '';
  late var _username = component.camera?.username ?? '';
  var _password = '';
  late var _enabled = component.camera?.enabled ?? true;
  late var _soundEnabled = component.camera?.soundEnabled ?? false;
  late var _motionEnabled = component.camera?.motionEnabled ?? true;
  late var _motionLimit = component.camera?.motionLimit ?? 0.5;

  /// What is going on, shown on the button for it.
  _Work? _busy;
  Message? _error;

  /// Whether [_error] is about finding or testing video, and belongs there.
  var _testing = false;
  CameraTestResult? _result;

  /// Whether the small video was tested too.
  var _testedSmall = false;

  /// What the camera says that it has.
  CameraStreamsResult? _streams;

  /// Whether the small video was filled in after asking the camera.
  var _filledInSmall = false;

  CameraInput get _input => CameraInput(
    id: component.camera?.id,
    birdhouseId: component.birdhouseId,
    name: _name,
    enabled: _enabled,
    sourceUrl: _sourceUrl,
    smallSourceUrl: _smallSourceUrl,
    username: _username,
    password: _password.isEmpty ? null : _password,
    soundEnabled: _soundEnabled,
    motionEnabled: _motionEnabled,
    motionLimit: _motionLimit,
  );

  Future<bool> _run(_Work what, Future<void> Function() work) async {
    if (_busy != null) return false;
    setState(() {
      _busy = what;
      _error = null;
      _result = null;
      if (_streams?.problem != null) _streams = null;
    });
    Message? error;
    try {
      await work();
    } on InvalidInputException catch (exception) {
      error = (texts) => texts.refusal(exception);
    } catch (_) {
      error = (texts) => texts.somethingWentWrong;
    }
    if (!mounted) return false;
    setState(() {
      _busy = null;
      _error = error;
    });
    return error == null;
  }

  Future<void> _findVideo() async {
    _testing = true;
    _streams = null;
    _filledInSmall = false;
    await _run(_Work.finding, () async {
      final found = await api.admin.findStreams(_input);
      _streams = found;
      if (found.streams case [final only]) _sourceUrl = only.url;
      if (_smallSourceUrl.isEmpty) {
        _smallSourceUrl = _smallestOf(found.streams)?.url ?? '';
        _filledInSmall = _smallSourceUrl.isNotEmpty;
      }
    });
  }

  /// The smallest video that is large enough to look for movement in. The first
  /// one is the largest, which is for the visitors.
  CameraStream? _smallestOf(List<CameraStream> streams) => streams
      .skip(1)
      .where((stream) => stream.url != _sourceUrl && stream.width >= 320 && {'h264', 'h265'}.contains(stream.codec))
      .lastOrNull;

  Future<void> _test() async {
    _testing = true;
    await _run(_Work.testing, () async {
      final input = _input;
      _result = await api.admin.testCamera(input);
      _testedSmall = input.smallSourceUrl!.trim().isNotEmpty;
    });
  }

  Future<void> _save() => _finish(_Work.saving, () => api.admin.saveCamera(_input));

  Future<void> _remove(AdminCamera camera) async {
    if (!web.window.confirm(context.texts.confirmDeleteCamera(camera.name))) {
      return;
    }
    await _finish(_Work.deleting, () => api.admin.deleteCamera(camera.id));
  }

  Future<void> _finish(_Work what, Future<void> Function() work) async {
    _testing = false;
    if (await _run(what, work)) component.onSaved();
  }

  @override
  Component build(BuildContext context) {
    final texts = context.texts;
    final camera = component.camera;
    final busy = _busy != null;
    final error = switch (_error) {
      final error? => p(classes: 'error', attributes: {'role': 'alert'}, [.text(error(texts))]),
      null => null,
    };
    return form(
      classes: 'camera-form',
      events: {
        'submit': (event) {
          event.preventDefault();
          _save();
        },
      },
      [
        h4([.text(camera == null ? texts.newCamera : texts.editCamera)]),
        FormSection(
          name: texts.camera,
          fields: [
            Field(
              name: texts.cameraName,
              placeholder: texts.cameraNameExample,
              required: true,
              value: _name,
              onInput: (value) => _name = value,
            ),
            CheckField(
              name: texts.cameraInUse,
              hint: texts.cameraInUseHint,
              value: _enabled,
              onChange: (value) => setState(() => _enabled = value),
            ),
          ],
        ),
        FormSection(
          name: texts.connection,
          fields: [
            Field(
              name: texts.cameraAddress,
              hint: texts.cameraAddressHint,
              placeholder: '192.168.1.20',
              required: true,
              value: _sourceUrl,
              onInput: (value) => _sourceUrl = value,
            ),
            div(classes: 'fields', [
              Field(name: texts.username, value: _username, onInput: (value) => _username = value),
              Field(
                name: texts.password,
                secret: true,
                hint: camera?.hasPassword ?? false ? texts.passwordIsSaved : null,
                value: _password,
                onInput: (value) => _password = value,
              ),
            ]),
            div(classes: 'choices', [
              button(
                type: ButtonType.button,
                classes: 'plain',
                disabled: busy,
                onClick: _findVideo,
                [.text(_busy == _Work.finding ? texts.finding : texts.findVideo)],
              ),
              button(
                type: ButtonType.button,
                classes: 'plain',
                disabled: busy,
                onClick: _test,
                [.text(_busy == _Work.testing ? texts.testing : texts.testConnection)],
              ),
            ]),
            if (_testing) ?error,
            if (_streams case final streams?) _streamChoices(streams),
            if (_result case final result?) _testResult(result),
          ],
        ),
        FormSection(
          name: texts.sound,
          fields: [
            CheckField(
              name: texts.sendSound,
              hint: texts.sendSoundHint,
              value: _soundEnabled,
              onChange: (value) => setState(() => _soundEnabled = value),
            ),
          ],
        ),
        FormSection(
          name: texts.movement,
          about: texts.movementAbout,
          fields: [
            CheckField(
              name: texts.watchMovement,
              hint: texts.watchMovementHint,
              value: _motionEnabled,
              onChange: (value) => setState(() => _motionEnabled = value),
              details: [
                ChoiceField(
                  name: texts.sensitivity,
                  value: _motionLimit,
                  choices: {
                    ..._sensitivities(texts),
                    // A limit that was set in another way.
                    if (component.camera?.motionLimit case final saved? when !_sensitivities(texts).containsKey(saved))
                      saved: texts.sensitivityOwn(texts.number(saved)),
                  },
                  onChange: (value) => setState(() => _motionLimit = value),
                  hint: switch (camera?.motionPeak) {
                    null => null,
                    final peak when peak >= _motionLimit => texts.enoughMovement,
                    _ => texts.tooLittleMovement,
                  },
                ),
                Field(
                  name: texts.smallVideo,
                  hint: texts.smallVideoHint,
                  value: _smallSourceUrl,
                  onInput: (value) => _smallSourceUrl = value,
                ),
                if (_streams case CameraStreamsResult(:final streams) when streams.length > 1)
                  _streamButtons(
                    streams.where((stream) => stream.url != _sourceUrl),
                    chosen: _smallSourceUrl,
                    // Choosing it again takes it away.
                    onChoose: (url) => _smallSourceUrl = url == _smallSourceUrl ? '' : url,
                  ),
                if (camera?.detectorVideo case final use? when _smallSourceUrl == camera?.smallSourceUrl)
                  if (texts.smallVideoNow(use) case final text?) p(classes: 'muted', [.text(text)]),
              ],
            ),
          ],
        ),
        if (!_testing) ?error,
        div(classes: 'choices', [
          button(type: ButtonType.submit, disabled: busy, [
            .text(switch (_busy) {
              _Work.saving => texts.saving,
              _Work.deleting => texts.deleting,
              _ => texts.saveCamera,
            }),
          ]),
          button(type: ButtonType.button, classes: 'plain', onClick: component.onCancel, [.text(texts.cancel)]),
          if (camera != null)
            button(
              type: ButtonType.button,
              classes: 'plain danger',
              disabled: busy,
              onClick: () => _remove(camera),
              [.text(texts.deleteCamera)],
            ),
        ]),
      ],
    );
  }

  Component _streamChoices(CameraStreamsResult result) {
    final texts = context.texts;
    if (result.problem case final problem?) {
      return p(
        classes: 'error',
        attributes: {'role': 'alert'},
        [
          .text(texts.findProblem(problem)),
        ],
      );
    }
    return div(
      classes: 'streams',
      attributes: {'role': 'status'},
      [
        p([.text(result.streams.length == 1 ? texts.foundOneVideo : texts.foundManyVideos)]),
        _streamButtons(
          result.streams,
          chosen: _sourceUrl,
          onChoose: (url) {
            _sourceUrl = url;
            if (_smallSourceUrl == url) _smallSourceUrl = '';
          },
        ),
        if (_filledInSmall && _motionEnabled && _smallSourceUrl.isNotEmpty)
          p(classes: 'muted', [.text(texts.smallVideoFilledIn)]),
        if (result.streams.any((stream) => stream.codec != 'h264')) p(classes: 'muted', [.text(texts.preferH264)]),
      ],
    );
  }

  /// One button for each of [streams], to choose its address.
  Component _streamButtons(
    Iterable<CameraStream> streams, {
    required String chosen,
    required void Function(String url) onChoose,
  }) => div(classes: 'choices', [
    for (final stream in streams)
      button(
        key: ValueKey(stream.url),
        type: ButtonType.button,
        classes: 'plain',
        attributes: {'aria-pressed': '${stream.url == chosen}'},
        onClick: () => setState(() {
          onChoose(stream.url);
          _result = null;
        }),
        [.text(_describe(stream, context.texts))],
      ),
  ]);

  static String _describe(CameraStream stream, Texts texts) => [
    '${stream.width} × ${stream.height}',
    switch (stream.codec) {
      'h264' => 'H.264',
      'h265' => 'H.265',
      final other => other.toUpperCase(),
    },
    if (stream.frameRate case final rate?) texts.pictureRate(rate),
  ].join(' · ');

  Component _testResult(CameraTestResult result) {
    final texts = context.texts;
    if (result.problem case final problem?) {
      return p(
        classes: 'error',
        attributes: {'role': 'alert'},
        [
          .text(texts.testProblem(problem)),
        ],
      );
    }
    final picture = result.picture!;
    final bytes = picture.buffer.asUint8List(picture.offsetInBytes, picture.lengthInBytes);
    return div(
      classes: 'test-result',
      attributes: {'role': 'status'},
      [
        img(src: 'data:image/jpeg;base64,${base64Encode(bytes)}', alt: texts.testPicture),
        p([
          .text(texts.cameraWorks(size: '${result.width}×${result.height}', format: '${result.codec}')),
        ]),
        if (result.codec != 'h264') p(classes: 'error', [.text(texts.formatNotPlayed('${result.codec}'))]),
        if (result.hasAudio)
          if (_soundEnabled) p(classes: 'error', [.text(texts.soundIsSent)]) else p([.text(texts.soundIsNotSent)])
        else if (_soundEnabled)
          p([.text(texts.cameraHasNoSound)]),
        if (_testedSmall)
          if (result.smallProblem case final problem?)
            p(classes: 'error', [.text(texts.smallVideoProblem(problem))])
          else
            p([.text(texts.smallVideoWorks)]),
      ],
    );
  }
}
