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

/// Why something the admin filled in cannot be saved or used. The web app has a
/// text for each, in every language.
enum InputProblem implements _isc.SerializableModel {
  /// The box has been removed.
  boxGone,

  /// The camera has been removed.
  cameraGone,
  boxNameMissing,

  /// The web address of the box has other things than letters, digits and hyphens.
  slugInvalid,

  /// Another box has the web address.
  slugTaken,
  cameraNameMissing,
  motionLimitOutOfRange,

  /// Not an address with rtsp.
  sourceUrlInvalid,

  /// The username or password is in the address, and not in its own field.
  loginInSourceUrl,

  /// The small video is not from the same machine as the large one.
  smallVideoElsewhere,

  /// Neither an IP address, a name nor an address with rtsp.
  cameraHostInvalid,

  /// The address is changed, so the saved password is not sent there.
  cameraPasswordNeeded,
  pictureIntervalOutOfRange,
  clipSecondsOutOfRange,
  clipPauseOutOfRange,
  keepClipsOutOfRange,
  motionIntervalOutOfRange,
  keepAllDaysOutOfRange,
  keepHourlyDaysOutOfRange,

  /// Not the full path of a folder.
  folderPathNotFull,
  folderNotFound,
  folderNotWritable,

  /// Pictures are still being moved after the last change of folder.
  picturesStillMoving,

  /// The password that the admin has now is not the one that was entered.
  currentPasswordWrong,

  /// Too many wrong passwords in a short time.
  tooManyPasswords,
  newPasswordTooShort,
  emailInvalid,

  /// Neither the name nor the IP address of a mail server.
  smtpHostInvalid,
  smtpPortOutOfRange,

  /// There is a username but no password, or the mail server is changed, so the
  /// saved password is not sent there.
  smtpPasswordNeeded,
  diskAlertOutOfRange,

  /// The picture or clip has been deleted.
  pictureGone,

  /// Something in the diary that is no longer there.
  diaryEntryGone,
  diaryNoteTooLong;

  static InputProblem fromJson(String name) {
    switch (name) {
      case 'boxGone':
        return InputProblem.boxGone;
      case 'cameraGone':
        return InputProblem.cameraGone;
      case 'boxNameMissing':
        return InputProblem.boxNameMissing;
      case 'slugInvalid':
        return InputProblem.slugInvalid;
      case 'slugTaken':
        return InputProblem.slugTaken;
      case 'cameraNameMissing':
        return InputProblem.cameraNameMissing;
      case 'motionLimitOutOfRange':
        return InputProblem.motionLimitOutOfRange;
      case 'sourceUrlInvalid':
        return InputProblem.sourceUrlInvalid;
      case 'loginInSourceUrl':
        return InputProblem.loginInSourceUrl;
      case 'smallVideoElsewhere':
        return InputProblem.smallVideoElsewhere;
      case 'cameraHostInvalid':
        return InputProblem.cameraHostInvalid;
      case 'cameraPasswordNeeded':
        return InputProblem.cameraPasswordNeeded;
      case 'pictureIntervalOutOfRange':
        return InputProblem.pictureIntervalOutOfRange;
      case 'clipSecondsOutOfRange':
        return InputProblem.clipSecondsOutOfRange;
      case 'clipPauseOutOfRange':
        return InputProblem.clipPauseOutOfRange;
      case 'keepClipsOutOfRange':
        return InputProblem.keepClipsOutOfRange;
      case 'motionIntervalOutOfRange':
        return InputProblem.motionIntervalOutOfRange;
      case 'keepAllDaysOutOfRange':
        return InputProblem.keepAllDaysOutOfRange;
      case 'keepHourlyDaysOutOfRange':
        return InputProblem.keepHourlyDaysOutOfRange;
      case 'folderPathNotFull':
        return InputProblem.folderPathNotFull;
      case 'folderNotFound':
        return InputProblem.folderNotFound;
      case 'folderNotWritable':
        return InputProblem.folderNotWritable;
      case 'picturesStillMoving':
        return InputProblem.picturesStillMoving;
      case 'currentPasswordWrong':
        return InputProblem.currentPasswordWrong;
      case 'tooManyPasswords':
        return InputProblem.tooManyPasswords;
      case 'newPasswordTooShort':
        return InputProblem.newPasswordTooShort;
      case 'emailInvalid':
        return InputProblem.emailInvalid;
      case 'smtpHostInvalid':
        return InputProblem.smtpHostInvalid;
      case 'smtpPortOutOfRange':
        return InputProblem.smtpPortOutOfRange;
      case 'smtpPasswordNeeded':
        return InputProblem.smtpPasswordNeeded;
      case 'diskAlertOutOfRange':
        return InputProblem.diskAlertOutOfRange;
      case 'pictureGone':
        return InputProblem.pictureGone;
      case 'diaryEntryGone':
        return InputProblem.diaryEntryGone;
      case 'diaryNoteTooLong':
        return InputProblem.diaryNoteTooLong;
      default:
        throw ArgumentError(
          'Value "$name" cannot be converted to "InputProblem"',
        );
    }
  }

  @override
  String toJson() => name;

  @override
  String toString() => name;
}
