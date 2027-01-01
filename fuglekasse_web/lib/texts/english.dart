import 'package:fuglekasse_client/fuglekasse_client.dart';

import 'texts.dart';

class EnglishTexts extends Texts {
  const EnglishTexts();

  @override
  List<String> get codes => const ['en'];
  @override
  String get name => 'English';
  @override
  String get language => 'Language';

  static const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'June', 'July', 'Aug', 'Sept', 'Oct', 'Nov', 'Dec'];

  @override
  String date(DateTime date, {required bool withYear}) =>
      '${date.day} ${_months[date.month - 1]}${withYear ? ' ${date.year}' : ''}';
  @override
  String get at => 'at';
  @override
  String get decimalSign => '.';

  @override
  String get loading => 'Loading…';
  @override
  String get tryAgain => 'Try again';
  @override
  String get cancel => 'Cancel';
  @override
  String get saving => 'Saving…';
  @override
  String get somethingWentWrong => 'Something went wrong. Try again.';
  @override
  String get noContact => 'Cannot reach the server.';
  @override
  String get noContactTryAgain => 'Cannot reach the server. Try again.';
  @override
  String get noContactTrying => 'Cannot reach the server. Trying again…';

  @override
  String get noSuchPage => 'This page does not exist';
  @override
  String get toTheBoxes => 'Go to the bird boxes';
  @override
  String get sourceCode => 'Source code on GitHub';
  @override
  String madeBy(String name) => 'Made with ❤️ by $name';

  @override
  String get boxes => 'Bird boxes';
  @override
  String get boxesIntro => 'See what is happening in the boxes right now. Choose a box for larger video and pictures.';
  @override
  String get noBoxesToShow => 'There are no boxes to show yet.';
  @override
  String get noCamera => 'No camera';

  @override
  String get noSuchBox => 'This box does not exist, or it is not open to visitors.';
  @override
  String get boxHasNoCamera => 'The box has no camera right now.';
  @override
  String get live => 'Live';
  @override
  String get connecting => 'Connecting…';
  @override
  String get paused => 'Paused';
  @override
  String get signalLost => 'Lost the signal, trying again…';
  @override
  String get offline => 'Offline';
  @override
  String get turnSoundOn => 'Turn sound on';
  @override
  String get turnSoundOff => 'Turn sound off';
  @override
  String get pause => 'Pause';
  @override
  String get resume => 'Resume';
  @override
  String get fullscreen => 'Full screen';
  @override
  String get exitFullscreen => 'Exit full screen';
  @override
  String get chooseCamera => 'Choose camera';
  @override
  String showLarge(String camera) => 'Show $camera large';
  @override
  String get isOffline => 'offline';
  @override
  String get isMoving => 'movement';
  @override
  String get smallWindow => 'Picture in picture';
  @override
  String get smallWindowForOther => 'Shows the other camera in a small window. Tap it to switch.';
  @override
  String get smallWindowForMany => 'Shows one more camera in a small window. Tap it to switch.';
  @override
  String get smallWindowOff => 'Off';
  @override
  String watchingNow(int viewers) => '$viewers watching now';
  @override
  String get somethingMoves => 'Something is moving';
  @override
  String offlineSince(String when) =>
      'The camera is offline, last seen $when. The video starts by itself when it is back.';
  @override
  String get noVideoSoFar => 'The camera has not sent any video yet.';
  @override
  String lastPicture(String when) => 'The last picture, taken $when';

  @override
  String get pictures => 'Pictures';
  @override
  String get last20 => 'Last 20';
  @override
  String get last5Hours => 'Last 5 hours';
  @override
  String get movement => 'Movement';
  @override
  String get noPictures => 'There are no pictures yet.';
  @override
  String get noPicturesLast5Hours => 'No pictures were taken in the last 5 hours.';
  @override
  String get noMovement => 'No movement has been detected yet.';
  @override
  String get videoClips => 'Video clips';
  @override
  String get noClips => 'There are no video clips yet. They are made when something moves.';
  @override
  String get picturesFailed => 'Could not get the pictures.';
  @override
  String get showMore => 'Show more';
  @override
  String get close => 'Close';
  @override
  String get previousPicture => 'Previous picture';
  @override
  String get nextPicture => 'Next picture';
  @override
  String pictureTaken(String when) => 'Picture taken $when';
  @override
  String showPictureTaken(String when) => 'Show picture taken $when';
  @override
  String get deletePicture => 'Delete the picture';
  @override
  String deletePictureTaken(String when) => 'Delete picture taken $when';
  @override
  String confirmDeletePicture(String when) => 'Do you want to delete the picture taken $when? This cannot be undone.';
  @override
  String get pictureNotDeleted => 'The picture was not deleted. Try again.';
  @override
  String get previousClip => 'Previous clip';
  @override
  String get nextClip => 'Next clip';
  @override
  String clipFrom(String when) => 'Video clip from $when';
  @override
  String showClipFrom(String when) => 'Show video clip from $when';
  @override
  String get deleteClip => 'Delete the clip';
  @override
  String deleteClipFrom(String when) => 'Delete video clip from $when';
  @override
  String confirmDeleteClip(String when) => 'Do you want to delete the video clip from $when? This cannot be undone.';
  @override
  String get clipNotDeleted => 'The clip was not deleted. Try again.';
  @override
  String get clipNotPlayed => 'The browser could not play the clip.';
  @override
  String shortSeconds(int seconds) => '$seconds s';
  @override
  String get signInAgain => 'You are no longer signed in. Sign in again.';

  @override
  String get diary => 'Diary';
  @override
  String newInDiary(int count) => '$count new';
  @override
  String get diaryEmpty =>
      'Nothing is noted yet. Open a picture or clip below and choose “$addToDiary”, for example for the first egg.';
  @override
  String get addToDiary => 'Add to the diary';
  @override
  String get editDiary => 'Edit the diary';
  @override
  String get whatHappened => 'What happened';
  @override
  String get diaryText => 'Text';
  @override
  String get diaryTextExample => 'for example: Two blue tits looked inside';
  @override
  String get diaryTextHint => 'Can be empty. The picture is kept for as long as it is in the diary.';
  @override
  String get saveDiary => 'Save';
  @override
  String get deleteFromDiary => 'Delete from the diary';
  @override
  String get change => 'Edit';
  @override
  String get showDay => 'Show the day';
  @override
  String diaryKind(DiaryKind kind) => switch (kind) {
    DiaryKind.nest => 'Nest building',
    DiaryKind.firstEgg => 'First egg',
    DiaryKind.eggs => 'More eggs',
    DiaryKind.hatched => 'Hatching',
    DiaryKind.fledged => 'The young have left',
    DiaryKind.visit => 'Visit',
    DiaryKind.other => 'Something else',
  };
  @override
  String confirmDeleteFromDiary(String name, String when) =>
      'Do you want to delete “$name” ($when) from the diary? The picture is not deleted now, but when it gets old, like other pictures. This cannot be undone.';

  @override
  String get dayByDay => 'Day by day';
  @override
  String get day => 'Day';
  @override
  String get previousDay => 'The day before';
  @override
  String get nextDay => 'The day after';
  @override
  String get dayFailed => 'Could not get this day.';
  @override
  String get nothingSaved => 'Nothing is saved from this day.';
  @override
  String get noPicturesThisDay => 'No pictures are saved from this day.';
  @override
  String get playDay => 'Play the day';
  @override
  String get timeOfDay => 'Time of day';
  @override
  String get movementPerHour => 'Minutes with movement in each hour';
  @override
  String movementThisDay({required int minutes, required String from, required String to}) =>
      'Something moved in ${minutes == 1 ? '1 minute' : '$minutes different minutes'}, most between $from and $to.';
  @override
  String get noMovementThisDay => 'Nothing moved this day.';
  @override
  String get movementNotWatched => 'This camera does not look for movement.';
  @override
  String get hour => 'Hour';
  @override
  String get minutesWithMovement => 'Minutes with movement';
  @override
  String shortMinutes(int minutes) => '$minutes min';
  @override
  String get unknownHour => 'No pictures';
  @override
  String get unknownHours => 'Gray hours have no pictures. The camera was probably off.';
  @override
  String get showAsTable => 'Show as a table';

  @override
  String get signIn => 'Sign in';
  @override
  String get signInIntro => 'Only for the owner of the boxes. You do not need to sign in to watch.';
  @override
  String get signingIn => 'Signing in…';
  @override
  String get email => 'Email';
  @override
  String get password => 'Password';
  @override
  String get wrongLogin => 'Wrong email or password.';
  @override
  String get tooManyAttempts => 'Too many attempts. Wait a few minutes and try again.';

  @override
  String get manage => 'Manage';
  @override
  String get signOut => 'Sign out';
  @override
  String get tabBoxes => 'Boxes';
  @override
  String get tabSettings => 'Settings';
  @override
  String get notAnAdmin => 'This account cannot manage the bird boxes.';
  @override
  String get videoServerAway => 'The video server does not answer, so no cameras work right now.';
  @override
  String get manageIntro => 'Each box has its own page for visitors. The camera that films it belongs inside the box.';
  @override
  String get noBoxesYet => 'You have no boxes yet.';
  @override
  String get addBox => 'Add box';
  @override
  String get editBox => 'Edit box';
  @override
  String get visibleToAll => 'Visible to everyone';
  @override
  String get seeThePage => 'See the page';
  @override
  String get hiddenFromVisitors => 'Hidden from visitors';
  @override
  String camerasInBox(int count) => count > 1 ? 'Cameras in this box' : 'Camera in this box';
  @override
  String get visitorsCanSwitch => 'Visitors can switch between the cameras, and see their names.';
  @override
  String get noCameraYet => 'There is no camera here yet, so the box has no video to show.';
  @override
  String get addCamera => 'Add camera';
  @override
  String get addAnotherCamera => 'Add another camera';
  @override
  String addCameraTo(String box) => 'Add camera to $box';
  @override
  String get editCamera => 'Edit camera';
  @override
  String get cameraPaused => 'Paused';
  @override
  String cameraSends({required bool sound, required bool? moving}) => [
    sound ? 'Sends video with sound' : 'Sends video',
    if (moving == null) 'does not look for movement' else if (moving) 'something is moving',
  ].join(', ');
  @override
  String cameraOffline(String when) => 'Offline, last seen $when';
  @override
  String get cameraNoVideoYet => 'No video yet';

  @override
  String get newBox => 'New box';
  @override
  String get aboutBox => 'About the box';
  @override
  String get forVisitors => 'For visitors';
  @override
  String get picturesAbout => 'When pictures are taken, and how long they are kept. For all cameras in the box.';
  @override
  String get videoClipsAbout => 'Short films in addition to the pictures. They need much more space.';
  @override
  String get boxName => 'Name';
  @override
  String get boxNameExample => 'For example Blue tits in the garden';
  @override
  String get place => 'Place';
  @override
  String get placeExample => 'For example Eastern Norway';
  @override
  String get placeHint => 'Shown to visitors. Only enter a rough area, not the address.';
  @override
  String get description => 'Description';
  @override
  String get descriptionExample => 'For example which bird lives here';
  @override
  String get webAddress => 'Web address';
  @override
  String webAddressHint(String address) => 'The page of the box will be $address';
  @override
  String get showToAll => 'Show the box to everyone';
  @override
  String get showToAllHint =>
      'Everyone who opens the web page can see video and pictures. Without this, only you see them, when you are signed in.';
  @override
  String get showDayByDay => 'Show “$dayByDay”';
  @override
  String get showDayByDayHint => 'Visitors can play a day as a time-lapse, and see a chart of when something moved.';
  @override
  String get filmInterval => 'Pictures in the film';
  @override
  String get filmIntervalHint =>
      'The length of the film is for a whole day. A longer film needs more bandwidth: '
      'with a picture every minute, it can be more than 50 MB for each one who watches it.';
  @override
  String filmChoice(int minutes, int seconds) {
    final every = minutes == 1 ? 'Every minute' : 'Every $minutes minutes';
    final length = switch (seconds.toDouble() / 60) {
      < 0.9 => '$seconds seconds',
      < 1.5 => '1 minute',
      final long => '${long.round()} minutes',
    };
    return '$every · $length';
  }

  @override
  String filmHasFewer(int? minutes) => minutes == null
      ? 'The film gets fewer pictures than this, since they are only taken when something moves. Change that under “$pictures”.'
      : 'The film gets fewer pictures than this, since they are only taken every $minutes minutes and when something moves. '
            'Change that under “$pictures”.';
  @override
  String get takePicturesOfMovement => 'Take pictures when something moves';
  @override
  String get takePicturesOfMovementHint => 'The pictures are marked “$isMoving” on the page of the box.';
  @override
  String camerasNotWatching(List<String> names) => names.length == 1
      ? '${names.single} does not look for movement. Turn it on under “$editCamera”.'
      : '${names.join(', ')} do not look for movement. Turn it on under “$editCamera”.';
  @override
  String get recordClips => 'Save video clips when something moves';
  @override
  String get recordClipsHint =>
      'The clips have no sound, and start a few seconds before the movement. A clip of 20 seconds often uses 5–20 MB. '
      'None are made when the disk has too little space left, see “$tabSettings”.';
  @override
  String get longestClip => 'A clip can last for';
  @override
  String get longestClipHint => 'The clip ends sooner if the movement does.';
  @override
  String get timeBetweenClips => 'Time between clips';
  @override
  String get timeBetweenClipsHint => 'For each camera. Without this, a bird that stays in the box could fill the disk.';
  @override
  String get keepClipsFor => 'Keep the clips for';
  @override
  String get saveAndAddCamera => 'Save and add camera';
  @override
  String get saveBox => 'Save box';
  @override
  String get deleteBox => 'Delete box';
  @override
  String confirmDeleteBox(String name) =>
      'Do you want to delete “$name” with its cameras, pictures and video clips? This cannot be undone.';
  @override
  String get boxNotSaved => 'The box was not saved. Try again.';
  @override
  String get boxNotDeleted => 'The box was not deleted. Try again.';

  @override
  String get newCamera => 'New camera';
  @override
  String get camera => 'The camera';
  @override
  String get cameraName => 'Camera name';
  @override
  String get cameraNameExample => 'For example Roof';
  @override
  String get cameraInUse => 'The camera is in use';
  @override
  String get cameraInUseHint => 'Without this, the camera is paused: no video and no new pictures.';
  @override
  String get connection => 'Connection';
  @override
  String get cameraAddress => 'Camera address';
  @override
  String get cameraAddressHint =>
      'Enter the IP address, and the username and password below, and choose “$findVideo”. '
      'You can also enter the full RTSP address from the manual, without the username and password.';
  @override
  String get username => 'Username';
  @override
  String get passwordIsSaved => 'The password is saved. Leave the field empty to keep it.';
  @override
  String get findVideo => 'Find video';
  @override
  String get finding => 'Searching…';
  @override
  String get testConnection => 'Test the connection';
  @override
  String get testing => 'Testing…';
  @override
  String get sound => 'Sound';
  @override
  String get sendSound => 'Send sound to visitors';
  @override
  String get sendSoundHint =>
      'Without this, the server only gets the picture, and nobody can hear the camera. '
      'Remember that it can pick up people talking nearby.';
  @override
  String get movementAbout => 'What is saved when something moves is chosen for the box.';
  @override
  String get watchMovement => 'Look for movement';
  @override
  String get watchMovementHint =>
      'Without this, the camera gives no pictures or video clips of movement, and the box does not show when something happens.';
  @override
  String get sensitivity => 'Sensitivity';
  @override
  String get sensitivityVeryHigh => 'Very high: also small movements, but can react for no reason';
  @override
  String get sensitivityHigh => 'High: suits most (recommended)';
  @override
  String get sensitivityMedium => 'Medium: only clear movements';
  @override
  String get sensitivityLow => 'Low: only large movements';
  @override
  String sensitivityOwn(String percent) => 'Custom: $percent% of the picture';
  @override
  String get enoughMovement =>
      'In the last minute there was enough movement to react to. '
      'If nothing happened in front of the camera, choose a lower sensitivity.';
  @override
  String get tooLittleMovement =>
      'In the last minute there was too little movement to react to. '
      'If a bird was there, choose a higher sensitivity.';
  @override
  String get smallVideo => 'Address of the small video';
  @override
  String get smallVideoHint =>
      'Most cameras also send a small video. Looking for movement in that one gives the server much less to do. '
      'Live video, pictures and clips still use the large one. '
      'Choose “$findVideo” above to get the address, or leave the field empty.';
  @override
  String? smallVideoNow(DetectorVideo use) => switch (use) {
    DetectorVideo.large => null,
    DetectorVideo.small => 'The small video is in use now.',
    DetectorVideo.largeSmallFailed =>
      'The small video did not work, so the large one is in use. The small one is tried again within an hour. '
          'Check the address with “$testConnection”.',
    DetectorVideo.largeFewKeyFrames =>
      'The large video is in use, since it has too few key frames to take pictures from in another way. '
          'In the camera\'s own settings, choose a key frame (I-frame) at least every 5 seconds.',
  };
  @override
  String get saveCamera => 'Save camera';
  @override
  String get deleteCamera => 'Delete camera';
  @override
  String get deleting => 'Deleting…';
  @override
  String confirmDeleteCamera(String name) =>
      'Do you want to delete the camera “$name” and all pictures and video clips from it? This cannot be undone.';
  @override
  String findProblem(CameraProblem problem) => switch (problem) {
    CameraProblem.unreachable =>
      'Did not find the camera with ONVIF. Check the address, and that ONVIF is turned on in the '
          'camera\'s own settings. You can also enter the full RTSP address yourself.',
    CameraProblem.unauthorized => 'The camera did not accept the username and password.',
    _ => 'The camera answers, but does not say which video it has. Enter the full RTSP address yourself.',
  };
  @override
  String get foundOneVideo => 'The camera has one video, and the address is filled in.';
  @override
  String get foundManyVideos => 'Choose the video to show. A large one is sharpest. A small one uses less bandwidth.';
  @override
  String get smallVideoFilledIn => 'The small video is filled in under “$watchMovement”.';
  @override
  String get preferH264 => 'Choose H.264 if you can. Many browsers cannot play other formats.';
  @override
  String pictureRate(int perSecond) => '$perSecond pictures/s';
  @override
  String testProblem(CameraProblem problem) => switch (problem) {
    CameraProblem.unreachable =>
      'Nothing answers at this address. Check the address, and that the camera is turned on.',
    CameraProblem.unauthorized => 'The camera did not accept the username and password.',
    CameraProblem.notFound => 'The camera answers, but has no video here. Check the last part of the address.',
    CameraProblem.noVideo => 'The camera answers, but no picture came. Try again.',
  };
  @override
  String get testPicture => 'Test picture from the camera';
  @override
  String cameraWorks({required String size, required String format}) =>
      'The camera works. The picture is $size, and the video format is $format.';
  @override
  String formatNotPlayed(String format) =>
      'Many browsers cannot play $format. Choose H.264 in the camera\'s own settings.';
  @override
  String get soundIsSent => 'The camera sends sound, and visitors can hear it. It can pick up people talking nearby.';
  @override
  String get soundIsNotSent => 'The camera has sound, but it is not sent to visitors.';
  @override
  String get cameraHasNoSound => 'The camera sends no sound. It may be turned off in the camera\'s own settings.';
  @override
  String get smallVideoWorks => 'The small video works too.';
  @override
  String smallVideoProblem(CameraProblem problem) => 'The small video does not work. ${testProblem(problem)}';

  @override
  String get settingsIntro => 'Common to all boxes. What is about one box or one camera is chosen under “$tabBoxes”.';
  @override
  String get takeRegularly => 'Take pictures regularly';
  @override
  String get takeRegularlyHint => 'Also when nothing happens in the box.';
  @override
  String get timeBetween => 'Time between pictures';
  @override
  String get minutes => 'minutes';
  @override
  String get timeBetweenMovement => 'Time between pictures when something moves';
  @override
  String get seconds => 'seconds';
  @override
  String get timeBetweenMovementHint =>
      'The first picture is taken at once. If the movement lasts longer than this, more are taken.';
  @override
  String get keepAllFor => 'Keep all pictures for';
  @override
  String get days => 'days';
  @override
  String get whenOlder => 'When pictures get older than that';
  @override
  String get keepHourlyForever => 'Keep one picture per hour forever';
  @override
  String get keepHourlyForDays => 'Keep one picture per hour for a while, then delete the rest';
  @override
  String get deleteOlder => 'Delete them';
  @override
  String get keepHourlyFor => 'Keep one picture per hour for';
  @override
  String get moreDays => 'more days';
  @override
  String get storagePlace => 'Storage';
  @override
  String storage({required int pictures, required String size, required String oldest}) =>
      '${pictures == 1 ? '1 picture is' : '$pictures pictures are'} saved now. The oldest was taken $oldest. '
      'Pictures and video clips use $size in total.';
  @override
  String cannotSavePictures(String problem) => 'Pictures cannot be saved now. $problem';
  @override
  String get movingPictures =>
      'The pictures are being moved to the new folder. They can be seen as usual in the meantime.';
  @override
  String get folder => 'Folder on the server';
  @override
  String get folderHint =>
      'Leave the field empty to use the standard folder. If you choose a new folder, your pictures are moved there.';
  @override
  String get dockerQuestion => 'Does the server run in Docker or Kubernetes?';
  @override
  String get dockerIntro =>
      'Then the server only sees folders that are mounted in the container. '
      'Without a mount, the pictures are lost when the container is replaced.';
  @override
  String get dockerMakeFolder =>
      'Make a folder on the machine, for example /mnt/disk/fuglekasse. The server must be allowed to write to it.';
  @override
  String get dockerMount => 'Mount the folder in the container, and restart the container. In Docker Compose:';
  @override
  String get dockerKubernetes => 'In Kubernetes, use a volume with mountPath: $exampleFolder.';
  @override
  String get dockerEnterPath =>
      'Enter the path after the colon in the field above, here $exampleFolder. '
      'That is the one the server sees, not the path on the machine.';
  @override
  String get alerts => 'Alerts by email';
  @override
  String get sendAlerts => 'Send me alerts';
  @override
  String get sendAlertsHint =>
      'You get an email when a camera has sent no video for 10 minutes, when it works again, '
      'and when the disk is getting full.';
  @override
  String get alertEmail => 'Send them to';
  @override
  String get smtpHost => 'Mail server (SMTP)';
  @override
  String get smtpHostHint => 'The one your email provider has for sending, for example smtp.gmail.com.';
  @override
  String get smtpSecurity => 'Encryption';
  @override
  String mailSecurity(MailSecurity security) => switch (security) {
    MailSecurity.startTls => 'STARTTLS (most common)',
    MailSecurity.tls => 'SSL/TLS',
    MailSecurity.none => 'None, only for a server on your own network',
  };
  @override
  String get smtpPort => 'Port';
  @override
  String get smtpUsername => 'Username for the mail server';
  @override
  String get smtpUsernameHint => 'Often your email address. Leave it empty if the server needs no login.';
  @override
  String get smtpPasswordHint => 'Gmail and some others need an app password, which you make in your account there.';
  @override
  String get alertSender => 'Send them from';
  @override
  String get alertSenderHint => 'Leave it empty to use the address you sign in to the mail server with.';
  @override
  String get alertLanguage => 'Language of the alerts';
  @override
  String get diskLimit => 'Least free space on the disk';
  @override
  String get diskLimitHint => 'With less than this, no video clips are made, and you get an alert if they are on.';
  @override
  String freeSpace(String size) => 'It has $size left now.';
  @override
  String get testAlert => 'Send a test alert';
  @override
  String get sendingAlert => 'Sending …';
  @override
  String get alertSent => 'The test alert is sent. Check that you get it, and then save the settings.';
  @override
  String alertProblem(AlertProblem problem) => switch (problem) {
    AlertProblem.unreachable => 'The mail server does not answer. Check its name and the port.',
    AlertProblem.notSecure =>
      'No secure connection to the mail server. Check its name, the encryption and the port: '
          'STARTTLS often uses 587, and SSL/TLS 465.',
    AlertProblem.unauthorized => 'The mail server did not accept the username and password.',
    AlertProblem.rejected =>
      'The mail server did not accept the email. Check the addresses it is sent to and from. '
          'The log of the server says why.',
  };
  @override
  String lastAlertFailed(String problem) => 'The last alert could not be sent. $problem';
  @override
  String get saveSettings => 'Save settings';
  @override
  String get settingsSaved => 'The settings are saved.';
  @override
  String get numbersNeeded => 'Enter a whole number, at least 1, in every field.';
  @override
  String get confirmKeepLess =>
      'Pictures and video clips that are older than you have now chosen are deleted at once. This cannot be undone. '
      'Do you want to continue?';
  @override
  String get changePassword => 'Change password';
  @override
  String get changePasswordIntro => 'The one you sign in to this page with. Your other devices are signed out.';
  @override
  String get currentPassword => 'Current password';
  @override
  String get newPassword => 'New password';
  @override
  String get newPasswordHint => 'At least 12 characters.';
  @override
  String get newPasswordAgain => 'New password again';
  @override
  String get passwordsDiffer => 'The two new passwords are not the same.';
  @override
  String get passwordChanged => 'The password is changed.';

  @override
  String inputProblem(InputProblem problem, {String value = '', String lowest = '', String highest = ''}) {
    String outOfRange(String name, String unit) => '“$name” must be from $lowest to $highest $unit.';
    return switch (problem) {
      InputProblem.boxGone => 'This box no longer exists.',
      InputProblem.cameraGone => 'This camera no longer exists.',
      InputProblem.boxNameMissing => 'The box must have a name.',
      InputProblem.slugInvalid =>
        'The web address can only have small letters from a to z, digits, and single hyphens between them.',
      InputProblem.slugTaken => 'Another box already uses the web address “$value”.',
      InputProblem.cameraNameMissing => 'The camera must have a name.',
      InputProblem.motionLimitOutOfRange => 'The limit for movement must be from $lowest to $highest percent.',
      InputProblem.sourceUrlInvalid =>
        'The address must look like this: rtsp://192.168.1.20:554/stream1. '
            'Choose “$findVideo” if you only have the IP address.',
      InputProblem.loginInSourceUrl => 'Enter the username and password in their own fields, not in the address.',
      InputProblem.smallVideoElsewhere =>
        'The small video must come from the same camera as the large one, so both addresses must have the same IP address.',
      InputProblem.cameraHostInvalid => 'Enter the IP address of the camera, for example 192.168.1.20.',
      InputProblem.cameraPasswordNeeded => 'Enter the password of the camera again, since the address has changed.',
      InputProblem.pictureIntervalOutOfRange => outOfRange(timeBetween, minutes),
      InputProblem.clipSecondsOutOfRange => outOfRange(longestClip, seconds),
      InputProblem.clipPauseOutOfRange => outOfRange(timeBetweenClips, minutes),
      InputProblem.keepClipsOutOfRange => outOfRange(keepClipsFor, days),
      InputProblem.motionIntervalOutOfRange => outOfRange(timeBetweenMovement, seconds),
      InputProblem.keepAllDaysOutOfRange => outOfRange(keepAllFor, days),
      InputProblem.keepHourlyDaysOutOfRange => outOfRange(keepHourlyFor, days),
      InputProblem.folderPathNotFull => 'Enter the full path of the folder, for example $exampleFolder.',
      InputProblem.folderNotFound =>
        'The folder “$value” does not exist where the server runs. '
            'In Docker, the folder must be mounted in the container, and you must enter '
            'the path inside the container, not the path on the machine.',
      InputProblem.folderNotWritable =>
        'The server may not save in the folder “$value”. '
            'Check that it is allowed to write there, and that the disk is not full.',
      InputProblem.picturesStillMoving =>
        'The pictures are still being moved after the last change. Wait until that is done before you choose a new folder.',
      InputProblem.emailInvalid =>
        value.isEmpty ? 'Enter the email address that alerts are sent to.' : '“$value” is not an email address.',
      InputProblem.smtpHostInvalid => 'Enter the name of the mail server, for example smtp.gmail.com.',
      InputProblem.smtpPortOutOfRange => 'The port must be from $lowest to $highest.',
      InputProblem.smtpPasswordNeeded =>
        'Enter the password for the mail server. It is also needed again when you change the server.',
      InputProblem.diskAlertOutOfRange => outOfRange(diskLimit, 'GB'),
      InputProblem.pictureGone => 'The picture or clip has been deleted.',
      InputProblem.diaryEntryGone => 'This is no longer in the diary.',
      InputProblem.diaryNoteTooLong => 'The text can have at most $highest characters.',
      InputProblem.currentPasswordWrong => 'The current password is wrong.',
      InputProblem.tooManyPasswords => 'Too many wrong passwords. Wait a few minutes and try again.',
      InputProblem.newPasswordTooShort => 'The new password must have at least $lowest characters.',
    };
  }
}
