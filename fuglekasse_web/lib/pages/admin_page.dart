import 'dart:async';

import 'package:fuglekasse_client/fuglekasse_client.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_router/jaspr_router.dart';

import '../api.dart';
import '../components/birdhouse_form.dart';
import '../components/camera_form.dart';
import '../components/settings_form.dart';
import '../format.dart';

/// What the admin is filling in. Only one form is open at a time.
sealed class _Form {}

class _BoxForm extends _Form {
  _BoxForm(this.box);

  /// Null for a new box.
  final Birdhouse? box;
}

class _CameraForm extends _Form {
  _CameraForm(this.birdhouseId, this.camera);

  final int birdhouseId;

  /// Null for a new camera.
  final AdminCamera? camera;
}

/// Boxes and cameras, for the admin.
class AdminPage extends StatefulComponent {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  AdminOverview? _overview;
  String? _error;
  _Form? _form;
  var _showSettings = false;
  late final Timer _refresh;

  @override
  void initState() {
    super.initState();
    _load();
    // Keeps the camera status up to date.
    _refresh = Timer.periodic(const Duration(seconds: 5), (_) => _load());
  }

  @override
  void dispose() {
    _refresh.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final overview = await api.admin.overview();
      if (!mounted) return;
      setState(() {
        _overview = overview;
        if (!_canShow(_form, overview)) _form = null;
        _error = null;
      });
    } on ServerpodClientUnauthorized {
      await _signOut();
    } on ServerpodClientForbidden {
      if (mounted) setState(() => _error = 'Denne kontoen kan ikke administrere fuglekassene.');
    } catch (_) {
      if (mounted) setState(() => _error = 'Får ikke kontakt med serveren. Prøver igjen…');
    }
  }

  /// False when what the form is about has been removed somewhere else.
  static bool _canShow(_Form? form, AdminOverview overview) => switch (form) {
    null || _BoxForm(box: null) => true,
    _BoxForm(:final box?) => overview.boxes.any((item) => item.birdhouse.id == box.id),
    _CameraForm(:final birdhouseId, :final camera) => overview.boxes.any(
      (item) => item.birdhouse.id == birdhouseId && (camera == null || item.cameras.any((c) => c.id == camera.id)),
    ),
  };

  Future<void> _signOut() async {
    await api.auth.signOutDevice();
    if (mounted) context.replace('/login');
  }

  void _open(_Form? form) => setState(() => _form = form);

  Future<void> _onSaved() async {
    _open(null);
    await _load();
  }

  /// Goes on to the camera, since a new box shows nothing without one.
  Future<void> _onBoxAdded(Birdhouse box) async {
    await _onSaved();
    if (mounted) _open(_CameraForm(box.id!, null));
  }

  @override
  Component build(BuildContext context) {
    final overview = _overview;
    return .fragment([
      div(classes: 'row', [
        h1([.text('Administrer')]),
        button(classes: 'plain', onClick: _signOut, [.text('Logg ut')]),
      ]),
      nav(classes: 'tabs', [
        _tab('Kasser', settings: false),
        _tab('Innstillinger', settings: true),
      ]),
      if (_error case final error?) p(classes: 'error', attributes: {'role': 'alert'}, [.text(error)]),
      if (_showSettings)
        const SettingsForm()
      else if (overview != null) ...[
        if (!overview.videoServerOnline)
          p(
            classes: 'error',
            attributes: {'role': 'alert'},
            [
              .text('Videoserveren svarer ikke, så ingen kameraer virker akkurat nå.'),
            ],
          ),
        p(classes: 'muted', [
          .text('Hver kasse har sin egen side for besøkende. Kameraet som filmer, hører til inne i kassen.'),
        ]),
        if (overview.boxes.isEmpty && _form == null) p(classes: 'message', [.text('Du har ingen kasser ennå.')]),
        for (final box in overview.boxes) _box(box),
        if (_form case _BoxForm(box: null))
          section(key: const ValueKey('new box'), classes: 'panel', [_boxForm(null)])
        else if (_form == null)
          button(onClick: () => _open(_BoxForm(null)), [.text('Legg til kasse')]),
      ] else if (_error == null)
        p(classes: 'message', [.text('Laster…')]),
    ]);
  }

  Component _tab(String name, {required bool settings}) => button(
    classes: 'tab',
    attributes: {'aria-pressed': '${settings == _showSettings}'},
    onClick: () => setState(() => _showSettings = settings),
    [.text(name)],
  );

  Component _boxForm(Birdhouse? box) => BirdhouseForm(
    key: ValueKey('box ${box?.id}'),
    box: box,
    onSaved: (saved) => box == null && saved != null ? _onBoxAdded(saved) : _onSaved(),
    onCancel: () => _open(null),
  );

  Component _cameraForm(int birdhouseId, AdminCamera? camera) => CameraForm(
    key: ValueKey('camera $birdhouseId ${camera?.id}'),
    birdhouseId: birdhouseId,
    camera: camera,
    onSaved: _onSaved,
    onCancel: () => _open(null),
  );

  /// A box with its cameras inside. The other buttons are hidden while a form
  /// is open, so that nothing filled in is lost by accident.
  Component _box(AdminBirdhouse item) {
    final AdminBirdhouse(birdhouse: box, :cameras) = item;
    final form = _form;
    // Visitors get the video from the first camera in use.
    final inUse = cameras.where((camera) => camera.enabled);
    final shown = inUse.length > 1 ? inUse.first : null;

    return section(key: ValueKey(box.id), classes: 'panel', [
      if (form is _BoxForm && form.box?.id == box.id)
        _boxForm(box)
      else
        div(classes: 'row', [
          div([
            h2([.text(box.name)]),
            p(
              classes: 'muted',
              box.visibility == BirdhouseVisibility.public
                  ? [.text('Synlig for alle · '), Link(to: '/box/${box.slug}', child: .text('Se siden'))]
                  : [.text('Skjult for besøkende')],
            ),
          ]),
          if (form == null) _editButton('Rediger kassen', box.name, _BoxForm(box)),
        ]),
      div(classes: 'inside', [
        h3([.text(cameras.length > 1 ? 'Kameraer i denne kassen' : 'Kamera i denne kassen')]),
        if (shown != null) p(classes: 'muted', [.text('Besøkende ser video fra «${shown.name}».')]),
        for (final camera in cameras)
          if (form is _CameraForm && form.camera?.id == camera.id)
            _cameraForm(box.id!, camera)
          else
            _camera(box, camera),
        if (form is _CameraForm && form.camera == null && form.birdhouseId == box.id)
          _cameraForm(box.id!, null)
        else ...[
          if (cameras.isEmpty)
            p(classes: 'muted', [.text('Det er ikke noe kamera her ennå, så kassen har ingen video å vise.')]),
          if (form == null)
            button(
              classes: cameras.isEmpty ? '' : 'plain',
              attributes: {'aria-label': 'Legg til kamera i ${box.name}'},
              onClick: () => _open(_CameraForm(box.id!, null)),
              [.text(cameras.isEmpty ? 'Legg til kamera' : 'Legg til et kamera til')],
            ),
        ],
      ]),
    ]);
  }

  Component _camera(Birdhouse box, AdminCamera camera) {
    final sends = camera.soundEnabled ? 'Sender video med lyd' : 'Sender video';
    final (state, text) = switch (camera) {
      AdminCamera(enabled: false) => ('paused', 'Satt på pause'),
      AdminCamera(online: true, motionEnabled: false) => ('on', '$sends, ser ikke etter bevegelse'),
      AdminCamera(online: true, :final motionNow?, :final motionLimit) when motionNow >= motionLimit => (
        'on',
        '$sends, noe beveger seg',
      ),
      AdminCamera(online: true) => ('on', sends),
      AdminCamera(:final lastSeenAt?) => ('off', 'Frakoblet, sist sett ${formatWhen(lastSeenAt)}'),
      _ => ('off', 'Ingen video ennå'),
    };
    return div(key: ValueKey('row ${camera.id}'), classes: 'row camera', [
      div([
        strong([.text(camera.name)]),
        p(classes: 'muted status $state', [.text(text)]),
      ]),
      if (_form == null) _editButton('Rediger kameraet', camera.name, _CameraForm(box.id!, camera)),
    ]);
  }

  Component _editButton(String text, String name, _Form form) => button(
    classes: 'plain',
    attributes: {'aria-label': '$text $name'},
    onClick: () => _open(form),
    [.text(text)],
  );
}
