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
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import '../alerts/alert_language.dart' as _i64araq6;
import '../alerts/mail_security.dart' as _igo1cnot;

/// What the admin can change while the server runs. There is only one row.
abstract class AppSettings
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AppSettings._({
    this.id,
    int? pictureIntervalMinutes,
    int? motionPictureSeconds,
    int? keepAllDays,
    this.keepHourlyDays,
    this.pictureFolder,
    this.alertEmail,
    this.alertSender,
    this.smtpHost,
    int? smtpPort,
    _igo1cnot.MailSecurity? smtpSecurity,
    this.smtpUsername,
    _i64araq6.AlertLanguage? alertLanguage,
    int? diskAlertGigabytes,
  }) : pictureIntervalMinutes = pictureIntervalMinutes ?? 5,
       motionPictureSeconds = motionPictureSeconds ?? 60,
       keepAllDays = keepAllDays ?? 14,
       smtpPort = smtpPort ?? 587,
       smtpSecurity = smtpSecurity ?? _igo1cnot.MailSecurity.startTls,
       alertLanguage = alertLanguage ?? _i64araq6.AlertLanguage.en,
       diskAlertGigabytes = diskAlertGigabytes ?? 5;

  factory AppSettings({
    int? id,
    int? pictureIntervalMinutes,
    int? motionPictureSeconds,
    int? keepAllDays,
    int? keepHourlyDays,
    String? pictureFolder,
    String? alertEmail,
    String? alertSender,
    String? smtpHost,
    int? smtpPort,
    _igo1cnot.MailSecurity? smtpSecurity,
    String? smtpUsername,
    _i64araq6.AlertLanguage? alertLanguage,
    int? diskAlertGigabytes,
  }) = _AppSettingsImpl;

  factory AppSettings.fromJson(Map<String, dynamic> jsonSerialization) {
    return AppSettings(
      id: jsonSerialization['id'] as int?,
      pictureIntervalMinutes:
          jsonSerialization['pictureIntervalMinutes'] as int?,
      motionPictureSeconds: jsonSerialization['motionPictureSeconds'] as int?,
      keepAllDays: jsonSerialization['keepAllDays'] as int?,
      keepHourlyDays: jsonSerialization['keepHourlyDays'] as int?,
      pictureFolder: jsonSerialization['pictureFolder'] as String?,
      alertEmail: jsonSerialization['alertEmail'] as String?,
      alertSender: jsonSerialization['alertSender'] as String?,
      smtpHost: jsonSerialization['smtpHost'] as String?,
      smtpPort: jsonSerialization['smtpPort'] as int?,
      smtpSecurity: jsonSerialization['smtpSecurity'] == null
          ? null
          : _igo1cnot.MailSecurity.fromJson(
              (jsonSerialization['smtpSecurity'] as String),
            ),
      smtpUsername: jsonSerialization['smtpUsername'] as String?,
      alertLanguage: jsonSerialization['alertLanguage'] == null
          ? null
          : _i64araq6.AlertLanguage.fromJson(
              (jsonSerialization['alertLanguage'] as String),
            ),
      diskAlertGigabytes: jsonSerialization['diskAlertGigabytes'] as int?,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  /// Minutes between two pictures from the same camera. With 0, pictures are
  /// only taken when something moves.
  int pictureIntervalMinutes;

  /// The shortest time between two pictures of movement.
  int motionPictureSeconds;

  /// All pictures are kept for this many days.
  int keepAllDays;

  /// After that, one per hour is kept for this many days. Null is forever.
  int? keepHourlyDays;

  /// Where the pictures are stored, seen from the server. Null is the default.
  String? pictureFolder;

  /// Who gets alerts by email. Null is no alerts.
  String? alertEmail;

  /// Who they are from. Null is the username, if that is an email address, or
  /// else the one who gets them.
  String? alertSender;

  /// The mail server that sends them.
  String? smtpHost;

  int smtpPort;

  _igo1cnot.MailSecurity smtpSecurity;

  /// Null if the mail server needs no login.
  String? smtpUsername;

  _i64araq6.AlertLanguage alertLanguage;

  /// Sends an alert when the disk with the pictures has less space left.
  int diskAlertGigabytes;

  /// Returns a shallow copy of this [AppSettings]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AppSettings copyWith({
    int? id,
    int? pictureIntervalMinutes,
    int? motionPictureSeconds,
    int? keepAllDays,
    int? keepHourlyDays,
    String? pictureFolder,
    String? alertEmail,
    String? alertSender,
    String? smtpHost,
    int? smtpPort,
    _igo1cnot.MailSecurity? smtpSecurity,
    String? smtpUsername,
    _i64araq6.AlertLanguage? alertLanguage,
    int? diskAlertGigabytes,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AppSettings',
      if (id != null) 'id': id,
      'pictureIntervalMinutes': pictureIntervalMinutes,
      'motionPictureSeconds': motionPictureSeconds,
      'keepAllDays': keepAllDays,
      if (keepHourlyDays != null) 'keepHourlyDays': keepHourlyDays,
      if (pictureFolder != null) 'pictureFolder': pictureFolder,
      if (alertEmail != null) 'alertEmail': alertEmail,
      if (alertSender != null) 'alertSender': alertSender,
      if (smtpHost != null) 'smtpHost': smtpHost,
      'smtpPort': smtpPort,
      'smtpSecurity': smtpSecurity.toJson(),
      if (smtpUsername != null) 'smtpUsername': smtpUsername,
      'alertLanguage': alertLanguage.toJson(),
      'diskAlertGigabytes': diskAlertGigabytes,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AppSettings',
      if (id != null) 'id': id,
      'pictureIntervalMinutes': pictureIntervalMinutes,
      'motionPictureSeconds': motionPictureSeconds,
      'keepAllDays': keepAllDays,
      if (keepHourlyDays != null) 'keepHourlyDays': keepHourlyDays,
      if (pictureFolder != null) 'pictureFolder': pictureFolder,
      if (alertEmail != null) 'alertEmail': alertEmail,
      if (alertSender != null) 'alertSender': alertSender,
      if (smtpHost != null) 'smtpHost': smtpHost,
      'smtpPort': smtpPort,
      'smtpSecurity': smtpSecurity.toJson(),
      if (smtpUsername != null) 'smtpUsername': smtpUsername,
      'alertLanguage': alertLanguage.toJson(),
      'diskAlertGigabytes': diskAlertGigabytes,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AppSettingsImpl extends AppSettings {
  _AppSettingsImpl({
    int? id,
    int? pictureIntervalMinutes,
    int? motionPictureSeconds,
    int? keepAllDays,
    int? keepHourlyDays,
    String? pictureFolder,
    String? alertEmail,
    String? alertSender,
    String? smtpHost,
    int? smtpPort,
    _igo1cnot.MailSecurity? smtpSecurity,
    String? smtpUsername,
    _i64araq6.AlertLanguage? alertLanguage,
    int? diskAlertGigabytes,
  }) : super._(
         id: id,
         pictureIntervalMinutes: pictureIntervalMinutes,
         motionPictureSeconds: motionPictureSeconds,
         keepAllDays: keepAllDays,
         keepHourlyDays: keepHourlyDays,
         pictureFolder: pictureFolder,
         alertEmail: alertEmail,
         alertSender: alertSender,
         smtpHost: smtpHost,
         smtpPort: smtpPort,
         smtpSecurity: smtpSecurity,
         smtpUsername: smtpUsername,
         alertLanguage: alertLanguage,
         diskAlertGigabytes: diskAlertGigabytes,
       );

  /// Returns a shallow copy of this [AppSettings]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AppSettings copyWith({
    Object? id = _Undefined,
    int? pictureIntervalMinutes,
    int? motionPictureSeconds,
    int? keepAllDays,
    Object? keepHourlyDays = _Undefined,
    Object? pictureFolder = _Undefined,
    Object? alertEmail = _Undefined,
    Object? alertSender = _Undefined,
    Object? smtpHost = _Undefined,
    int? smtpPort,
    _igo1cnot.MailSecurity? smtpSecurity,
    Object? smtpUsername = _Undefined,
    _i64araq6.AlertLanguage? alertLanguage,
    int? diskAlertGigabytes,
  }) {
    return AppSettings(
      id: id is int? ? id : this.id,
      pictureIntervalMinutes:
          pictureIntervalMinutes ?? this.pictureIntervalMinutes,
      motionPictureSeconds: motionPictureSeconds ?? this.motionPictureSeconds,
      keepAllDays: keepAllDays ?? this.keepAllDays,
      keepHourlyDays: keepHourlyDays is int?
          ? keepHourlyDays
          : this.keepHourlyDays,
      pictureFolder: pictureFolder is String?
          ? pictureFolder
          : this.pictureFolder,
      alertEmail: alertEmail is String? ? alertEmail : this.alertEmail,
      alertSender: alertSender is String? ? alertSender : this.alertSender,
      smtpHost: smtpHost is String? ? smtpHost : this.smtpHost,
      smtpPort: smtpPort ?? this.smtpPort,
      smtpSecurity: smtpSecurity ?? this.smtpSecurity,
      smtpUsername: smtpUsername is String? ? smtpUsername : this.smtpUsername,
      alertLanguage: alertLanguage ?? this.alertLanguage,
      diskAlertGigabytes: diskAlertGigabytes ?? this.diskAlertGigabytes,
    );
  }
}
