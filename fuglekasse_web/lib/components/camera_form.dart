import 'dart:convert';

import 'package:fuglekasse_client/fuglekasse_client.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../api.dart';
import '../format.dart';
import 'field.dart';

/// Adds a camera to a box, or changes [camera].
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
  final void Function() onSaved;
  final void Function() onCancel;

  @override
  State<CameraForm> createState() => _CameraFormState();
}

class _CameraFormState extends State<CameraForm> {
  late var _name = component.camera?.name ?? '';
  late var _sourceUrl = component.camera?.sourceUrl ?? '';
  late var _username = component.camera?.username ?? '';
  var _password = '';
  late var _enabled = component.camera?.enabled ?? true;
  late var _motionEnabled = component.camera?.motionEnabled ?? true;
  late var _motionLimit = '${component.camera?.motionLimit ?? 0.5}';

  /// What is going on, shown on the button.
  String? _busy;
  String? _error;
  CameraTestResult? _result;

  CameraInput get _input => CameraInput(
    id: component.camera?.id,
    birdhouseId: component.birdhouseId,
    name: _name,
    enabled: _enabled,
    sourceUrl: _sourceUrl,
    username: _username,
    password: _password.isEmpty ? null : _password,
    motionEnabled: _motionEnabled,
    // The server explains what is allowed if this is not a number.
    motionLimit: double.tryParse(_motionLimit.trim().replaceAll(',', '.')) ?? 0,
  );

  Future<bool> _run(String what, Future<void> Function() work) async {
    if (_busy != null) return false;
    setState(() {
      _busy = what;
      _error = null;
      _result = null;
    });
    String? error;
    try {
      await work();
    } on InvalidInputException catch (exception) {
      error = exception.message;
    } catch (_) {
      error = 'Something went wrong. Try again.';
    }
    if (!mounted) return false;
    setState(() {
      _busy = null;
      _error = error;
    });
    return error == null;
  }

  Future<void> _test() => _run('Testing…', () async => _result = await api.admin.testCamera(_input));

  Future<void> _save() async {
    if (await _run('Saving…', () => api.admin.saveCamera(_input))) component.onSaved();
  }

  @override
  Component build(BuildContext context) {
    final camera = component.camera;
    return form(
      classes: 'camera-form',
      events: {
        'submit': (event) {
          event.preventDefault();
          _save();
        },
      },
      [
        h3([.text(camera == null ? 'New camera' : 'Edit camera')]),
        Field(
          name: 'Name',
          placeholder: 'Lid',
          required: true,
          value: _name,
          onInput: (value) => _name = value,
        ),
        Field(
          name: 'Address',
          hint: 'The RTSP address from the camera’s manual, without username and password.',
          placeholder: 'rtsp://192.168.1.20:554/stream1',
          required: true,
          value: _sourceUrl,
          onInput: (value) => _sourceUrl = value,
        ),
        Field(name: 'Username', value: _username, onInput: (value) => _username = value),
        Field(
          name: 'Password',
          type: InputType.password,
          // Stops the browser from filling in the admin's own password.
          autocomplete: 'new-password',
          hint: camera?.hasPassword ?? false ? 'Leave empty to keep the saved password.' : null,
          value: _password,
          onInput: (value) => _password = value,
        ),
        CheckField(
          name: 'In use. Clear this to pause the camera.',
          value: _enabled,
          onChange: (value) => setState(() => _enabled = value),
        ),
        CheckField(
          name: 'Look for movement',
          value: _motionEnabled,
          onChange: (value) => setState(() => _motionEnabled = value),
        ),
        if (_motionEnabled)
          Field(
            name: 'Movement limit, in percent of the picture',
            hint: [
              'A lower number finds smaller movements, but also gives more false alarms.',
              if (camera?.motionPeak case final peak?)
                'The most in the last minute was ${formatPercent(peak)}. '
                    'With nothing moving, the limit should be about three times that.',
            ].join(' '),
            value: _motionLimit,
            onInput: (value) => _motionLimit = value,
          ),
        if (_error case final error?) p(classes: 'error', attributes: {'role': 'alert'}, [.text(error)]),
        if (_result case final result?) _testResult(result),
        div(classes: 'choices', [
          button(type: ButtonType.submit, disabled: _busy != null, [.text('Save')]),
          button(
            type: ButtonType.button,
            classes: 'plain',
            disabled: _busy != null,
            onClick: _test,
            [.text(_busy ?? 'Test')],
          ),
          button(type: ButtonType.button, classes: 'plain', onClick: component.onCancel, [.text('Cancel')]),
        ]),
      ],
    );
  }

  Component _testResult(CameraTestResult result) {
    if (result.problem case final problem?) {
      return p(
        classes: 'error',
        attributes: {'role': 'alert'},
        [
          .text(switch (problem) {
            CameraProblem.unreachable =>
              'Nothing answers at this address. Check the address and that the camera is on.',
            CameraProblem.unauthorized => 'The camera did not accept the username and password.',
            CameraProblem.notFound => 'The camera answers, but has no video here. Check the last part of the address.',
            CameraProblem.noVideo => 'The camera answers, but no picture came. Try again.',
          }),
        ],
      );
    }
    final picture = result.picture!;
    final bytes = picture.buffer.asUint8List(picture.offsetInBytes, picture.lengthInBytes);
    return div(
      classes: 'test-result',
      attributes: {'role': 'status'},
      [
        img(src: 'data:image/jpeg;base64,${base64Encode(bytes)}', alt: 'Test picture from the camera'),
        p([.text('The camera works: ${result.width}×${result.height}, ${result.codec}.')]),
        if (result.codec != 'h264')
          p(classes: 'error', [
            .text('Many browsers cannot play ${result.codec}. Choose H.264 in the camera’s own settings.'),
          ]),
        if (result.hasAudio)
          p(classes: 'error', [
            .text(
              'The camera also sends sound, and visitors can hear it. '
              'It can pick up people talking nearby, so turn it off in the camera’s own settings.',
            ),
          ]),
      ],
    );
  }
}
