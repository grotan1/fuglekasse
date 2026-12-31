import 'dart:convert';

import 'package:fuglekasse_client/fuglekasse_client.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/web.dart' as web;

import '../api.dart';
import '../format.dart';
import 'field.dart';

/// How much of the picture must change before it counts as movement, in percent.
final _sensitivities = {
  0.25: 'Svært høy: også små bevegelser, men kan slå ut uten grunn',
  0.5: 'Høy: passer for de fleste (anbefalt)',
  1.0: 'Middels: bare tydelige bevegelser',
  3.0: 'Lav: bare store bevegelser',
};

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

  /// Called when the camera has been saved or removed.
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
  late var _soundEnabled = component.camera?.soundEnabled ?? false;
  late var _motionEnabled = component.camera?.motionEnabled ?? true;
  late var _motionLimit = component.camera?.motionLimit ?? 0.5;

  static const _finding = 'Leter…';

  /// What is going on, shown on the button.
  String? _busy;
  String? _error;

  /// Whether [_busy] and [_error] are about the test, and belong at its button.
  var _testing = false;
  CameraTestResult? _result;

  /// What the camera says that it has.
  CameraStreamsResult? _streams;

  CameraInput get _input => CameraInput(
    id: component.camera?.id,
    birdhouseId: component.birdhouseId,
    name: _name,
    enabled: _enabled,
    sourceUrl: _sourceUrl,
    username: _username,
    password: _password.isEmpty ? null : _password,
    soundEnabled: _soundEnabled,
    motionEnabled: _motionEnabled,
    motionLimit: _motionLimit,
  );

  Future<bool> _run(String what, Future<void> Function() work) async {
    if (_busy != null) return false;
    setState(() {
      _busy = what;
      _error = null;
      _result = null;
      if (_streams?.problem != null) _streams = null;
    });
    String? error;
    try {
      await work();
    } on InvalidInputException catch (exception) {
      error = exception.message;
    } catch (_) {
      error = 'Noe gikk galt. Prøv igjen.';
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
    await _run(_finding, () async {
      final found = await api.admin.findStreams(_input);
      _streams = found;
      if (found.streams case [final only]) _sourceUrl = only.url;
    });
  }

  Future<void> _test() async {
    _testing = true;
    await _run('Tester…', () async => _result = await api.admin.testCamera(_input));
  }

  Future<void> _save() => _finish('Lagrer…', () => api.admin.saveCamera(_input));

  Future<void> _remove(AdminCamera camera) async {
    if (!web.window.confirm('Vil du slette kameraet «${camera.name}» og alle bildene fra det? Det kan ikke angres.')) {
      return;
    }
    await _finish('Sletter…', () => api.admin.deleteCamera(camera.id));
  }

  Future<void> _finish(String what, Future<void> Function() work) async {
    _testing = false;
    if (await _run(what, work)) component.onSaved();
  }

  @override
  Component build(BuildContext context) {
    final camera = component.camera;
    final busy = _busy != null;
    final error = switch (_error) {
      final error? => p(classes: 'error', attributes: {'role': 'alert'}, [.text(error)]),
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
        h4([.text(camera == null ? 'Nytt kamera' : 'Rediger kameraet')]),
        Field(
          name: 'Navn på kameraet',
          placeholder: 'For eksempel Taket',
          required: true,
          value: _name,
          onInput: (value) => _name = value,
        ),
        CheckField(
          name: 'Kameraet er i bruk',
          hint: 'Uten dette er kameraet satt på pause: ingen video og ingen nye bilder.',
          value: _enabled,
          onChange: (value) => setState(() => _enabled = value),
        ),
        fieldset([
          legend([.text('Tilkobling')]),
          Field(
            name: 'Kameraets adresse',
            hint:
                'Skriv IP-adressen, og brukernavnet og passordet under, og trykk «Finn video». '
                'Du kan også skrive hele RTSP-adressen fra bruksanvisningen, uten brukernavn og passord.',
            placeholder: '192.168.1.20',
            required: true,
            value: _sourceUrl,
            onInput: (value) => _sourceUrl = value,
          ),
          div(classes: 'fields', [
            Field(name: 'Brukernavn', value: _username, onInput: (value) => _username = value),
            Field(
              name: 'Passord',
              type: InputType.password,
              // Stops the browser from filling in the admin's own password.
              autocomplete: 'new-password',
              hint: camera?.hasPassword ?? false ? 'Passordet er lagret. La feltet stå tomt for å beholde det.' : null,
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
              [.text(_busy == _finding ? _finding : 'Finn video')],
            ),
            button(
              type: ButtonType.button,
              classes: 'plain',
              disabled: busy,
              onClick: _test,
              [.text(busy && _testing && _busy != _finding ? _busy! : 'Test tilkoblingen')],
            ),
          ]),
          if (_testing) ?error,
          if (_streams case final streams?) _streamChoices(streams),
          if (_result case final result?) _testResult(result),
        ]),
        fieldset([
          legend([.text('Lyd')]),
          CheckField(
            name: 'Send lyd til besøkende',
            hint:
                'Uten dette henter serveren bare bildet, og ingen kan høre kameraet. '
                'Husk at det kan fange opp folk som snakker i nærheten.',
            value: _soundEnabled,
            onChange: (value) => setState(() => _soundEnabled = value),
          ),
        ]),
        fieldset([
          legend([.text('Bevegelse')]),
          CheckField(
            name: 'Ta bilder når noe beveger seg',
            hint: 'Bildene får merket «bevegelse» på siden til kassen.',
            value: _motionEnabled,
            onChange: (value) => setState(() => _motionEnabled = value),
          ),
          if (_motionEnabled)
            ChoiceField(
              name: 'Følsomhet',
              value: _motionLimit,
              choices: {
                ..._sensitivities,
                // A limit that was set in another way.
                if (component.camera?.motionLimit case final saved? when !_sensitivities.containsKey(saved))
                  saved: 'Egen: ${formatNumber(saved)} % av bildet',
              },
              onChange: (value) => setState(() => _motionLimit = value),
              hint: switch (camera?.motionPeak) {
                null => null,
                final peak when peak >= _motionLimit =>
                  'Det siste minuttet var det nok bevegelse til å ta bilde. '
                      'Skjedde det ingenting foran kameraet, bør du velge lavere følsomhet.',
                _ =>
                  'Det siste minuttet var det for lite bevegelse til å ta bilde. '
                      'Var det en fugl der, bør du velge høyere følsomhet.',
              },
            ),
        ]),
        if (!_testing) ?error,
        div(classes: 'choices', [
          button(type: ButtonType.submit, disabled: busy, [.text(busy && !_testing ? _busy! : 'Lagre kameraet')]),
          button(type: ButtonType.button, classes: 'plain', onClick: component.onCancel, [.text('Avbryt')]),
          if (camera != null)
            button(
              type: ButtonType.button,
              classes: 'plain danger',
              disabled: busy,
              onClick: () => _remove(camera),
              [.text('Slett kameraet')],
            ),
        ]),
      ],
    );
  }

  Component _streamChoices(CameraStreamsResult result) {
    if (result.problem case final problem?) {
      return p(
        classes: 'error',
        attributes: {'role': 'alert'},
        [
          .text(switch (problem) {
            CameraProblem.unreachable =>
              'Fant ikke kameraet med ONVIF. Sjekk adressen, og at ONVIF er slått på i kameraets egne '
                  'innstillinger. Du kan også skrive hele RTSP-adressen selv.',
            CameraProblem.unauthorized => 'Kameraet godtok ikke brukernavnet og passordet.',
            _ => 'Kameraet svarer, men sier ikke hvilken video det har. Skriv hele RTSP-adressen selv.',
          }),
        ],
      );
    }
    return div(
      classes: 'streams',
      attributes: {'role': 'status'},
      [
        p([
          .text(
            result.streams.length == 1
                ? 'Kameraet har én video, og adressen er fylt ut.'
                : 'Velg videoen som skal brukes. En stor video er skarpest. '
                      'En liten bruker mindre nettlinje og gir serveren mindre å gjøre.',
          ),
        ]),
        div(classes: 'choices', [
          for (final stream in result.streams)
            button(
              key: ValueKey(stream.url),
              type: ButtonType.button,
              classes: 'plain',
              attributes: {'aria-pressed': '${stream.url == _sourceUrl}'},
              onClick: () => setState(() {
                _sourceUrl = stream.url;
                _result = null;
              }),
              [.text(_describe(stream))],
            ),
        ]),
        if (result.streams.any((stream) => stream.codec != 'h264'))
          p(classes: 'muted', [
            .text('Velg helst H.264. Mange nettlesere kan ikke spille av andre formater.'),
          ]),
      ],
    );
  }

  static String _describe(CameraStream stream) => [
    '${stream.width} × ${stream.height}',
    switch (stream.codec) {
      'h264' => 'H.264',
      'h265' => 'H.265',
      final other => other.toUpperCase(),
    },
    if (stream.frameRate case final rate?) '$rate bilder/s',
  ].join(' · ');

  Component _testResult(CameraTestResult result) {
    if (result.problem case final problem?) {
      return p(
        classes: 'error',
        attributes: {'role': 'alert'},
        [
          .text(switch (problem) {
            CameraProblem.unreachable => 'Ingen svarer på denne adressen. Sjekk adressen, og at kameraet er slått på.',
            CameraProblem.unauthorized => 'Kameraet godtok ikke brukernavnet og passordet.',
            CameraProblem.notFound => 'Kameraet svarer, men har ingen video her. Sjekk den siste delen av adressen.',
            CameraProblem.noVideo => 'Kameraet svarer, men det kom ikke noe bilde. Prøv igjen.',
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
        img(src: 'data:image/jpeg;base64,${base64Encode(bytes)}', alt: 'Testbilde fra kameraet'),
        p([.text('Kameraet virker. Bildet er ${result.width}×${result.height}, videoformatet er ${result.codec}.')]),
        if (result.codec != 'h264')
          p(classes: 'error', [
            .text('Mange nettlesere kan ikke spille av ${result.codec}. Velg H.264 i kameraets egne innstillinger.'),
          ]),
        if (result.hasAudio)
          if (_soundEnabled)
            p(classes: 'error', [
              .text(
                'Kameraet sender lyd, og besøkende kan høre den. '
                'Den kan fange opp folk som snakker i nærheten.',
              ),
            ])
          else
            p([.text('Kameraet har lyd, men den blir ikke sendt til besøkende.')])
        else if (_soundEnabled)
          p([.text('Kameraet sender ikke lyd. Den kan være slått av i kameraets egne innstillinger.')]),
      ],
    );
  }
}
