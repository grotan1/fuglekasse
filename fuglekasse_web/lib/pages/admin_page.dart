import 'dart:async';

import 'package:fuglekasse_client/fuglekasse_client.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_router/jaspr_router.dart';

import '../api.dart';
import '../components/birdhouse_form.dart';
import '../components/camera_form.dart';
import '../components/password_form.dart';
import '../components/settings_form.dart';
import '../language.dart';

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
  Message? _error;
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
      if (mounted) setState(() => _error = (texts) => texts.notAnAdmin);
    } catch (_) {
      if (mounted) setState(() => _error = (texts) => texts.noContactTrying);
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
    final texts = context.texts;
    final overview = _overview;
    return .fragment([
      div(classes: 'row', [
        h1([.text(texts.manage)]),
        button(classes: 'plain', onClick: _signOut, [.text(texts.signOut)]),
      ]),
      nav(classes: 'tabs', [
        _tab(texts.tabBoxes, settings: false),
        _tab(texts.tabSettings, settings: true),
      ]),
      if (_error case final error?) p(classes: 'error', attributes: {'role': 'alert'}, [.text(error(texts))]),
      if (_showSettings)
        const .fragment([SettingsForm(), PasswordForm()])
      else if (overview != null) ...[
        if (!overview.videoServerOnline)
          p(classes: 'error', attributes: {'role': 'alert'}, [.text(texts.videoServerAway)]),
        p(classes: 'muted', [.text(texts.manageIntro)]),
        if (overview.boxes.isEmpty && _form == null) p(classes: 'message', [.text(texts.noBoxesYet)]),
        for (final box in overview.boxes) _box(box),
        if (_form case _BoxForm(box: null))
          section(key: const ValueKey('new box'), classes: 'panel', [_boxForm(null, const [])])
        else if (_form == null)
          button(onClick: () => _open(_BoxForm(null)), [.text(texts.addBox)]),
      ] else if (_error == null)
        p(classes: 'message', [.text(texts.loading)]),
    ]);
  }

  Component _tab(String name, {required bool settings}) => button(
    classes: 'tab',
    attributes: {'aria-pressed': '${settings == _showSettings}'},
    onClick: () => setState(() => _showSettings = settings),
    [.text(name)],
  );

  Component _boxForm(Birdhouse? box, List<AdminCamera> cameras) => BirdhouseForm(
    key: ValueKey('box ${box?.id}'),
    box: box,
    cameras: cameras,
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
    final texts = context.texts;

    return section(key: ValueKey(box.id), classes: 'panel', [
      if (form is _BoxForm && form.box?.id == box.id)
        _boxForm(box, cameras)
      else
        div(classes: 'row', [
          div([
            h2([.text(box.name)]),
            p(classes: 'muted', [
              .text(box.visibility == BirdhouseVisibility.public ? texts.visibleToAll : texts.hiddenFromVisitors),
              .text(' · '),
              Link(to: '/box/${box.slug}', child: .text(texts.seeThePage)),
            ]),
          ]),
          if (form == null) _editButton(texts.editBox, box.name, _BoxForm(box)),
        ]),
      div(classes: 'inside', [
        h3([.text(texts.camerasInBox(cameras.length))]),
        if (cameras.where((camera) => camera.enabled).length > 1) p(classes: 'muted', [.text(texts.visitorsCanSwitch)]),
        for (final camera in cameras)
          if (form is _CameraForm && form.camera?.id == camera.id)
            _cameraForm(box.id!, camera)
          else
            _camera(box, camera),
        if (form is _CameraForm && form.camera == null && form.birdhouseId == box.id)
          _cameraForm(box.id!, null)
        else ...[
          if (cameras.isEmpty) p(classes: 'muted', [.text(texts.noCameraYet)]),
          if (form == null)
            button(
              classes: cameras.isEmpty ? '' : 'plain',
              attributes: {'aria-label': texts.addCameraTo(box.name)},
              onClick: () => _open(_CameraForm(box.id!, null)),
              [.text(cameras.isEmpty ? texts.addCamera : texts.addAnotherCamera)],
            ),
        ],
      ]),
    ]);
  }

  Component _camera(Birdhouse box, AdminCamera camera) {
    final texts = context.texts;
    final (state, text) = switch (camera) {
      AdminCamera(enabled: false) => ('paused', texts.cameraPaused),
      AdminCamera(online: true, :final soundEnabled, :final motionEnabled, :final motionNow, :final motionLimit) => (
        'on',
        texts.cameraSends(
          sound: soundEnabled,
          moving: motionEnabled ? motionNow != null && motionNow >= motionLimit : null,
        ),
      ),
      AdminCamera(:final lastSeenAt?) => ('off', texts.cameraOffline(texts.when(lastSeenAt))),
      _ => ('off', texts.cameraNoVideoYet),
    };
    return div(key: ValueKey('row ${camera.id}'), classes: 'row camera', [
      div([
        strong([.text(camera.name)]),
        p(classes: 'muted status $state', [.text(text)]),
      ]),
      if (_form == null) _editButton(texts.editCamera, camera.name, _CameraForm(box.id!, camera)),
    ]);
  }

  Component _editButton(String text, String name, _Form form) => button(
    classes: 'plain',
    attributes: {'aria-label': '$text $name'},
    onClick: () => _open(form),
    [.text(text)],
  );
}
