/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:fuglekasse_server/src/generated/birdhouses/birdhouse_summary.dart'
    as _ii4iwve2;
import 'package:fuglekasse_server/src/generated/diary/diary_note.dart'
    as _i3z7nlg9;
import 'package:fuglekasse_server/src/generated/pictures/picture.dart'
    as _i2yryuc8;
import 'package:serverpod/protocol.dart' as _isp;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _iais;
import 'accounts/admin_login.dart' as _ixxtbqqv;
import 'admin/admin_birdhouse.dart' as _i7y7j1e9;
import 'admin/admin_camera.dart' as _iftjah0s;
import 'admin/admin_overview.dart' as _ihz32ruq;
import 'admin/camera_input.dart' as _iqib83da;
import 'admin/camera_problem.dart' as _i7kcksqi;
import 'admin/camera_stream.dart' as _ig6ojfbn;
import 'admin/camera_streams_result.dart' as _iwjy9hjv;
import 'admin/camera_test_result.dart' as _ideyg80i;
import 'admin/input_problem.dart' as _iqf5ny9x;
import 'admin/invalid_input_exception.dart' as _igltg4pm;
import 'alerts/alert_language.dart' as _ike08539;
import 'alerts/alert_problem.dart' as _itc9fq5j;
import 'alerts/mail_security.dart' as _i7hcauoa;
import 'alerts/open_alert.dart' as _ift6we1e;
import 'birdhouses/birdhouse.dart' as _icncvgiz;
import 'birdhouses/birdhouse_summary.dart' as _igf6ed61;
import 'birdhouses/birdhouse_visibility.dart' as _ie6poxz0;
import 'birdhouses/box_status.dart' as _i6t77kub;
import 'birdhouses/camera.dart' as _i34dlj7l;
import 'birdhouses/camera_status.dart' as _iuf4f60h;
import 'birdhouses/film_interval.dart' as _i68vsmtl;
import 'birdhouses/stream_info.dart' as _icq6bnw1;
import 'clips/clip.dart' as _ifpu6qhw;
import 'diary/diary_entry.dart' as _i66aqed4;
import 'diary/diary_kind.dart' as _irga6p7h;
import 'diary/diary_note.dart' as _im6e6sou;
import 'history/day_camera.dart' as _i96lb0h9;
import 'history/day_history.dart' as _ih0p9zye;
import 'history/time_lapse_frame.dart' as _i8k4mqoe;
import 'motion/detector_video.dart' as _ihpbzyex;
import 'motion/motion_event.dart' as _ie9vew0d;
import 'pictures/picture.dart' as _i2pmd1zt;
import 'pictures/snapshot.dart' as _ijphdlwj;
import 'settings/app_settings.dart' as _i55k27ja;
import 'settings/settings_overview.dart' as _ibq0t6a2;
export 'accounts/admin_login.dart';
export 'admin/admin_birdhouse.dart';
export 'admin/admin_camera.dart';
export 'admin/admin_overview.dart';
export 'admin/camera_input.dart';
export 'admin/camera_problem.dart';
export 'admin/camera_stream.dart';
export 'admin/camera_streams_result.dart';
export 'admin/camera_test_result.dart';
export 'admin/input_problem.dart';
export 'admin/invalid_input_exception.dart';
export 'alerts/alert_language.dart';
export 'alerts/alert_problem.dart';
export 'alerts/mail_security.dart';
export 'alerts/open_alert.dart';
export 'birdhouses/birdhouse.dart';
export 'birdhouses/birdhouse_summary.dart';
export 'birdhouses/birdhouse_visibility.dart';
export 'birdhouses/box_status.dart';
export 'birdhouses/camera.dart';
export 'birdhouses/camera_status.dart';
export 'birdhouses/film_interval.dart';
export 'birdhouses/stream_info.dart';
export 'clips/clip.dart';
export 'diary/diary_entry.dart';
export 'diary/diary_kind.dart';
export 'diary/diary_note.dart';
export 'history/day_camera.dart';
export 'history/day_history.dart';
export 'history/time_lapse_frame.dart';
export 'motion/detector_video.dart';
export 'motion/motion_event.dart';
export 'pictures/picture.dart';
export 'pictures/snapshot.dart';
export 'settings/app_settings.dart';
export 'settings/settings_overview.dart';

class Protocol extends _is.DatabaseSerializationManager
    implements _is.DatabaseProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _is.ProtocolDeserialization get deserializationMetadata =>
      _is.ProtocolDeserialization.cached(
        this,
        types: const [
          _is.getType<_ixxtbqqv.AdminLogin>,
          _is.getType<_i7y7j1e9.AdminBirdhouse>,
          _is.getType<_iftjah0s.AdminCamera>,
          _is.getType<_ihz32ruq.AdminOverview>,
          _is.getType<_iqib83da.CameraInput>,
          _is.getType<_i7kcksqi.CameraProblem>,
          _is.getType<_ig6ojfbn.CameraStream>,
          _is.getType<_iwjy9hjv.CameraStreamsResult>,
          _is.getType<_ideyg80i.CameraTestResult>,
          _is.getType<_iqf5ny9x.InputProblem>,
          _is.getType<_igltg4pm.InvalidInputException>,
          _is.getType<_ike08539.AlertLanguage>,
          _is.getType<_itc9fq5j.AlertProblem>,
          _is.getType<_i7hcauoa.MailSecurity>,
          _is.getType<_ift6we1e.OpenAlert>,
          _is.getType<_icncvgiz.Birdhouse>,
          _is.getType<_igf6ed61.BirdhouseSummary>,
          _is.getType<_ie6poxz0.BirdhouseVisibility>,
          _is.getType<_i6t77kub.BoxStatus>,
          _is.getType<_i34dlj7l.Camera>,
          _is.getType<_iuf4f60h.CameraStatus>,
          _is.getType<_i68vsmtl.FilmInterval>,
          _is.getType<_icq6bnw1.StreamInfo>,
          _is.getType<_ifpu6qhw.Clip>,
          _is.getType<_i66aqed4.DiaryEntry>,
          _is.getType<_irga6p7h.DiaryKind>,
          _is.getType<_im6e6sou.DiaryNote>,
          _is.getType<_i96lb0h9.DayCamera>,
          _is.getType<_ih0p9zye.DayHistory>,
          _is.getType<_i8k4mqoe.TimeLapseFrame>,
          _is.getType<_ihpbzyex.DetectorVideo>,
          _is.getType<_ie9vew0d.MotionEvent>,
          _is.getType<_i2pmd1zt.Picture>,
          _is.getType<_ijphdlwj.Snapshot>,
          _is.getType<_i55k27ja.AppSettings>,
          _is.getType<_ibq0t6a2.SettingsOverview>,
          _is.getType<_ixxtbqqv.AdminLogin?>,
          _is.getType<_i7y7j1e9.AdminBirdhouse?>,
          _is.getType<_iftjah0s.AdminCamera?>,
          _is.getType<_ihz32ruq.AdminOverview?>,
          _is.getType<_iqib83da.CameraInput?>,
          _is.getType<_i7kcksqi.CameraProblem?>,
          _is.getType<_ig6ojfbn.CameraStream?>,
          _is.getType<_iwjy9hjv.CameraStreamsResult?>,
          _is.getType<_ideyg80i.CameraTestResult?>,
          _is.getType<_iqf5ny9x.InputProblem?>,
          _is.getType<_igltg4pm.InvalidInputException?>,
          _is.getType<_ike08539.AlertLanguage?>,
          _is.getType<_itc9fq5j.AlertProblem?>,
          _is.getType<_i7hcauoa.MailSecurity?>,
          _is.getType<_ift6we1e.OpenAlert?>,
          _is.getType<_icncvgiz.Birdhouse?>,
          _is.getType<_igf6ed61.BirdhouseSummary?>,
          _is.getType<_ie6poxz0.BirdhouseVisibility?>,
          _is.getType<_i6t77kub.BoxStatus?>,
          _is.getType<_i34dlj7l.Camera?>,
          _is.getType<_iuf4f60h.CameraStatus?>,
          _is.getType<_i68vsmtl.FilmInterval?>,
          _is.getType<_icq6bnw1.StreamInfo?>,
          _is.getType<_ifpu6qhw.Clip?>,
          _is.getType<_i66aqed4.DiaryEntry?>,
          _is.getType<_irga6p7h.DiaryKind?>,
          _is.getType<_im6e6sou.DiaryNote?>,
          _is.getType<_i96lb0h9.DayCamera?>,
          _is.getType<_ih0p9zye.DayHistory?>,
          _is.getType<_i8k4mqoe.TimeLapseFrame?>,
          _is.getType<_ihpbzyex.DetectorVideo?>,
          _is.getType<_ie9vew0d.MotionEvent?>,
          _is.getType<_i2pmd1zt.Picture?>,
          _is.getType<_ijphdlwj.Snapshot?>,
          _is.getType<_i55k27ja.AppSettings?>,
          _is.getType<_ibq0t6a2.SettingsOverview?>,
          _is.getType<List<_iftjah0s.AdminCamera>>,
          _is.getType<List<_i7y7j1e9.AdminBirdhouse>>,
          _is.getType<List<_ig6ojfbn.CameraStream>>,
          _is.getType<List<_iuf4f60h.CameraStatus>>,
          _is.getType<List<_i96lb0h9.DayCamera>>,
          _is.getType<List<int?>>,
          _is.getType<List<_i8k4mqoe.TimeLapseFrame>>,
          _is.getType<List<_ii4iwve2.BirdhouseSummary>>,
          _is.getType<List<_i2yryuc8.Picture>>,
          _is.getType<List<_i3z7nlg9.DiaryNote>>,
        ],
        modules: const [
          _iais.Protocol.new,
          _iacs.Protocol.new,
          _isp.Protocol.new,
        ],
        classNames: const [
          'AdminLogin',
          'AdminBirdhouse',
          'AdminCamera',
          'AdminOverview',
          'CameraInput',
          'CameraProblem',
          'CameraStream',
          'CameraStreamsResult',
          'CameraTestResult',
          'InputProblem',
          'InvalidInputException',
          'AlertLanguage',
          'AlertProblem',
          'MailSecurity',
          'OpenAlert',
          'Birdhouse',
          'BirdhouseSummary',
          'BirdhouseVisibility',
          'BoxStatus',
          'Camera',
          'CameraStatus',
          'FilmInterval',
          'StreamInfo',
          'Clip',
          'DiaryEntry',
          'DiaryKind',
          'DiaryNote',
          'DayCamera',
          'DayHistory',
          'TimeLapseFrame',
          'DetectorVideo',
          'MotionEvent',
          'Picture',
          'Snapshot',
          'AppSettings',
          'SettingsOverview',
        ],
      );

  static List<_isp.TableDefinition> get targetTableDefinitions => [
    ..._ownTableDefinitions,
    ..._iais.Protocol().getOwnTableDefinitions(),
    ..._iacs.Protocol().getOwnTableDefinitions(),
    ..._isp.Protocol.targetTableDefinitions,
  ];

  static List<_isp.TableDefinition> get _ownTableDefinitions => [
    _isp.TableDefinition(
      name: 'admin_login',
      dartName: 'AdminLogin',
      schema: 'public',
      module: 'fuglekasse',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'email',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'passwordHash',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
      ],
      foreignKeys: [],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'app_settings',
      dartName: 'AppSettings',
      schema: 'public',
      module: 'fuglekasse',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'pictureFolder',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'alertEmail',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'alertSender',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'smtpHost',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'smtpPort',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '587',
        ),
        _isp.ColumnDefinition(
          name: 'smtpSecurity',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:MailSecurity',
          columnDefault: '\'startTls\'',
        ),
        _isp.ColumnDefinition(
          name: 'smtpUsername',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'smtpPassword',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'alertLanguage',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:AlertLanguage',
          columnDefault: '\'en\'',
        ),
        _isp.ColumnDefinition(
          name: 'diskAlertGigabytes',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '5',
        ),
        _isp.ColumnDefinition(
          name: 'movingPicturesFrom',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
      ],
      foreignKeys: [],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'birdhouse',
      dartName: 'Birdhouse',
      schema: 'public',
      module: 'fuglekasse',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'slug',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'description',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'visibility',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:BirdhouseVisibility',
          columnDefault: '\'private\'',
        ),
        _isp.ColumnDefinition(
          name: 'showDayByDay',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'true',
        ),
        _isp.ColumnDefinition(
          name: 'filmInterval',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:FilmInterval',
          columnDefault: '\'every5Minutes\'',
        ),
        _isp.ColumnDefinition(
          name: 'pictureIntervalMinutes',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '5',
        ),
        _isp.ColumnDefinition(
          name: 'motionPictures',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'true',
        ),
        _isp.ColumnDefinition(
          name: 'motionPictureSeconds',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '60',
        ),
        _isp.ColumnDefinition(
          name: 'keepAllDays',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '14',
        ),
        _isp.ColumnDefinition(
          name: 'keepHourlyDays',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'recordClips',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'clipSeconds',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '20',
        ),
        _isp.ColumnDefinition(
          name: 'clipPauseMinutes',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '5',
        ),
        _isp.ColumnDefinition(
          name: 'keepClipsDays',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '14',
        ),
        _isp.ColumnDefinition(
          name: 'area',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'birdhouse_slug_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'slug',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'camera',
      dartName: 'Camera',
      schema: 'public',
      module: 'fuglekasse',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'birdhouseId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'enabled',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'true',
        ),
        _isp.ColumnDefinition(
          name: 'streamPath',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'sourceUrl',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'smallSourceUrl',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'sourceUsername',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'sourcePassword',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'soundEnabled',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'online',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'lastSeenAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'motionEnabled',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'true',
        ),
        _isp.ColumnDefinition(
          name: 'motionLimit',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
          columnDefault: '0.5',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'camera_fk_0',
          columns: ['birdhouseId'],
          referenceTable: 'birdhouse',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'camera_stream_path_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'streamPath',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'camera_birdhouse_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'birdhouseId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'clip',
      dartName: 'Clip',
      schema: 'public',
      module: 'fuglekasse',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'cameraId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'startedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'seconds',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'fileKey',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'clip_fk_0',
          columns: ['cameraId'],
          referenceTable: 'camera',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'clip_camera_started_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'cameraId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'startedAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'clip_file_key_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'fileKey',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'diary_entry',
      dartName: 'DiaryEntry',
      schema: 'public',
      module: 'fuglekasse',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'birdhouseId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'kind',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:DiaryKind',
        ),
        _isp.ColumnDefinition(
          name: 'happenedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'note',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'snapshotId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'clipId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'diary_entry_fk_0',
          columns: ['birdhouseId'],
          referenceTable: 'birdhouse',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'diary_entry_fk_1',
          columns: ['snapshotId'],
          referenceTable: 'snapshot',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.setNull,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'diary_entry_fk_2',
          columns: ['clipId'],
          referenceTable: 'clip',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.setNull,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'diary_entry_birdhouse_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'birdhouseId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'happenedAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'diary_entry_snapshot_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'snapshotId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'diary_entry_clip_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'clipId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'motion_event',
      dartName: 'MotionEvent',
      schema: 'public',
      module: 'fuglekasse',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'cameraId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'startedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'endedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'peakChange',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'motion_event_fk_0',
          columns: ['cameraId'],
          referenceTable: 'camera',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'motion_event_camera_started_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'cameraId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'startedAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'open_alert',
      dartName: 'OpenAlert',
      schema: 'public',
      module: 'fuglekasse',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'cameraId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'open_alert_fk_0',
          columns: ['cameraId'],
          referenceTable: 'camera',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'snapshot',
      dartName: 'Snapshot',
      schema: 'public',
      module: 'fuglekasse',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'cameraId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'takenAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'fileKey',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'motionEventId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'snapshot_fk_0',
          columns: ['cameraId'],
          referenceTable: 'camera',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'snapshot_fk_1',
          columns: ['motionEventId'],
          referenceTable: 'motion_event',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.setNull,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'snapshot_camera_taken_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'cameraId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'takenAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'snapshot_file_key_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'fileKey',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
  ];

  static String? getClassNameFromObjectJson(dynamic data) =>
      _is.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _is.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _is.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _ixxtbqqv.AdminLogin) {
      return _ixxtbqqv.AdminLogin.fromJson(data) as T;
    }
    if (t == _i7y7j1e9.AdminBirdhouse) {
      return _i7y7j1e9.AdminBirdhouse.fromJson(data) as T;
    }
    if (t == _iftjah0s.AdminCamera) {
      return _iftjah0s.AdminCamera.fromJson(data) as T;
    }
    if (t == _ihz32ruq.AdminOverview) {
      return _ihz32ruq.AdminOverview.fromJson(data) as T;
    }
    if (t == _iqib83da.CameraInput) {
      return _iqib83da.CameraInput.fromJson(data) as T;
    }
    if (t == _i7kcksqi.CameraProblem) {
      return _i7kcksqi.CameraProblem.fromJson(data) as T;
    }
    if (t == _ig6ojfbn.CameraStream) {
      return _ig6ojfbn.CameraStream.fromJson(data) as T;
    }
    if (t == _iwjy9hjv.CameraStreamsResult) {
      return _iwjy9hjv.CameraStreamsResult.fromJson(data) as T;
    }
    if (t == _ideyg80i.CameraTestResult) {
      return _ideyg80i.CameraTestResult.fromJson(data) as T;
    }
    if (t == _iqf5ny9x.InputProblem) {
      return _iqf5ny9x.InputProblem.fromJson(data) as T;
    }
    if (t == _igltg4pm.InvalidInputException) {
      return _igltg4pm.InvalidInputException.fromJson(data) as T;
    }
    if (t == _ike08539.AlertLanguage) {
      return _ike08539.AlertLanguage.fromJson(data) as T;
    }
    if (t == _itc9fq5j.AlertProblem) {
      return _itc9fq5j.AlertProblem.fromJson(data) as T;
    }
    if (t == _i7hcauoa.MailSecurity) {
      return _i7hcauoa.MailSecurity.fromJson(data) as T;
    }
    if (t == _ift6we1e.OpenAlert) {
      return _ift6we1e.OpenAlert.fromJson(data) as T;
    }
    if (t == _icncvgiz.Birdhouse) {
      return _icncvgiz.Birdhouse.fromJson(data) as T;
    }
    if (t == _igf6ed61.BirdhouseSummary) {
      return _igf6ed61.BirdhouseSummary.fromJson(data) as T;
    }
    if (t == _ie6poxz0.BirdhouseVisibility) {
      return _ie6poxz0.BirdhouseVisibility.fromJson(data) as T;
    }
    if (t == _i6t77kub.BoxStatus) {
      return _i6t77kub.BoxStatus.fromJson(data) as T;
    }
    if (t == _i34dlj7l.Camera) {
      return _i34dlj7l.Camera.fromJson(data) as T;
    }
    if (t == _iuf4f60h.CameraStatus) {
      return _iuf4f60h.CameraStatus.fromJson(data) as T;
    }
    if (t == _i68vsmtl.FilmInterval) {
      return _i68vsmtl.FilmInterval.fromJson(data) as T;
    }
    if (t == _icq6bnw1.StreamInfo) {
      return _icq6bnw1.StreamInfo.fromJson(data) as T;
    }
    if (t == _ifpu6qhw.Clip) {
      return _ifpu6qhw.Clip.fromJson(data) as T;
    }
    if (t == _i66aqed4.DiaryEntry) {
      return _i66aqed4.DiaryEntry.fromJson(data) as T;
    }
    if (t == _irga6p7h.DiaryKind) {
      return _irga6p7h.DiaryKind.fromJson(data) as T;
    }
    if (t == _im6e6sou.DiaryNote) {
      return _im6e6sou.DiaryNote.fromJson(data) as T;
    }
    if (t == _i96lb0h9.DayCamera) {
      return _i96lb0h9.DayCamera.fromJson(data) as T;
    }
    if (t == _ih0p9zye.DayHistory) {
      return _ih0p9zye.DayHistory.fromJson(data) as T;
    }
    if (t == _i8k4mqoe.TimeLapseFrame) {
      return _i8k4mqoe.TimeLapseFrame.fromJson(data) as T;
    }
    if (t == _ihpbzyex.DetectorVideo) {
      return _ihpbzyex.DetectorVideo.fromJson(data) as T;
    }
    if (t == _ie9vew0d.MotionEvent) {
      return _ie9vew0d.MotionEvent.fromJson(data) as T;
    }
    if (t == _i2pmd1zt.Picture) {
      return _i2pmd1zt.Picture.fromJson(data) as T;
    }
    if (t == _ijphdlwj.Snapshot) {
      return _ijphdlwj.Snapshot.fromJson(data) as T;
    }
    if (t == _i55k27ja.AppSettings) {
      return _i55k27ja.AppSettings.fromJson(data) as T;
    }
    if (t == _ibq0t6a2.SettingsOverview) {
      return _ibq0t6a2.SettingsOverview.fromJson(data) as T;
    }
    if (t == _is.getType<_ixxtbqqv.AdminLogin?>()) {
      return (data != null ? _ixxtbqqv.AdminLogin.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i7y7j1e9.AdminBirdhouse?>()) {
      return (data != null ? _i7y7j1e9.AdminBirdhouse.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iftjah0s.AdminCamera?>()) {
      return (data != null ? _iftjah0s.AdminCamera.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ihz32ruq.AdminOverview?>()) {
      return (data != null ? _ihz32ruq.AdminOverview.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iqib83da.CameraInput?>()) {
      return (data != null ? _iqib83da.CameraInput.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i7kcksqi.CameraProblem?>()) {
      return (data != null ? _i7kcksqi.CameraProblem.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ig6ojfbn.CameraStream?>()) {
      return (data != null ? _ig6ojfbn.CameraStream.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iwjy9hjv.CameraStreamsResult?>()) {
      return (data != null
              ? _iwjy9hjv.CameraStreamsResult.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_ideyg80i.CameraTestResult?>()) {
      return (data != null ? _ideyg80i.CameraTestResult.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iqf5ny9x.InputProblem?>()) {
      return (data != null ? _iqf5ny9x.InputProblem.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_igltg4pm.InvalidInputException?>()) {
      return (data != null
              ? _igltg4pm.InvalidInputException.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_ike08539.AlertLanguage?>()) {
      return (data != null ? _ike08539.AlertLanguage.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_itc9fq5j.AlertProblem?>()) {
      return (data != null ? _itc9fq5j.AlertProblem.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i7hcauoa.MailSecurity?>()) {
      return (data != null ? _i7hcauoa.MailSecurity.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ift6we1e.OpenAlert?>()) {
      return (data != null ? _ift6we1e.OpenAlert.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_icncvgiz.Birdhouse?>()) {
      return (data != null ? _icncvgiz.Birdhouse.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_igf6ed61.BirdhouseSummary?>()) {
      return (data != null ? _igf6ed61.BirdhouseSummary.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ie6poxz0.BirdhouseVisibility?>()) {
      return (data != null
              ? _ie6poxz0.BirdhouseVisibility.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_i6t77kub.BoxStatus?>()) {
      return (data != null ? _i6t77kub.BoxStatus.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i34dlj7l.Camera?>()) {
      return (data != null ? _i34dlj7l.Camera.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iuf4f60h.CameraStatus?>()) {
      return (data != null ? _iuf4f60h.CameraStatus.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i68vsmtl.FilmInterval?>()) {
      return (data != null ? _i68vsmtl.FilmInterval.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_icq6bnw1.StreamInfo?>()) {
      return (data != null ? _icq6bnw1.StreamInfo.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ifpu6qhw.Clip?>()) {
      return (data != null ? _ifpu6qhw.Clip.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i66aqed4.DiaryEntry?>()) {
      return (data != null ? _i66aqed4.DiaryEntry.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_irga6p7h.DiaryKind?>()) {
      return (data != null ? _irga6p7h.DiaryKind.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_im6e6sou.DiaryNote?>()) {
      return (data != null ? _im6e6sou.DiaryNote.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i96lb0h9.DayCamera?>()) {
      return (data != null ? _i96lb0h9.DayCamera.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ih0p9zye.DayHistory?>()) {
      return (data != null ? _ih0p9zye.DayHistory.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i8k4mqoe.TimeLapseFrame?>()) {
      return (data != null ? _i8k4mqoe.TimeLapseFrame.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ihpbzyex.DetectorVideo?>()) {
      return (data != null ? _ihpbzyex.DetectorVideo.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ie9vew0d.MotionEvent?>()) {
      return (data != null ? _ie9vew0d.MotionEvent.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i2pmd1zt.Picture?>()) {
      return (data != null ? _i2pmd1zt.Picture.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ijphdlwj.Snapshot?>()) {
      return (data != null ? _ijphdlwj.Snapshot.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i55k27ja.AppSettings?>()) {
      return (data != null ? _i55k27ja.AppSettings.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ibq0t6a2.SettingsOverview?>()) {
      return (data != null ? _ibq0t6a2.SettingsOverview.fromJson(data) : null)
          as T;
    }
    if (t == List<_iftjah0s.AdminCamera>) {
      return (data as List)
              .map((e) => deserialize<_iftjah0s.AdminCamera>(e))
              .toList()
          as T;
    }
    if (t == List<_i7y7j1e9.AdminBirdhouse>) {
      return (data as List)
              .map((e) => deserialize<_i7y7j1e9.AdminBirdhouse>(e))
              .toList()
          as T;
    }
    if (t == List<_ig6ojfbn.CameraStream>) {
      return (data as List)
              .map((e) => deserialize<_ig6ojfbn.CameraStream>(e))
              .toList()
          as T;
    }
    if (t == List<_iuf4f60h.CameraStatus>) {
      return (data as List)
              .map((e) => deserialize<_iuf4f60h.CameraStatus>(e))
              .toList()
          as T;
    }
    if (t == List<_i96lb0h9.DayCamera>) {
      return (data as List)
              .map((e) => deserialize<_i96lb0h9.DayCamera>(e))
              .toList()
          as T;
    }
    if (t == List<int?>) {
      return (data as List).map((e) => deserialize<int?>(e)).toList() as T;
    }
    if (t == List<_i8k4mqoe.TimeLapseFrame>) {
      return (data as List)
              .map((e) => deserialize<_i8k4mqoe.TimeLapseFrame>(e))
              .toList()
          as T;
    }
    if (t == List<_ii4iwve2.BirdhouseSummary>) {
      return (data as List)
              .map((e) => deserialize<_ii4iwve2.BirdhouseSummary>(e))
              .toList()
          as T;
    }
    if (t == List<_i2yryuc8.Picture>) {
      return (data as List)
              .map((e) => deserialize<_i2yryuc8.Picture>(e))
              .toList()
          as T;
    }
    if (t == List<_i3z7nlg9.DiaryNote>) {
      return (data as List)
              .map((e) => deserialize<_i3z7nlg9.DiaryNote>(e))
              .toList()
          as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _is.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _ixxtbqqv.AdminLogin => 'AdminLogin',
      _i7y7j1e9.AdminBirdhouse => 'AdminBirdhouse',
      _iftjah0s.AdminCamera => 'AdminCamera',
      _ihz32ruq.AdminOverview => 'AdminOverview',
      _iqib83da.CameraInput => 'CameraInput',
      _i7kcksqi.CameraProblem => 'CameraProblem',
      _ig6ojfbn.CameraStream => 'CameraStream',
      _iwjy9hjv.CameraStreamsResult => 'CameraStreamsResult',
      _ideyg80i.CameraTestResult => 'CameraTestResult',
      _iqf5ny9x.InputProblem => 'InputProblem',
      _igltg4pm.InvalidInputException => 'InvalidInputException',
      _ike08539.AlertLanguage => 'AlertLanguage',
      _itc9fq5j.AlertProblem => 'AlertProblem',
      _i7hcauoa.MailSecurity => 'MailSecurity',
      _ift6we1e.OpenAlert => 'OpenAlert',
      _icncvgiz.Birdhouse => 'Birdhouse',
      _igf6ed61.BirdhouseSummary => 'BirdhouseSummary',
      _ie6poxz0.BirdhouseVisibility => 'BirdhouseVisibility',
      _i6t77kub.BoxStatus => 'BoxStatus',
      _i34dlj7l.Camera => 'Camera',
      _iuf4f60h.CameraStatus => 'CameraStatus',
      _i68vsmtl.FilmInterval => 'FilmInterval',
      _icq6bnw1.StreamInfo => 'StreamInfo',
      _ifpu6qhw.Clip => 'Clip',
      _i66aqed4.DiaryEntry => 'DiaryEntry',
      _irga6p7h.DiaryKind => 'DiaryKind',
      _im6e6sou.DiaryNote => 'DiaryNote',
      _i96lb0h9.DayCamera => 'DayCamera',
      _ih0p9zye.DayHistory => 'DayHistory',
      _i8k4mqoe.TimeLapseFrame => 'TimeLapseFrame',
      _ihpbzyex.DetectorVideo => 'DetectorVideo',
      _ie9vew0d.MotionEvent => 'MotionEvent',
      _i2pmd1zt.Picture => 'Picture',
      _ijphdlwj.Snapshot => 'Snapshot',
      _i55k27ja.AppSettings => 'AppSettings',
      _ibq0t6a2.SettingsOverview => 'SettingsOverview',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst('fuglekasse.', '');
    }

    switch (data) {
      case _ixxtbqqv.AdminLogin():
        return 'AdminLogin';
      case _i7y7j1e9.AdminBirdhouse():
        return 'AdminBirdhouse';
      case _iftjah0s.AdminCamera():
        return 'AdminCamera';
      case _ihz32ruq.AdminOverview():
        return 'AdminOverview';
      case _iqib83da.CameraInput():
        return 'CameraInput';
      case _i7kcksqi.CameraProblem():
        return 'CameraProblem';
      case _ig6ojfbn.CameraStream():
        return 'CameraStream';
      case _iwjy9hjv.CameraStreamsResult():
        return 'CameraStreamsResult';
      case _ideyg80i.CameraTestResult():
        return 'CameraTestResult';
      case _iqf5ny9x.InputProblem():
        return 'InputProblem';
      case _igltg4pm.InvalidInputException():
        return 'InvalidInputException';
      case _ike08539.AlertLanguage():
        return 'AlertLanguage';
      case _itc9fq5j.AlertProblem():
        return 'AlertProblem';
      case _i7hcauoa.MailSecurity():
        return 'MailSecurity';
      case _ift6we1e.OpenAlert():
        return 'OpenAlert';
      case _icncvgiz.Birdhouse():
        return 'Birdhouse';
      case _igf6ed61.BirdhouseSummary():
        return 'BirdhouseSummary';
      case _ie6poxz0.BirdhouseVisibility():
        return 'BirdhouseVisibility';
      case _i6t77kub.BoxStatus():
        return 'BoxStatus';
      case _i34dlj7l.Camera():
        return 'Camera';
      case _iuf4f60h.CameraStatus():
        return 'CameraStatus';
      case _i68vsmtl.FilmInterval():
        return 'FilmInterval';
      case _icq6bnw1.StreamInfo():
        return 'StreamInfo';
      case _ifpu6qhw.Clip():
        return 'Clip';
      case _i66aqed4.DiaryEntry():
        return 'DiaryEntry';
      case _irga6p7h.DiaryKind():
        return 'DiaryKind';
      case _im6e6sou.DiaryNote():
        return 'DiaryNote';
      case _i96lb0h9.DayCamera():
        return 'DayCamera';
      case _ih0p9zye.DayHistory():
        return 'DayHistory';
      case _i8k4mqoe.TimeLapseFrame():
        return 'TimeLapseFrame';
      case _ihpbzyex.DetectorVideo():
        return 'DetectorVideo';
      case _ie9vew0d.MotionEvent():
        return 'MotionEvent';
      case _i2pmd1zt.Picture():
        return 'Picture';
      case _ijphdlwj.Snapshot():
        return 'Snapshot';
      case _i55k27ja.AppSettings():
        return 'AppSettings';
      case _ibq0t6a2.SettingsOverview():
        return 'SettingsOverview';
    }
    className = _iais.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacs.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    className = _isp.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.') ? className : 'serverpod.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'AdminLogin') {
      return deserialize<_ixxtbqqv.AdminLogin>(data['data']);
    }
    if (dataClassName == 'AdminBirdhouse') {
      return deserialize<_i7y7j1e9.AdminBirdhouse>(data['data']);
    }
    if (dataClassName == 'AdminCamera') {
      return deserialize<_iftjah0s.AdminCamera>(data['data']);
    }
    if (dataClassName == 'AdminOverview') {
      return deserialize<_ihz32ruq.AdminOverview>(data['data']);
    }
    if (dataClassName == 'CameraInput') {
      return deserialize<_iqib83da.CameraInput>(data['data']);
    }
    if (dataClassName == 'CameraProblem') {
      return deserialize<_i7kcksqi.CameraProblem>(data['data']);
    }
    if (dataClassName == 'CameraStream') {
      return deserialize<_ig6ojfbn.CameraStream>(data['data']);
    }
    if (dataClassName == 'CameraStreamsResult') {
      return deserialize<_iwjy9hjv.CameraStreamsResult>(data['data']);
    }
    if (dataClassName == 'CameraTestResult') {
      return deserialize<_ideyg80i.CameraTestResult>(data['data']);
    }
    if (dataClassName == 'InputProblem') {
      return deserialize<_iqf5ny9x.InputProblem>(data['data']);
    }
    if (dataClassName == 'InvalidInputException') {
      return deserialize<_igltg4pm.InvalidInputException>(data['data']);
    }
    if (dataClassName == 'AlertLanguage') {
      return deserialize<_ike08539.AlertLanguage>(data['data']);
    }
    if (dataClassName == 'AlertProblem') {
      return deserialize<_itc9fq5j.AlertProblem>(data['data']);
    }
    if (dataClassName == 'MailSecurity') {
      return deserialize<_i7hcauoa.MailSecurity>(data['data']);
    }
    if (dataClassName == 'OpenAlert') {
      return deserialize<_ift6we1e.OpenAlert>(data['data']);
    }
    if (dataClassName == 'Birdhouse') {
      return deserialize<_icncvgiz.Birdhouse>(data['data']);
    }
    if (dataClassName == 'BirdhouseSummary') {
      return deserialize<_igf6ed61.BirdhouseSummary>(data['data']);
    }
    if (dataClassName == 'BirdhouseVisibility') {
      return deserialize<_ie6poxz0.BirdhouseVisibility>(data['data']);
    }
    if (dataClassName == 'BoxStatus') {
      return deserialize<_i6t77kub.BoxStatus>(data['data']);
    }
    if (dataClassName == 'Camera') {
      return deserialize<_i34dlj7l.Camera>(data['data']);
    }
    if (dataClassName == 'CameraStatus') {
      return deserialize<_iuf4f60h.CameraStatus>(data['data']);
    }
    if (dataClassName == 'FilmInterval') {
      return deserialize<_i68vsmtl.FilmInterval>(data['data']);
    }
    if (dataClassName == 'StreamInfo') {
      return deserialize<_icq6bnw1.StreamInfo>(data['data']);
    }
    if (dataClassName == 'Clip') {
      return deserialize<_ifpu6qhw.Clip>(data['data']);
    }
    if (dataClassName == 'DiaryEntry') {
      return deserialize<_i66aqed4.DiaryEntry>(data['data']);
    }
    if (dataClassName == 'DiaryKind') {
      return deserialize<_irga6p7h.DiaryKind>(data['data']);
    }
    if (dataClassName == 'DiaryNote') {
      return deserialize<_im6e6sou.DiaryNote>(data['data']);
    }
    if (dataClassName == 'DayCamera') {
      return deserialize<_i96lb0h9.DayCamera>(data['data']);
    }
    if (dataClassName == 'DayHistory') {
      return deserialize<_ih0p9zye.DayHistory>(data['data']);
    }
    if (dataClassName == 'TimeLapseFrame') {
      return deserialize<_i8k4mqoe.TimeLapseFrame>(data['data']);
    }
    if (dataClassName == 'DetectorVideo') {
      return deserialize<_ihpbzyex.DetectorVideo>(data['data']);
    }
    if (dataClassName == 'MotionEvent') {
      return deserialize<_ie9vew0d.MotionEvent>(data['data']);
    }
    if (dataClassName == 'Picture') {
      return deserialize<_i2pmd1zt.Picture>(data['data']);
    }
    if (dataClassName == 'Snapshot') {
      return deserialize<_ijphdlwj.Snapshot>(data['data']);
    }
    if (dataClassName == 'AppSettings') {
      return deserialize<_i55k27ja.AppSettings>(data['data']);
    }
    if (dataClassName == 'SettingsOverview') {
      return deserialize<_ibq0t6a2.SettingsOverview>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      return _iais.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacs.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    if (dataClassName.startsWith('serverpod.')) {
      return _isp.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(10),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iais.Protocol().registerHostProtocol('fuglekasse', this);
    _iacs.Protocol().registerHostProtocol('fuglekasse', this);
  }

  @override
  _is.Table? getTableForType(Type t) {
    {
      var table = _iais.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _iacs.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _isp.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    switch (t) {
      case _ixxtbqqv.AdminLogin:
        return _ixxtbqqv.AdminLogin.t;
      case _ift6we1e.OpenAlert:
        return _ift6we1e.OpenAlert.t;
      case _icncvgiz.Birdhouse:
        return _icncvgiz.Birdhouse.t;
      case _i34dlj7l.Camera:
        return _i34dlj7l.Camera.t;
      case _ifpu6qhw.Clip:
        return _ifpu6qhw.Clip.t;
      case _i66aqed4.DiaryEntry:
        return _i66aqed4.DiaryEntry.t;
      case _ie9vew0d.MotionEvent:
        return _ie9vew0d.MotionEvent.t;
      case _ijphdlwj.Snapshot:
        return _ijphdlwj.Snapshot.t;
      case _i55k27ja.AppSettings:
        return _i55k27ja.AppSettings.t;
    }
    return null;
  }

  @override
  List<_isp.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  List<_isp.TableDefinition> getOwnTableDefinitions() => _ownTableDefinitions;

  @override
  String getModuleName() => 'fuglekasse';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _iais.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacs.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
