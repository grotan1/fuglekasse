import 'dart:async';

import 'package:fuglekasse_client/fuglekasse_client.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_router/jaspr_router.dart';
import 'package:universal_web/web.dart' as web;

import '../api.dart';
import '../components/birdhouse_form.dart';
import '../components/camera_form.dart';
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
        _error = null;
      });
    } on ServerpodClientUnauthorized {
      await _signOut();
    } on ServerpodClientForbidden {
      if (mounted) setState(() => _error = 'This account is not an admin.');
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not reach the server.');
    }
  }

  Future<void> _signOut() async {
    await api.auth.signOutDevice();
    if (mounted) context.replace('/login');
  }

  void _open(_Form? form) => setState(() => _form = form);

  Future<void> _onSaved() async {
    _open(null);
    await _load();
  }

  Future<void> _remove(String question, Future<void> Function() remove) async {
    if (!web.window.confirm(question)) return;
    try {
      await remove();
    } catch (_) {
      if (mounted) setState(() => _error = 'It was not removed. Try again.');
      return;
    }
    await _onSaved();
  }

  @override
  Component build(BuildContext context) {
    final overview = _overview;
    return .fragment([
      div(classes: 'row', [
        h1([.text('Admin')]),
        button(classes: 'plain', onClick: _signOut, [.text('Sign out')]),
      ]),
      if (_error case final error?) p(classes: 'error', attributes: {'role': 'alert'}, [.text(error)]),
      if (overview != null) ...[
        if (!overview.videoServerOnline)
          p(
            classes: 'error',
            attributes: {'role': 'alert'},
            [
              .text('The video server does not answer, so no camera can be online.'),
            ],
          ),
        for (final box in overview.boxes) _box(box),
        if (_form case _BoxForm(box: null))
          _boxForm(null)
        else
          button(onClick: () => _open(_BoxForm(null)), [.text('Add box')]),
      ] else if (_error == null)
        p(classes: 'message', [.text('Loading…')]),
    ]);
  }

  Component _boxForm(Birdhouse? box) => BirdhouseForm(
    key: ValueKey('box ${box?.id}'),
    box: box,
    onSaved: _onSaved,
    onCancel: () => _open(null),
  );

  Component _cameraForm(int birdhouseId, AdminCamera? camera) => CameraForm(
    key: ValueKey('camera $birdhouseId ${camera?.id}'),
    birdhouseId: birdhouseId,
    camera: camera,
    onSaved: _onSaved,
    onCancel: () => _open(null),
  );

  Component _box(AdminBirdhouse item) {
    final box = item.birdhouse;
    final form = _form;
    if (form is _BoxForm && form.box?.id == box.id) return _boxForm(box);

    final isPublic = box.visibility == BirdhouseVisibility.public;
    return section(key: ValueKey(box.id), classes: 'panel', [
      div(classes: 'row', [
        div([
          h2([.text(box.name)]),
          p(classes: 'muted', [
            .text(isPublic ? 'Public · ' : 'Private, only shown here · '),
            if (isPublic) Link(to: '/box/${box.slug}', child: .text('/box/${box.slug}')) else .text('/box/${box.slug}'),
          ]),
        ]),
        div(classes: 'choices', [
          button(
            classes: 'plain',
            attributes: {'aria-label': 'Edit ${box.name}'},
            onClick: () => _open(_BoxForm(box)),
            [.text('Edit')],
          ),
          button(
            classes: 'plain',
            attributes: {'aria-label': 'Remove ${box.name}'},
            onClick: () => _remove(
              'Remove "${box.name}" with its cameras and all its pictures? This cannot be undone.',
              () => api.admin.deleteBirdhouse(box.id!),
            ),
            [.text('Remove')],
          ),
        ]),
      ]),
      for (final camera in item.cameras)
        if (form is _CameraForm && form.camera?.id == camera.id) _cameraForm(box.id!, camera) else _camera(box, camera),
      if (form is _CameraForm && form.camera == null && form.birdhouseId == box.id)
        _cameraForm(box.id!, null)
      else
        button(classes: 'plain', onClick: () => _open(_CameraForm(box.id!, null)), [.text('Add camera')]),
    ]);
  }

  Component _camera(Birdhouse box, AdminCamera camera) {
    final status = !camera.enabled
        ? 'Paused'
        : camera.online
        ? 'Online'
        : switch (camera.lastSeenAt) {
            final time? => 'Offline, last seen ${formatTime(time)}',
            null => 'No video yet',
          };
    return div(key: ValueKey('row ${camera.id}'), classes: 'row camera', [
      div([
        strong([.text(camera.name)]),
        p(classes: camera.online ? 'online' : 'muted', [.text(status)]),
        if (camera.enabled)
          p(classes: 'muted', [
            .text(switch (camera) {
              AdminCamera(motionEnabled: false) => 'Does not look for movement',
              AdminCamera(:final motionNow?, :final motionPeak?) =>
                'Movement ${formatPercent(motionNow)}, most in the last minute ${formatPercent(motionPeak)}, '
                    'limit ${formatPercent(camera.motionLimit)}',
              _ => 'Not looking for movement yet',
            }),
          ]),
        p(classes: 'muted address', [.text(camera.sourceUrl)]),
      ]),
      div(classes: 'choices', [
        button(
          classes: 'plain',
          attributes: {'aria-label': 'Edit ${camera.name}'},
          onClick: () => _open(_CameraForm(box.id!, camera)),
          [.text('Edit')],
        ),
        button(
          classes: 'plain',
          attributes: {'aria-label': 'Remove ${camera.name}'},
          onClick: () => _remove(
            'Remove the camera "${camera.name}" and all its pictures? This cannot be undone.',
            () => api.admin.deleteCamera(camera.id),
          ),
          [.text('Remove')],
        ),
      ]),
    ]);
  }
}
