import 'package:fuglekasse_client/fuglekasse_client.dart';

/// A message that is put into words when it is shown, in the language that is
/// used then.
typedef Message = String Function(Texts texts);

/// A folder inside the container, for examples. The same as in
/// deploy/compose.container.yaml.
const exampleFolder = '/bilder';

/// Every text on the web page, in one language.
///
/// To add a language, copy `english.dart`, translate it, and add the new class to
/// `languages` in `language.dart`. The build fails if a text is missing.
abstract class Texts {
  const Texts();

  // The language itself

  /// The codes browsers use for the language. The page is marked with the first.
  List<String> get codes;

  /// What the language calls itself.
  String get name;

  /// The word "language".
  String get language;

  // Times and numbers

  /// A date such as "28 Dec", with the year if [withYear].
  String date(DateTime date, {required bool withYear});

  /// What stands between a date and a time in a sentence, and before a time alone.
  String get at;
  String get decimalSign;

  /// A short time for lists, such as "19:40" or "28 Dec 19:40".
  String time(DateTime time) => _join(time, ' ');

  /// A time inside a sentence, such as "at 19:40" or "28 Dec at 19:40".
  String when(DateTime time) => _join(time, ' $at ');

  /// The time in the visitor's own time zone, with the date if it is not today.
  String _join(DateTime time, String separator) {
    final local = time.toLocal();
    final now = DateTime.now();

    final sameYear = local.year == now.year;
    final today = sameYear && local.month == now.month && local.day == now.day;
    final day = today ? '' : date(local, withYear: !sameYear);
    return '$day$separator${clock(time)}'.trimLeft();
  }

  /// A time always with its date, such as "28 Dec 19:40".
  String dateAndTime(DateTime time) {
    final local = time.toLocal();
    return '${date(local, withYear: local.year != DateTime.now().year)} ${clock(time)}';
  }

  /// Only the time of day, such as "19:40".
  String clock(DateTime time) {
    final local = time.toLocal();
    String two(int number) => '$number'.padLeft(2, '0');
    return '${two(local.hour)}:${two(local.minute)}';
  }

  String number(num number) =>
      (number == number.round() ? '${number.round()}' : '$number').replaceAll('.', decimalSign);

  String bytes(int bytes) {
    final megabytes = bytes / (1000 * 1000);
    final (size, unit) = megabytes < 1000 ? (megabytes, 'MB') : (megabytes / 1000, 'GB');
    return '${size.toStringAsFixed(1).replaceAll('.', decimalSign)} $unit';
  }

  // Used in many places

  String get loading;
  String get tryAgain;
  String get cancel;
  String get saving;
  String get somethingWentWrong;
  String get noContact;
  String get noContactTryAgain;
  String get noContactTrying;

  // Around every page

  String get noSuchPage;
  String get toTheBoxes;
  String get sourceCode;
  String madeBy(String name);

  // The list of boxes

  String get boxes;
  String get boxesIntro;
  String get noBoxesToShow;
  String get noCamera;

  // A box with its video

  String get noSuchBox;
  String get boxHasNoCamera;

  /// On top of video that is live.
  String get live;
  String get connecting;
  String get paused;
  String get signalLost;
  String get offline;
  String get turnSoundOn;
  String get turnSoundOff;
  String get pause;
  String get resume;
  String get fullscreen;
  String get exitFullscreen;
  String get chooseCamera;
  String showLarge(String camera);

  /// After the name of a camera.
  String get isOffline;
  String get isMoving;
  String get smallWindow;
  String get smallWindowForOther;
  String get smallWindowForMany;
  String get smallWindowOff;
  String watchingNow(int viewers);
  String get somethingMoves;
  String offlineSince(String when);
  String get noVideoSoFar;
  String lastPicture(String when);

  // The pictures of a box

  String get pictures;
  String get last20;
  String get last5Hours;
  String get movement;
  String get noPictures;
  String get noPicturesLast5Hours;
  String get noMovement;
  String get videoClips;
  String get noClips;
  String get picturesFailed;
  String get showMore;
  String get close;
  String get previousPicture;
  String get nextPicture;
  String pictureTaken(String when);
  String showPictureTaken(String when);
  String get deletePicture;
  String deletePictureTaken(String when);
  String confirmDeletePicture(String when);
  String get pictureNotDeleted;
  String get previousClip;
  String get nextClip;
  String clipFrom(String when);
  String showClipFrom(String when);
  String get deleteClip;
  String deleteClipFrom(String when);
  String confirmDeleteClip(String when);
  String get clipNotDeleted;

  /// For example because the browser does not know the video format.
  String get clipNotPlayed;

  /// The length of a clip in little space.
  String shortSeconds(int seconds);
  String get signInAgain;

  // What has happened in a box

  String get diary;

  /// How much is new since the visitor last opened the diary.
  String newInDiary(int count);
  String get diaryEmpty;
  String get addToDiary;
  String get editDiary;
  String get whatHappened;
  String get diaryText;
  String get diaryTextExample;
  String get diaryTextHint;
  String get saveDiary;
  String get deleteFromDiary;
  String get change;
  String get showDay;
  String diaryKind(DiaryKind kind);
  String confirmDeleteFromDiary(String name, String when);

  // Earlier days in a box

  String get dayByDay;
  String get day;
  String get previousDay;
  String get nextDay;
  String get dayFailed;
  String get nothingSaved;
  String get noPicturesThisDay;
  String get playDay;
  String get timeOfDay;

  /// Above the chart.
  String get movementPerHour;

  /// Movement during a whole day. The hour with most of it is [from]–[to].
  String movementThisDay({required int minutes, required String from, required String to});
  String get noMovementThisDay;
  String get movementNotWatched;
  String get hour;
  String get minutesWithMovement;

  /// A number of minutes in little space.
  String shortMinutes(int minutes);

  /// For an hour when the camera was probably off.
  String get unknownHour;
  String get unknownHours;
  String get showAsTable;

  // Signing in

  String get signIn;
  String get signInIntro;
  String get signingIn;
  String get email;
  String get password;
  String get wrongLogin;
  String get tooManyAttempts;

  // The admin page

  String get manage;
  String get signOut;
  String get tabBoxes;
  String get tabSettings;
  String get notAnAdmin;
  String get videoServerAway;
  String get manageIntro;
  String get noBoxesYet;
  String get addBox;
  String get editBox;
  String get visibleToAll;
  String get seeThePage;
  String get hiddenFromVisitors;
  String camerasInBox(int count);
  String get visitorsCanSwitch;
  String get noCameraYet;
  String get addCamera;
  String get addAnotherCamera;
  String addCameraTo(String box);
  String get editCamera;
  String get cameraPaused;

  /// What a camera does now. [moving] is null when it does not look for movement.
  String cameraSends({required bool sound, required bool? moving});
  String cameraOffline(String when);
  String get cameraNoVideoYet;

  // The form for a box

  String get newBox;
  String get aboutBox;
  String get forVisitors;
  String get picturesAbout;
  String get videoClipsAbout;
  String get boxName;
  String get boxNameExample;
  String get place;
  String get placeExample;
  String get placeHint;
  String get description;
  String get descriptionExample;
  String get webAddress;
  String webAddressHint(String address);
  String get showToAll;
  String get showToAllHint;
  String get showDayByDay;
  String get showDayByDayHint;
  String get filmInterval;
  String get filmIntervalHint;

  /// One of the choices, with how long the film from a whole day is.
  String filmChoice(int minutes, int seconds);

  /// Pictures are taken every [minutes], or only of movement if it is null.
  String filmHasFewer(int? minutes);
  String get takePicturesOfMovement;
  String get takePicturesOfMovementHint;

  /// Names of cameras that give no pictures or clips of movement.
  String camerasNotWatching(List<String> names);
  String get recordClips;
  String get recordClipsHint;
  String get longestClip;
  String get longestClipHint;
  String get timeBetweenClips;
  String get timeBetweenClipsHint;
  String get keepClipsFor;
  String get saveAndAddCamera;
  String get saveBox;
  String get deleteBox;
  String confirmDeleteBox(String name);
  String get boxNotSaved;
  String get boxNotDeleted;

  // The form for a camera

  String get newCamera;
  String get camera;
  String get cameraName;
  String get cameraNameExample;
  String get cameraInUse;
  String get cameraInUseHint;
  String get connection;
  String get cameraAddress;
  String get cameraAddressHint;
  String get username;
  String get passwordIsSaved;
  String get findVideo;
  String get finding;
  String get testConnection;
  String get testing;
  String get sound;
  String get sendSound;
  String get sendSoundHint;
  String get movementAbout;
  String get watchMovement;
  String get watchMovementHint;
  String get sensitivity;
  String get sensitivityVeryHigh;
  String get sensitivityHigh;
  String get sensitivityMedium;
  String get sensitivityLow;
  String sensitivityOwn(String percent);
  String get enoughMovement;
  String get tooLittleMovement;
  String get smallVideo;
  String get smallVideoHint;

  /// How it goes with the small video. Null when there is nothing to tell.
  String? smallVideoNow(DetectorVideo use);
  String get saveCamera;
  String get deleteCamera;
  String get deleting;
  String confirmDeleteCamera(String name);

  /// Why the camera did not say which videos it has.
  String findProblem(CameraProblem problem);
  String get foundOneVideo;
  String get foundManyVideos;
  String get smallVideoFilledIn;
  String get preferH264;
  String pictureRate(int perSecond);

  /// Why no picture came from the camera.
  String testProblem(CameraProblem problem);
  String get testPicture;
  String cameraWorks({required String size, required String format});
  String formatNotPlayed(String format);
  String get soundIsSent;
  String get soundIsNotSent;
  String get cameraHasNoSound;
  String get smallVideoWorks;
  String smallVideoProblem(CameraProblem problem);

  // The settings

  String get settingsIntro;
  String get takeRegularly;
  String get takeRegularlyHint;
  String get timeBetween;
  String get minutes;
  String get timeBetweenMovement;
  String get seconds;
  String get timeBetweenMovementHint;
  String get keepAllFor;
  String get days;
  String get whenOlder;
  String get keepHourlyForever;
  String get keepHourlyForDays;
  String get deleteOlder;
  String get keepHourlyFor;
  String get moreDays;
  String storage({required int pictures, required String size, required String oldest});
  String get storagePlace;
  String cannotSavePictures(String problem);
  String get movingPictures;
  String get folder;
  String get folderHint;
  String get dockerQuestion;
  String get dockerIntro;
  String get dockerMakeFolder;
  String get dockerMount;
  String get dockerKubernetes;
  String get dockerEnterPath;
  String get alerts;
  String get sendAlerts;
  String get sendAlertsHint;
  String get alertEmail;
  String get smtpHost;
  String get smtpHostHint;
  String get smtpSecurity;
  String mailSecurity(MailSecurity security);
  String get smtpPort;
  String get smtpUsername;
  String get smtpUsernameHint;
  String get smtpPasswordHint;
  String get alertSender;
  String get alertSenderHint;
  String get alertLanguage;
  String get diskLimit;
  String get diskLimitHint;

  /// How much is free on the disk with the pictures.
  String freeSpace(String size);
  String get testAlert;
  String get sendingAlert;
  String get alertSent;
  String alertProblem(AlertProblem problem);

  /// Shown when the last alert did not get through.
  String lastAlertFailed(String problem);
  String get saveSettings;
  String get settingsSaved;
  String get numbersNeeded;
  String get confirmKeepLess;
  String get changePassword;
  String get changePasswordIntro;
  String get currentPassword;
  String get newPassword;
  String get newPasswordHint;
  String get newPasswordAgain;
  String get passwordsDiffer;
  String get passwordChanged;

  // What the server refuses

  /// Why [problem] stops something from being saved. It can be about [value], or
  /// about a number that must be from [lowest] to [highest].
  String inputProblem(InputProblem problem, {String value = '', String lowest = '', String highest = ''});

  String refusal(InvalidInputException refused) => inputProblem(
    refused.problem,
    value: refused.value ?? '',
    lowest: number(refused.lowest ?? 0),
    highest: number(refused.highest ?? 0),
  );
}
