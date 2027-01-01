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
import 'package:fuglekasse_client/src/protocol/birdhouses/birdhouse_summary.dart'
    as _iyvmq20k;
import 'package:fuglekasse_client/src/protocol/diary/diary_note.dart'
    as _i2ngennl;
import 'package:fuglekasse_client/src/protocol/pictures/picture.dart'
    as _ibo6nshf;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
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
import 'birdhouses/birdhouse.dart' as _icncvgiz;
import 'birdhouses/birdhouse_summary.dart' as _igf6ed61;
import 'birdhouses/birdhouse_visibility.dart' as _ie6poxz0;
import 'birdhouses/box_status.dart' as _i6t77kub;
import 'birdhouses/camera_status.dart' as _iuf4f60h;
import 'birdhouses/film_interval.dart' as _i68vsmtl;
import 'birdhouses/stream_info.dart' as _icq6bnw1;
import 'diary/diary_kind.dart' as _irga6p7h;
import 'diary/diary_note.dart' as _im6e6sou;
import 'history/day_camera.dart' as _i96lb0h9;
import 'history/day_history.dart' as _ih0p9zye;
import 'history/time_lapse_frame.dart' as _i8k4mqoe;
import 'motion/detector_video.dart' as _ihpbzyex;
import 'pictures/picture.dart' as _i2pmd1zt;
import 'settings/app_settings.dart' as _i55k27ja;
import 'settings/settings_overview.dart' as _ibq0t6a2;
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
export 'birdhouses/birdhouse.dart';
export 'birdhouses/birdhouse_summary.dart';
export 'birdhouses/birdhouse_visibility.dart';
export 'birdhouses/box_status.dart';
export 'birdhouses/camera_status.dart';
export 'birdhouses/film_interval.dart';
export 'birdhouses/stream_info.dart';
export 'diary/diary_kind.dart';
export 'diary/diary_note.dart';
export 'history/day_camera.dart';
export 'history/day_history.dart';
export 'history/time_lapse_frame.dart';
export 'motion/detector_video.dart';
export 'pictures/picture.dart';
export 'settings/app_settings.dart';
export 'settings/settings_overview.dart';
export 'client.dart';

class Protocol extends _isc.SerializationManager
    implements _isc.ProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _isc.ProtocolDeserialization get deserializationMetadata =>
      _isc.ProtocolDeserialization.cached(
        this,
        types: const [
          _isc.getType<_i7y7j1e9.AdminBirdhouse>,
          _isc.getType<_iftjah0s.AdminCamera>,
          _isc.getType<_ihz32ruq.AdminOverview>,
          _isc.getType<_iqib83da.CameraInput>,
          _isc.getType<_i7kcksqi.CameraProblem>,
          _isc.getType<_ig6ojfbn.CameraStream>,
          _isc.getType<_iwjy9hjv.CameraStreamsResult>,
          _isc.getType<_ideyg80i.CameraTestResult>,
          _isc.getType<_iqf5ny9x.InputProblem>,
          _isc.getType<_igltg4pm.InvalidInputException>,
          _isc.getType<_ike08539.AlertLanguage>,
          _isc.getType<_itc9fq5j.AlertProblem>,
          _isc.getType<_i7hcauoa.MailSecurity>,
          _isc.getType<_icncvgiz.Birdhouse>,
          _isc.getType<_igf6ed61.BirdhouseSummary>,
          _isc.getType<_ie6poxz0.BirdhouseVisibility>,
          _isc.getType<_i6t77kub.BoxStatus>,
          _isc.getType<_iuf4f60h.CameraStatus>,
          _isc.getType<_i68vsmtl.FilmInterval>,
          _isc.getType<_icq6bnw1.StreamInfo>,
          _isc.getType<_irga6p7h.DiaryKind>,
          _isc.getType<_im6e6sou.DiaryNote>,
          _isc.getType<_i96lb0h9.DayCamera>,
          _isc.getType<_ih0p9zye.DayHistory>,
          _isc.getType<_i8k4mqoe.TimeLapseFrame>,
          _isc.getType<_ihpbzyex.DetectorVideo>,
          _isc.getType<_i2pmd1zt.Picture>,
          _isc.getType<_i55k27ja.AppSettings>,
          _isc.getType<_ibq0t6a2.SettingsOverview>,
          _isc.getType<_i7y7j1e9.AdminBirdhouse?>,
          _isc.getType<_iftjah0s.AdminCamera?>,
          _isc.getType<_ihz32ruq.AdminOverview?>,
          _isc.getType<_iqib83da.CameraInput?>,
          _isc.getType<_i7kcksqi.CameraProblem?>,
          _isc.getType<_ig6ojfbn.CameraStream?>,
          _isc.getType<_iwjy9hjv.CameraStreamsResult?>,
          _isc.getType<_ideyg80i.CameraTestResult?>,
          _isc.getType<_iqf5ny9x.InputProblem?>,
          _isc.getType<_igltg4pm.InvalidInputException?>,
          _isc.getType<_ike08539.AlertLanguage?>,
          _isc.getType<_itc9fq5j.AlertProblem?>,
          _isc.getType<_i7hcauoa.MailSecurity?>,
          _isc.getType<_icncvgiz.Birdhouse?>,
          _isc.getType<_igf6ed61.BirdhouseSummary?>,
          _isc.getType<_ie6poxz0.BirdhouseVisibility?>,
          _isc.getType<_i6t77kub.BoxStatus?>,
          _isc.getType<_iuf4f60h.CameraStatus?>,
          _isc.getType<_i68vsmtl.FilmInterval?>,
          _isc.getType<_icq6bnw1.StreamInfo?>,
          _isc.getType<_irga6p7h.DiaryKind?>,
          _isc.getType<_im6e6sou.DiaryNote?>,
          _isc.getType<_i96lb0h9.DayCamera?>,
          _isc.getType<_ih0p9zye.DayHistory?>,
          _isc.getType<_i8k4mqoe.TimeLapseFrame?>,
          _isc.getType<_ihpbzyex.DetectorVideo?>,
          _isc.getType<_i2pmd1zt.Picture?>,
          _isc.getType<_i55k27ja.AppSettings?>,
          _isc.getType<_ibq0t6a2.SettingsOverview?>,
          _isc.getType<List<_iftjah0s.AdminCamera>>,
          _isc.getType<List<_i7y7j1e9.AdminBirdhouse>>,
          _isc.getType<List<_ig6ojfbn.CameraStream>>,
          _isc.getType<List<_iuf4f60h.CameraStatus>>,
          _isc.getType<List<_i96lb0h9.DayCamera>>,
          _isc.getType<List<int?>>,
          _isc.getType<List<_i8k4mqoe.TimeLapseFrame>>,
          _isc.getType<List<_iyvmq20k.BirdhouseSummary>>,
          _isc.getType<List<_ibo6nshf.Picture>>,
          _isc.getType<List<_i2ngennl.DiaryNote>>,
        ],
        modules: const [
          _iaic.Protocol.new,
          _iacc.Protocol.new,
        ],
        classNames: const [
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
          'Birdhouse',
          'BirdhouseSummary',
          'BirdhouseVisibility',
          'BoxStatus',
          'CameraStatus',
          'FilmInterval',
          'StreamInfo',
          'DiaryKind',
          'DiaryNote',
          'DayCamera',
          'DayHistory',
          'TimeLapseFrame',
          'DetectorVideo',
          'Picture',
          'AppSettings',
          'SettingsOverview',
        ],
      );

  static String? getClassNameFromObjectJson(dynamic data) =>
      _isc.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _isc.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _isc.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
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
    if (t == _iuf4f60h.CameraStatus) {
      return _iuf4f60h.CameraStatus.fromJson(data) as T;
    }
    if (t == _i68vsmtl.FilmInterval) {
      return _i68vsmtl.FilmInterval.fromJson(data) as T;
    }
    if (t == _icq6bnw1.StreamInfo) {
      return _icq6bnw1.StreamInfo.fromJson(data) as T;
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
    if (t == _i2pmd1zt.Picture) {
      return _i2pmd1zt.Picture.fromJson(data) as T;
    }
    if (t == _i55k27ja.AppSettings) {
      return _i55k27ja.AppSettings.fromJson(data) as T;
    }
    if (t == _ibq0t6a2.SettingsOverview) {
      return _ibq0t6a2.SettingsOverview.fromJson(data) as T;
    }
    if (t == _isc.getType<_i7y7j1e9.AdminBirdhouse?>()) {
      return (data != null ? _i7y7j1e9.AdminBirdhouse.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iftjah0s.AdminCamera?>()) {
      return (data != null ? _iftjah0s.AdminCamera.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ihz32ruq.AdminOverview?>()) {
      return (data != null ? _ihz32ruq.AdminOverview.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iqib83da.CameraInput?>()) {
      return (data != null ? _iqib83da.CameraInput.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i7kcksqi.CameraProblem?>()) {
      return (data != null ? _i7kcksqi.CameraProblem.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ig6ojfbn.CameraStream?>()) {
      return (data != null ? _ig6ojfbn.CameraStream.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iwjy9hjv.CameraStreamsResult?>()) {
      return (data != null
              ? _iwjy9hjv.CameraStreamsResult.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ideyg80i.CameraTestResult?>()) {
      return (data != null ? _ideyg80i.CameraTestResult.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iqf5ny9x.InputProblem?>()) {
      return (data != null ? _iqf5ny9x.InputProblem.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_igltg4pm.InvalidInputException?>()) {
      return (data != null
              ? _igltg4pm.InvalidInputException.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ike08539.AlertLanguage?>()) {
      return (data != null ? _ike08539.AlertLanguage.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_itc9fq5j.AlertProblem?>()) {
      return (data != null ? _itc9fq5j.AlertProblem.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i7hcauoa.MailSecurity?>()) {
      return (data != null ? _i7hcauoa.MailSecurity.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_icncvgiz.Birdhouse?>()) {
      return (data != null ? _icncvgiz.Birdhouse.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_igf6ed61.BirdhouseSummary?>()) {
      return (data != null ? _igf6ed61.BirdhouseSummary.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ie6poxz0.BirdhouseVisibility?>()) {
      return (data != null
              ? _ie6poxz0.BirdhouseVisibility.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i6t77kub.BoxStatus?>()) {
      return (data != null ? _i6t77kub.BoxStatus.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iuf4f60h.CameraStatus?>()) {
      return (data != null ? _iuf4f60h.CameraStatus.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i68vsmtl.FilmInterval?>()) {
      return (data != null ? _i68vsmtl.FilmInterval.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_icq6bnw1.StreamInfo?>()) {
      return (data != null ? _icq6bnw1.StreamInfo.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_irga6p7h.DiaryKind?>()) {
      return (data != null ? _irga6p7h.DiaryKind.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_im6e6sou.DiaryNote?>()) {
      return (data != null ? _im6e6sou.DiaryNote.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i96lb0h9.DayCamera?>()) {
      return (data != null ? _i96lb0h9.DayCamera.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ih0p9zye.DayHistory?>()) {
      return (data != null ? _ih0p9zye.DayHistory.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i8k4mqoe.TimeLapseFrame?>()) {
      return (data != null ? _i8k4mqoe.TimeLapseFrame.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ihpbzyex.DetectorVideo?>()) {
      return (data != null ? _ihpbzyex.DetectorVideo.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i2pmd1zt.Picture?>()) {
      return (data != null ? _i2pmd1zt.Picture.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i55k27ja.AppSettings?>()) {
      return (data != null ? _i55k27ja.AppSettings.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ibq0t6a2.SettingsOverview?>()) {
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
    if (t == List<_iyvmq20k.BirdhouseSummary>) {
      return (data as List)
              .map((e) => deserialize<_iyvmq20k.BirdhouseSummary>(e))
              .toList()
          as T;
    }
    if (t == List<_ibo6nshf.Picture>) {
      return (data as List)
              .map((e) => deserialize<_ibo6nshf.Picture>(e))
              .toList()
          as T;
    }
    if (t == List<_i2ngennl.DiaryNote>) {
      return (data as List)
              .map((e) => deserialize<_i2ngennl.DiaryNote>(e))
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
      } on _isc.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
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
      _icncvgiz.Birdhouse => 'Birdhouse',
      _igf6ed61.BirdhouseSummary => 'BirdhouseSummary',
      _ie6poxz0.BirdhouseVisibility => 'BirdhouseVisibility',
      _i6t77kub.BoxStatus => 'BoxStatus',
      _iuf4f60h.CameraStatus => 'CameraStatus',
      _i68vsmtl.FilmInterval => 'FilmInterval',
      _icq6bnw1.StreamInfo => 'StreamInfo',
      _irga6p7h.DiaryKind => 'DiaryKind',
      _im6e6sou.DiaryNote => 'DiaryNote',
      _i96lb0h9.DayCamera => 'DayCamera',
      _ih0p9zye.DayHistory => 'DayHistory',
      _i8k4mqoe.TimeLapseFrame => 'TimeLapseFrame',
      _ihpbzyex.DetectorVideo => 'DetectorVideo',
      _i2pmd1zt.Picture => 'Picture',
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
      case _icncvgiz.Birdhouse():
        return 'Birdhouse';
      case _igf6ed61.BirdhouseSummary():
        return 'BirdhouseSummary';
      case _ie6poxz0.BirdhouseVisibility():
        return 'BirdhouseVisibility';
      case _i6t77kub.BoxStatus():
        return 'BoxStatus';
      case _iuf4f60h.CameraStatus():
        return 'CameraStatus';
      case _i68vsmtl.FilmInterval():
        return 'FilmInterval';
      case _icq6bnw1.StreamInfo():
        return 'StreamInfo';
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
      case _i2pmd1zt.Picture():
        return 'Picture';
      case _i55k27ja.AppSettings():
        return 'AppSettings';
      case _ibq0t6a2.SettingsOverview():
        return 'SettingsOverview';
    }
    className = _iaic.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacc.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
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
    if (dataClassName == 'CameraStatus') {
      return deserialize<_iuf4f60h.CameraStatus>(data['data']);
    }
    if (dataClassName == 'FilmInterval') {
      return deserialize<_i68vsmtl.FilmInterval>(data['data']);
    }
    if (dataClassName == 'StreamInfo') {
      return deserialize<_icq6bnw1.StreamInfo>(data['data']);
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
    if (dataClassName == 'Picture') {
      return deserialize<_i2pmd1zt.Picture>(data['data']);
    }
    if (dataClassName == 'AppSettings') {
      return deserialize<_i55k27ja.AppSettings>(data['data']);
    }
    if (dataClassName == 'SettingsOverview') {
      return deserialize<_ibq0t6a2.SettingsOverview>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      return _iaic.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacc.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iaic.Protocol().registerHostProtocol('fuglekasse', this);
    _iacc.Protocol().registerHostProtocol('fuglekasse', this);
  }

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
      return _iaic.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacc.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
