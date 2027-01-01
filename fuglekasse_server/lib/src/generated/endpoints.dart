/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:fuglekasse_server/src/generated/admin/camera_input.dart'
    as _i9xnmasx;
import 'package:fuglekasse_server/src/generated/birdhouses/birdhouse.dart'
    as _icducql2;
import 'package:fuglekasse_server/src/generated/diary/diary_kind.dart'
    as _iagge22g;
import 'package:fuglekasse_server/src/generated/settings/app_settings.dart'
    as _i5db4p5h;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _iais;
import '../accounts/account_endpoint.dart' as _izzfgwyn;
import '../accounts/jwt_refresh_endpoint.dart' as _i2qz6iii;
import '../admin/admin_endpoint.dart' as _ido5l6pj;
import '../birdhouses/birdhouse_endpoint.dart' as _ium34570;
import '../birdhouses/stream_endpoint.dart' as _iakmr8vo;
import '../clips/clip_endpoint.dart' as _iobxpk09;
import '../diary/diary_endpoint.dart' as _izynjeez;
import '../history/history_endpoint.dart' as _iqb2o93i;
import '../pictures/snapshot_endpoint.dart' as _ihxaiis9;

class Endpoints extends _is.EndpointDispatch {
  @override
  void initializeEndpoints(_is.Server server) {
    initializeOwnEndpoints(server);
    modules['serverpod_auth_idp'] = _iais.Endpoints()
      ..initializeOwnEndpoints(server);
    modules['serverpod_auth_core'] = _iacs.Endpoints()
      ..initializeOwnEndpoints(server);
  }

  @override
  void initializeOwnEndpoints(_is.Server server) {
    var endpoints = <String, _is.Endpoint>{
      'account': _izzfgwyn.AccountEndpoint()
        ..initialize(
          server,
          'account',
          null,
        ),
      'jwtRefresh': _i2qz6iii.JwtRefreshEndpoint()
        ..initialize(
          server,
          'jwtRefresh',
          null,
        ),
      'admin': _ido5l6pj.AdminEndpoint()
        ..initialize(
          server,
          'admin',
          null,
        ),
      'birdhouse': _ium34570.BirdhouseEndpoint()
        ..initialize(
          server,
          'birdhouse',
          null,
        ),
      'stream': _iakmr8vo.StreamEndpoint()
        ..initialize(
          server,
          'stream',
          null,
        ),
      'clip': _iobxpk09.ClipEndpoint()
        ..initialize(
          server,
          'clip',
          null,
        ),
      'diary': _izynjeez.DiaryEndpoint()
        ..initialize(
          server,
          'diary',
          null,
        ),
      'history': _iqb2o93i.HistoryEndpoint()
        ..initialize(
          server,
          'history',
          null,
        ),
      'snapshot': _ihxaiis9.SnapshotEndpoint()
        ..initialize(
          server,
          'snapshot',
          null,
        ),
    };
    connectors['account'] = _is.EndpointConnector(
      name: 'account',
      endpoint: endpoints['account']!,
      methodConnectors: {
        'signIn': _is.MethodConnector(
          name: 'signIn',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'password': _is.ParameterDescription(
              name: 'password',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['account'] as _izzfgwyn.AccountEndpoint).signIn(
                    session,
                    email: params['email'],
                    password: params['password'],
                  ),
        ),
      },
    );
    connectors['jwtRefresh'] = _is.EndpointConnector(
      name: 'jwtRefresh',
      endpoint: endpoints['jwtRefresh']!,
      methodConnectors: {
        'refreshAccessToken': _is.MethodConnector(
          name: 'refreshAccessToken',
          params: {
            'refreshToken': _is.ParameterDescription(
              name: 'refreshToken',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['jwtRefresh'] as _i2qz6iii.JwtRefreshEndpoint)
                      .refreshAccessToken(
                        session,
                        refreshToken: params['refreshToken'],
                      ),
        ),
      },
    );
    connectors['admin'] = _is.EndpointConnector(
      name: 'admin',
      endpoint: endpoints['admin']!,
      methodConnectors: {
        'overview': _is.MethodConnector(
          name: 'overview',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['admin'] as _ido5l6pj.AdminEndpoint)
                  .overview(session),
        ),
        'saveBirdhouse': _is.MethodConnector(
          name: 'saveBirdhouse',
          params: {
            'birdhouse': _is.ParameterDescription(
              name: 'birdhouse',
              type: _is.getType<_icducql2.Birdhouse>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['admin'] as _ido5l6pj.AdminEndpoint).saveBirdhouse(
                    session,
                    params['birdhouse'],
                  ),
        ),
        'deleteBirdhouse': _is.MethodConnector(
          name: 'deleteBirdhouse',
          params: {
            'id': _is.ParameterDescription(
              name: 'id',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['admin'] as _ido5l6pj.AdminEndpoint)
                  .deleteBirdhouse(
                    session,
                    params['id'],
                  ),
        ),
        'saveCamera': _is.MethodConnector(
          name: 'saveCamera',
          params: {
            'input': _is.ParameterDescription(
              name: 'input',
              type: _is.getType<_i9xnmasx.CameraInput>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['admin'] as _ido5l6pj.AdminEndpoint).saveCamera(
                    session,
                    params['input'],
                  ),
        ),
        'deleteCamera': _is.MethodConnector(
          name: 'deleteCamera',
          params: {
            'id': _is.ParameterDescription(
              name: 'id',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['admin'] as _ido5l6pj.AdminEndpoint).deleteCamera(
                    session,
                    params['id'],
                  ),
        ),
        'deletePicture': _is.MethodConnector(
          name: 'deletePicture',
          params: {
            'key': _is.ParameterDescription(
              name: 'key',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['admin'] as _ido5l6pj.AdminEndpoint).deletePicture(
                    session,
                    params['key'],
                  ),
        ),
        'deleteClip': _is.MethodConnector(
          name: 'deleteClip',
          params: {
            'key': _is.ParameterDescription(
              name: 'key',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['admin'] as _ido5l6pj.AdminEndpoint).deleteClip(
                    session,
                    params['key'],
                  ),
        ),
        'addToDiary': _is.MethodConnector(
          name: 'addToDiary',
          params: {
            'key': _is.ParameterDescription(
              name: 'key',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'kind': _is.ParameterDescription(
              name: 'kind',
              type: _is.getType<_iagge22g.DiaryKind>(),
              nullable: false,
            ),
            'note': _is.ParameterDescription(
              name: 'note',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['admin'] as _ido5l6pj.AdminEndpoint).addToDiary(
                    session,
                    params['key'],
                    params['kind'],
                    params['note'],
                  ),
        ),
        'changeDiary': _is.MethodConnector(
          name: 'changeDiary',
          params: {
            'id': _is.ParameterDescription(
              name: 'id',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'kind': _is.ParameterDescription(
              name: 'kind',
              type: _is.getType<_iagge22g.DiaryKind>(),
              nullable: false,
            ),
            'note': _is.ParameterDescription(
              name: 'note',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['admin'] as _ido5l6pj.AdminEndpoint).changeDiary(
                    session,
                    params['id'],
                    params['kind'],
                    params['note'],
                  ),
        ),
        'removeFromDiary': _is.MethodConnector(
          name: 'removeFromDiary',
          params: {
            'id': _is.ParameterDescription(
              name: 'id',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['admin'] as _ido5l6pj.AdminEndpoint)
                  .removeFromDiary(
                    session,
                    params['id'],
                  ),
        ),
        'testCamera': _is.MethodConnector(
          name: 'testCamera',
          params: {
            'input': _is.ParameterDescription(
              name: 'input',
              type: _is.getType<_i9xnmasx.CameraInput>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['admin'] as _ido5l6pj.AdminEndpoint).testCamera(
                    session,
                    params['input'],
                  ),
        ),
        'findStreams': _is.MethodConnector(
          name: 'findStreams',
          params: {
            'input': _is.ParameterDescription(
              name: 'input',
              type: _is.getType<_i9xnmasx.CameraInput>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['admin'] as _ido5l6pj.AdminEndpoint).findStreams(
                    session,
                    params['input'],
                  ),
        ),
        'changePassword': _is.MethodConnector(
          name: 'changePassword',
          params: {
            'current': _is.ParameterDescription(
              name: 'current',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'changed': _is.ParameterDescription(
              name: 'changed',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['admin'] as _ido5l6pj.AdminEndpoint)
                  .changePassword(
                    session,
                    current: params['current'],
                    changed: params['changed'],
                  ),
        ),
        'settings': _is.MethodConnector(
          name: 'settings',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['admin'] as _ido5l6pj.AdminEndpoint)
                  .settings(session),
        ),
        'changeSettings': _is.MethodConnector(
          name: 'changeSettings',
          params: {
            'changed': _is.ParameterDescription(
              name: 'changed',
              type: _is.getType<_i5db4p5h.AppSettings>(),
              nullable: false,
            ),
            'smtpPassword': _is.ParameterDescription(
              name: 'smtpPassword',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['admin'] as _ido5l6pj.AdminEndpoint)
                  .changeSettings(
                    session,
                    params['changed'],
                    smtpPassword: params['smtpPassword'],
                  ),
        ),
        'testAlert': _is.MethodConnector(
          name: 'testAlert',
          params: {
            'changed': _is.ParameterDescription(
              name: 'changed',
              type: _is.getType<_i5db4p5h.AppSettings>(),
              nullable: false,
            ),
            'smtpPassword': _is.ParameterDescription(
              name: 'smtpPassword',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['admin'] as _ido5l6pj.AdminEndpoint).testAlert(
                    session,
                    params['changed'],
                    smtpPassword: params['smtpPassword'],
                  ),
        ),
      },
    );
    connectors['birdhouse'] = _is.EndpointConnector(
      name: 'birdhouse',
      endpoint: endpoints['birdhouse']!,
      methodConnectors: {
        'list': _is.MethodConnector(
          name: 'list',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['birdhouse'] as _ium34570.BirdhouseEndpoint)
                  .list(session),
        ),
        'getBySlug': _is.MethodConnector(
          name: 'getBySlug',
          params: {
            'slug': _is.ParameterDescription(
              name: 'slug',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['birdhouse'] as _ium34570.BirdhouseEndpoint)
                  .getBySlug(
                    session,
                    params['slug'],
                  ),
        ),
      },
    );
    connectors['stream'] = _is.EndpointConnector(
      name: 'stream',
      endpoint: endpoints['stream']!,
      methodConnectors: {
        'open': _is.MethodConnector(
          name: 'open',
          params: {
            'slug': _is.ParameterDescription(
              name: 'slug',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'cameraId': _is.ParameterDescription(
              name: 'cameraId',
              type: _is.getType<int?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['stream'] as _iakmr8vo.StreamEndpoint).open(
                session,
                params['slug'],
                cameraId: params['cameraId'],
              ),
        ),
        'watchStatus': _is.MethodStreamConnector(
          name: 'watchStatus',
          params: {
            'slug': _is.ParameterDescription(
              name: 'slug',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          streamParams: {},
          returnType: _is.MethodStreamReturnType.streamType,
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
                Map<String, Stream> streamParams,
              ) =>
                  (endpoints['stream'] as _iakmr8vo.StreamEndpoint).watchStatus(
                    session,
                    params['slug'],
                  ),
        ),
      },
    );
    connectors['clip'] = _is.EndpointConnector(
      name: 'clip',
      endpoint: endpoints['clip']!,
      methodConnectors: {
        'list': _is.MethodConnector(
          name: 'list',
          params: {
            'slug': _is.ParameterDescription(
              name: 'slug',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'limit': _is.ParameterDescription(
              name: 'limit',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'before': _is.ParameterDescription(
              name: 'before',
              type: _is.getType<DateTime?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['clip'] as _iobxpk09.ClipEndpoint).list(
                session,
                params['slug'],
                limit: params['limit'],
                before: params['before'],
              ),
        ),
      },
    );
    connectors['diary'] = _is.EndpointConnector(
      name: 'diary',
      endpoint: endpoints['diary']!,
      methodConnectors: {
        'list': _is.MethodConnector(
          name: 'list',
          params: {
            'slug': _is.ParameterDescription(
              name: 'slug',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['diary'] as _izynjeez.DiaryEndpoint).list(
                session,
                params['slug'],
              ),
        ),
      },
    );
    connectors['history'] = _is.EndpointConnector(
      name: 'history',
      endpoint: endpoints['history']!,
      methodConnectors: {
        'day': _is.MethodConnector(
          name: 'day',
          params: {
            'slug': _is.ParameterDescription(
              name: 'slug',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'from': _is.ParameterDescription(
              name: 'from',
              type: _is.getType<DateTime>(),
              nullable: false,
            ),
            'to': _is.ParameterDescription(
              name: 'to',
              type: _is.getType<DateTime>(),
              nullable: false,
            ),
            'cameraId': _is.ParameterDescription(
              name: 'cameraId',
              type: _is.getType<int?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['history'] as _iqb2o93i.HistoryEndpoint).day(
                    session,
                    params['slug'],
                    from: params['from'],
                    to: params['to'],
                    cameraId: params['cameraId'],
                  ),
        ),
      },
    );
    connectors['snapshot'] = _is.EndpointConnector(
      name: 'snapshot',
      endpoint: endpoints['snapshot']!,
      methodConnectors: {
        'list': _is.MethodConnector(
          name: 'list',
          params: {
            'slug': _is.ParameterDescription(
              name: 'slug',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'limit': _is.ParameterDescription(
              name: 'limit',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'onlyMotion': _is.ParameterDescription(
              name: 'onlyMotion',
              type: _is.getType<bool>(),
              nullable: false,
            ),
            'cameraId': _is.ParameterDescription(
              name: 'cameraId',
              type: _is.getType<int?>(),
              nullable: true,
            ),
            'within': _is.ParameterDescription(
              name: 'within',
              type: _is.getType<Duration?>(),
              nullable: true,
            ),
            'before': _is.ParameterDescription(
              name: 'before',
              type: _is.getType<DateTime?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['snapshot'] as _ihxaiis9.SnapshotEndpoint).list(
                    session,
                    params['slug'],
                    limit: params['limit'],
                    onlyMotion: params['onlyMotion'],
                    cameraId: params['cameraId'],
                    within: params['within'],
                    before: params['before'],
                  ),
        ),
      },
    );
  }
}
