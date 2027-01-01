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
import 'package:fuglekasse_client/src/protocol/protocol.dart' as _i34jn2s1;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import '../admin/input_problem.dart' as _ivl2ep6o;
import '../alerts/alert_problem.dart' as _in7qmuxs;
import '../settings/app_settings.dart' as _im13yqn7;

/// The settings, and how much space the pictures use with them.
abstract class SettingsOverview
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  SettingsOverview._({
    required this.settings,
    required this.pictureCount,
    required this.pictureBytes,
    this.oldestPicture,
    required this.defaultPictureFolder,
    this.pictureFolderProblem,
    required this.movingPictures,
    this.freeBytes,
    required this.hasSmtpPassword,
    this.alertProblem,
  });

  factory SettingsOverview({
    required _im13yqn7.AppSettings settings,
    required int pictureCount,
    required int pictureBytes,
    DateTime? oldestPicture,
    required String defaultPictureFolder,
    _ivl2ep6o.InputProblem? pictureFolderProblem,
    required bool movingPictures,
    int? freeBytes,
    required bool hasSmtpPassword,
    _in7qmuxs.AlertProblem? alertProblem,
  }) = _SettingsOverviewImpl;

  factory SettingsOverview.fromJson(Map<String, dynamic> jsonSerialization) {
    return SettingsOverview(
      settings: _i34jn2s1.Protocol().deserialize<_im13yqn7.AppSettings>(
        jsonSerialization['settings'],
      ),
      pictureCount: jsonSerialization['pictureCount'] as int,
      pictureBytes: jsonSerialization['pictureBytes'] as int,
      oldestPicture: jsonSerialization['oldestPicture'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['oldestPicture'],
            ),
      defaultPictureFolder: jsonSerialization['defaultPictureFolder'] as String,
      pictureFolderProblem: jsonSerialization['pictureFolderProblem'] == null
          ? null
          : _ivl2ep6o.InputProblem.fromJson(
              (jsonSerialization['pictureFolderProblem'] as String),
            ),
      movingPictures: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['movingPictures'],
      ),
      freeBytes: jsonSerialization['freeBytes'] as int?,
      hasSmtpPassword: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['hasSmtpPassword'],
      ),
      alertProblem: jsonSerialization['alertProblem'] == null
          ? null
          : _in7qmuxs.AlertProblem.fromJson(
              (jsonSerialization['alertProblem'] as String),
            ),
    );
  }

  _im13yqn7.AppSettings settings;

  int pictureCount;

  int pictureBytes;

  DateTime? oldestPicture;

  /// The folder that is used when the admin has not chosen one.
  String defaultPictureFolder;

  /// Why pictures cannot be saved now.
  _ivl2ep6o.InputProblem? pictureFolderProblem;

  /// True while pictures are being moved to a new folder.
  bool movingPictures;

  /// How much space is left where the pictures are stored. Null if unknown.
  int? freeBytes;

  /// Whether a password for the mail server is saved.
  bool hasSmtpPassword;

  /// Why the last alert could not be sent. Null if it was.
  _in7qmuxs.AlertProblem? alertProblem;

  /// Returns a shallow copy of this [SettingsOverview]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  SettingsOverview copyWith({
    _im13yqn7.AppSettings? settings,
    int? pictureCount,
    int? pictureBytes,
    DateTime? oldestPicture = const _isc.$UndefinedDateTime(),
    String? defaultPictureFolder,
    _ivl2ep6o.InputProblem? pictureFolderProblem,
    bool? movingPictures,
    int? freeBytes,
    bool? hasSmtpPassword,
    _in7qmuxs.AlertProblem? alertProblem,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SettingsOverview',
      'settings': settings.toJson(),
      'pictureCount': pictureCount,
      'pictureBytes': pictureBytes,
      if (oldestPicture != null) 'oldestPicture': oldestPicture?.toJson(),
      'defaultPictureFolder': defaultPictureFolder,
      if (pictureFolderProblem != null)
        'pictureFolderProblem': pictureFolderProblem?.toJson(),
      'movingPictures': movingPictures,
      if (freeBytes != null) 'freeBytes': freeBytes,
      'hasSmtpPassword': hasSmtpPassword,
      if (alertProblem != null) 'alertProblem': alertProblem?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SettingsOverview',
      'settings': settings.toJsonForProtocol(),
      'pictureCount': pictureCount,
      'pictureBytes': pictureBytes,
      if (oldestPicture != null) 'oldestPicture': oldestPicture?.toJson(),
      'defaultPictureFolder': defaultPictureFolder,
      if (pictureFolderProblem != null)
        'pictureFolderProblem': pictureFolderProblem?.toJson(),
      'movingPictures': movingPictures,
      if (freeBytes != null) 'freeBytes': freeBytes,
      'hasSmtpPassword': hasSmtpPassword,
      if (alertProblem != null) 'alertProblem': alertProblem?.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _SettingsOverviewImpl extends SettingsOverview {
  _SettingsOverviewImpl({
    required _im13yqn7.AppSettings settings,
    required int pictureCount,
    required int pictureBytes,
    DateTime? oldestPicture,
    required String defaultPictureFolder,
    _ivl2ep6o.InputProblem? pictureFolderProblem,
    required bool movingPictures,
    int? freeBytes,
    required bool hasSmtpPassword,
    _in7qmuxs.AlertProblem? alertProblem,
  }) : super._(
         settings: settings,
         pictureCount: pictureCount,
         pictureBytes: pictureBytes,
         oldestPicture: oldestPicture,
         defaultPictureFolder: defaultPictureFolder,
         pictureFolderProblem: pictureFolderProblem,
         movingPictures: movingPictures,
         freeBytes: freeBytes,
         hasSmtpPassword: hasSmtpPassword,
         alertProblem: alertProblem,
       );

  /// Returns a shallow copy of this [SettingsOverview]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  SettingsOverview copyWith({
    _im13yqn7.AppSettings? settings,
    int? pictureCount,
    int? pictureBytes,
    DateTime? oldestPicture = const _isc.$UndefinedDateTime(),
    String? defaultPictureFolder,
    Object? pictureFolderProblem = _Undefined,
    bool? movingPictures,
    Object? freeBytes = _Undefined,
    bool? hasSmtpPassword,
    Object? alertProblem = _Undefined,
  }) {
    return SettingsOverview(
      settings: settings ?? this.settings.copyWith(),
      pictureCount: pictureCount ?? this.pictureCount,
      pictureBytes: pictureBytes ?? this.pictureBytes,
      oldestPicture: oldestPicture is _isc.UndefinedSentinel
          ? this.oldestPicture
          : oldestPicture,
      defaultPictureFolder: defaultPictureFolder ?? this.defaultPictureFolder,
      pictureFolderProblem: pictureFolderProblem is _ivl2ep6o.InputProblem?
          ? pictureFolderProblem
          : this.pictureFolderProblem,
      movingPictures: movingPictures ?? this.movingPictures,
      freeBytes: freeBytes is int? ? freeBytes : this.freeBytes,
      hasSmtpPassword: hasSmtpPassword ?? this.hasSmtpPassword,
      alertProblem: alertProblem is _in7qmuxs.AlertProblem?
          ? alertProblem
          : this.alertProblem,
    );
  }
}
