import 'package:fuglekasse_client/fuglekasse_client.dart';

import 'texts.dart';

class NorwegianTexts extends Texts {
  const NorwegianTexts();

  @override
  List<String> get codes => const ['nb', 'no', 'nn'];
  @override
  String get name => 'Norsk';
  @override
  String get language => 'Språk';

  static const _months = [
    'jan.',
    'feb.',
    'mars',
    'april',
    'mai',
    'juni',
    'juli',
    'aug.',
    'sep.',
    'okt.',
    'nov.',
    'des.',
  ];

  @override
  String date(DateTime date, {required bool withYear}) =>
      '${date.day}. ${_months[date.month - 1]}${withYear ? ' ${date.year}' : ''}';
  @override
  String get at => 'kl.';
  @override
  String get decimalSign => ',';

  @override
  String get loading => 'Laster…';
  @override
  String get tryAgain => 'Prøv igjen';
  @override
  String get cancel => 'Avbryt';
  @override
  String get saving => 'Lagrer…';
  @override
  String get somethingWentWrong => 'Noe gikk galt. Prøv igjen.';
  @override
  String get noContact => 'Får ikke kontakt med serveren.';
  @override
  String get noContactTryAgain => 'Får ikke kontakt med serveren. Prøv igjen.';
  @override
  String get noContactTrying => 'Får ikke kontakt med serveren. Prøver igjen…';

  @override
  String get noSuchPage => 'Denne siden finnes ikke';
  @override
  String get toTheBoxes => 'Gå til fuglekassene';
  @override
  String get sourceCode => 'Kildekode på GitHub';
  @override
  String madeBy(String name) => 'Laget med ❤️ av $name';

  @override
  String get boxes => 'Fuglekasser';
  @override
  String get boxesIntro => 'Se hva som skjer i kassene akkurat nå. Velg en kasse for større video og bilder.';
  @override
  String get noBoxesToShow => 'Det er ingen kasser å vise ennå.';
  @override
  String get noCamera => 'Uten kamera';

  @override
  String get noSuchBox => 'Denne kassen finnes ikke, eller den er ikke åpen for besøkende.';
  @override
  String get boxHasNoCamera => 'Kassen har ikke noe kamera akkurat nå.';
  @override
  String get live => 'Direkte';
  @override
  String get connecting => 'Kobler til…';
  @override
  String get paused => 'På pause';
  @override
  String get signalLost => 'Mistet signalet, prøver igjen…';
  @override
  String get offline => 'Frakoblet';
  @override
  String get turnSoundOn => 'Slå på lyden';
  @override
  String get turnSoundOff => 'Slå av lyden';
  @override
  String get pause => 'Pause';
  @override
  String get resume => 'Fortsett';
  @override
  String get fullscreen => 'Fullskjerm';
  @override
  String get exitFullscreen => 'Avslutt fullskjerm';
  @override
  String get chooseCamera => 'Velg kamera';
  @override
  String showLarge(String camera) => 'Vis $camera stort';
  @override
  String get isOffline => 'frakoblet';
  @override
  String get isMoving => 'bevegelse';
  @override
  String get smallWindow => 'Bilde i bilde';
  @override
  String get smallWindowForOther => 'Viser det andre kameraet i et lite vindu. Trykk på det for å bytte.';
  @override
  String get smallWindowForMany => 'Viser et kamera til i et lite vindu. Trykk på det for å bytte.';
  @override
  String get smallWindowOff => 'Av';
  @override
  String watchingNow(int viewers) => '$viewers ser på nå';
  @override
  String get somethingMoves => 'Noe beveger seg';
  @override
  String offlineSince(String when) =>
      'Kameraet er frakoblet, sist sett $when. Videoen starter av seg selv når det er tilbake.';
  @override
  String get noVideoSoFar => 'Kameraet har ikke sendt video ennå.';
  @override
  String lastPicture(String when) => 'Det siste bildet, tatt $when';

  @override
  String get pictures => 'Bilder';
  @override
  String get last20 => 'Siste 20';
  @override
  String get last5Hours => 'Siste 5 timer';
  @override
  String get movement => 'Bevegelse';
  @override
  String get noPictures => 'Det er ingen bilder ennå.';
  @override
  String get noPicturesLast5Hours => 'Det er ikke tatt bilder de siste 5 timene.';
  @override
  String get noMovement => 'Ingen bevegelse er oppdaget ennå.';
  @override
  String get videoClips => 'Videoklipp';
  @override
  String get noClips => 'Det er ingen videoklipp ennå. De lages når noe beveger seg.';
  @override
  String get picturesFailed => 'Klarte ikke å hente bildene.';
  @override
  String get showMore => 'Vis flere';
  @override
  String get close => 'Lukk';
  @override
  String get previousPicture => 'Forrige bilde';
  @override
  String get nextPicture => 'Neste bilde';
  @override
  String pictureTaken(String when) => 'Bilde tatt $when';
  @override
  String showPictureTaken(String when) => 'Vis bilde tatt $when';
  @override
  String get deletePicture => 'Slett bildet';
  @override
  String deletePictureTaken(String when) => 'Slett bilde tatt $when';
  @override
  String confirmDeletePicture(String when) => 'Vil du slette bildet tatt $when? Det kan ikke angres.';
  @override
  String get pictureNotDeleted => 'Bildet ble ikke slettet. Prøv igjen.';
  @override
  String get previousClip => 'Forrige klipp';
  @override
  String get nextClip => 'Neste klipp';
  @override
  String clipFrom(String when) => 'Videoklipp fra $when';
  @override
  String showClipFrom(String when) => 'Vis videoklipp fra $when';
  @override
  String get deleteClip => 'Slett klippet';
  @override
  String deleteClipFrom(String when) => 'Slett videoklipp fra $when';
  @override
  String confirmDeleteClip(String when) => 'Vil du slette videoklippet fra $when? Det kan ikke angres.';
  @override
  String get clipNotDeleted => 'Klippet ble ikke slettet. Prøv igjen.';
  @override
  String get clipNotPlayed => 'Nettleseren klarte ikke å spille av klippet.';
  @override
  String shortSeconds(int seconds) => '$seconds s';
  @override
  String get signInAgain => 'Du er ikke logget inn lenger. Logg inn igjen.';

  @override
  String get diary => 'Dagbok';
  @override
  String newInDiary(int count) => count == 1 ? '1 ny' : '$count nye';
  @override
  String get diaryEmpty =>
      'Ingenting er notert ennå. Åpne et bilde eller klipp nedenfor og velg «$addToDiary», for eksempel for det første egget.';
  @override
  String get addToDiary => 'Legg til i dagboken';
  @override
  String get editDiary => 'Rediger dagboken';
  @override
  String get whatHappened => 'Hva skjedde';
  @override
  String get diaryText => 'Tekst';
  @override
  String get diaryTextExample => 'for eksempel: To blåmeiser tittet inn';
  @override
  String get diaryTextHint => 'Kan være tom. Bildet blir ikke slettet så lenge det er i dagboken.';
  @override
  String get saveDiary => 'Lagre';
  @override
  String get deleteFromDiary => 'Slett fra dagboken';
  @override
  String get change => 'Rediger';
  @override
  String get showDay => 'Vis dagen';
  @override
  String diaryKind(DiaryKind kind) => switch (kind) {
    DiaryKind.nest => 'Reirbygging',
    DiaryKind.firstEgg => 'Første egg',
    DiaryKind.eggs => 'Flere egg',
    DiaryKind.hatched => 'Klekking',
    DiaryKind.fledged => 'Ungene har flydd ut',
    DiaryKind.visit => 'Besøk',
    DiaryKind.other => 'Noe annet',
  };
  @override
  String confirmDeleteFromDiary(String name, String when) =>
      'Vil du slette «$name» ($when) fra dagboken? Bildet slettes ikke nå, men når det blir gammelt, som andre bilder. Det kan ikke angres.';

  @override
  String get dayByDay => 'Dag for dag';
  @override
  String get day => 'Dag';
  @override
  String get previousDay => 'Dagen før';
  @override
  String get nextDay => 'Dagen etter';
  @override
  String get dayFailed => 'Fikk ikke hentet denne dagen.';
  @override
  String get nothingSaved => 'Det er ikke lagret noe fra denne dagen.';
  @override
  String get noPicturesThisDay => 'Det er ikke lagret bilder fra denne dagen.';
  @override
  String get playDay => 'Spill av dagen';
  @override
  String get timeOfDay => 'Tidspunkt';
  @override
  String get movementPerHour => 'Minutter med bevegelse i hver time';
  @override
  String movementThisDay({required int minutes, required String from, required String to}) =>
      'Noe beveget seg i ${minutes == 1 ? '1 minutt' : '$minutes ulike minutter'}, mest mellom $from og $to.';
  @override
  String get noMovementThisDay => 'Ingenting beveget seg denne dagen.';
  @override
  String get movementNotWatched => 'Dette kameraet ser ikke etter bevegelse.';
  @override
  String get hour => 'Time';
  @override
  String get minutesWithMovement => 'Minutter med bevegelse';
  @override
  String shortMinutes(int minutes) => '$minutes min';
  @override
  String get unknownHour => 'Ingen bilder';
  @override
  String get unknownHours => 'Grå timer har ingen bilder. Da var kameraet trolig av.';
  @override
  String get showAsTable => 'Vis som tabell';

  @override
  String get signIn => 'Logg inn';
  @override
  String get signInIntro => 'Bare for den som eier kassene. Du trenger ikke logge inn for å se på.';
  @override
  String get signingIn => 'Logger inn…';
  @override
  String get email => 'E-post';
  @override
  String get password => 'Passord';
  @override
  String get wrongLogin => 'Feil e-post eller passord.';
  @override
  String get tooManyAttempts => 'For mange forsøk. Vent noen minutter og prøv igjen.';

  @override
  String get manage => 'Administrer';
  @override
  String get signOut => 'Logg ut';
  @override
  String get tabBoxes => 'Kasser';
  @override
  String get tabSettings => 'Innstillinger';
  @override
  String get notAnAdmin => 'Denne kontoen kan ikke administrere fuglekassene.';
  @override
  String get videoServerAway => 'Videoserveren svarer ikke, så ingen kameraer virker akkurat nå.';
  @override
  String get manageIntro => 'Hver kasse har sin egen side for besøkende. Kameraet som filmer, hører til inne i kassen.';
  @override
  String get noBoxesYet => 'Du har ingen kasser ennå.';
  @override
  String get addBox => 'Legg til kasse';
  @override
  String get editBox => 'Rediger kassen';
  @override
  String get visibleToAll => 'Synlig for alle';
  @override
  String get seeThePage => 'Se siden';
  @override
  String get hiddenFromVisitors => 'Skjult for besøkende';
  @override
  String camerasInBox(int count) => count > 1 ? 'Kameraer i denne kassen' : 'Kamera i denne kassen';
  @override
  String get visitorsCanSwitch => 'Besøkende kan bytte mellom kameraene, og ser navnene på dem.';
  @override
  String get noCameraYet => 'Det er ikke noe kamera her ennå, så kassen har ingen video å vise.';
  @override
  String get addCamera => 'Legg til kamera';
  @override
  String get addAnotherCamera => 'Legg til et kamera til';
  @override
  String addCameraTo(String box) => 'Legg til kamera i $box';
  @override
  String get editCamera => 'Rediger kameraet';
  @override
  String get cameraPaused => 'Satt på pause';
  @override
  String cameraSends({required bool sound, required bool? moving}) => [
    sound ? 'Sender video med lyd' : 'Sender video',
    if (moving == null) 'ser ikke etter bevegelse' else if (moving) 'noe beveger seg',
  ].join(', ');
  @override
  String cameraOffline(String when) => 'Frakoblet, sist sett $when';
  @override
  String get cameraNoVideoYet => 'Ingen video ennå';

  @override
  String get newBox => 'Ny kasse';
  @override
  String get aboutBox => 'Om kassen';
  @override
  String get forVisitors => 'For besøkende';
  @override
  String get picturesAbout => 'Når det tas bilder, og hvor lenge de beholdes. Gjelder alle kameraene i kassen.';
  @override
  String get videoClipsAbout => 'Korte filmer i tillegg til bildene. De bruker mye mer plass.';
  @override
  String get boxName => 'Navn';
  @override
  String get boxNameExample => 'For eksempel Blåmeis i hagen';
  @override
  String get place => 'Sted';
  @override
  String get placeExample => 'For eksempel Østlandet';
  @override
  String get placeHint => 'Vises for besøkende. Skriv bare et omtrentlig område, ikke adressen.';
  @override
  String get description => 'Beskrivelse';
  @override
  String get descriptionExample => 'For eksempel hvilken fugl som bor her';
  @override
  String get webAddress => 'Nettadresse';
  @override
  String webAddressHint(String address) => 'Siden til kassen blir $address';
  @override
  String get showToAll => 'Vis kassen for alle';
  @override
  String get showToAllHint =>
      'Alle som åpner nettsiden, kan se video og bilder. Uten dette ser bare du dem, når du er logget inn.';
  @override
  String get showDayByDay => 'Vis «$dayByDay»';
  @override
  String get showDayByDayHint =>
      'Besøkende kan spille av en dag som en film av bildene, og se et diagram over når noe beveget seg.';
  @override
  String get filmInterval => 'Bilder i filmen';
  @override
  String get filmIntervalHint =>
      'Lengden på filmen er for et helt døgn. En lengre film bruker mer av nettlinjen: '
      'med ett bilde i minuttet kan det bli over 50 MB for hver som ser den.';
  @override
  String filmChoice(int minutes, int seconds) {
    final every = minutes == 1 ? 'Hvert minutt' : 'Hvert $minutes. minutt';
    final length = switch (seconds.toDouble() / 60) {
      < 0.9 => '$seconds sekunder',
      < 1.5 => '1 minutt',
      final long => '${long.round()} minutter',
    };
    return '$every · $length';
  }

  @override
  String filmHasFewer(int? minutes) => minutes == null
      ? 'Filmen får færre bilder enn dette, for de tas bare når noe beveger seg. Det endrer du under «$pictures».'
      : 'Filmen får færre bilder enn dette, for de tas bare hvert $minutes. minutt og når noe beveger seg. '
            'Det endrer du under «$pictures».';
  @override
  String get takePicturesOfMovement => 'Ta bilder når noe beveger seg';
  @override
  String get takePicturesOfMovementHint => 'Bildene får merket «$isMoving» på siden til kassen.';
  @override
  String camerasNotWatching(List<String> names) =>
      '${names.join(', ')} ser ikke etter bevegelse. Det slår du på under «$editCamera».';
  @override
  String get recordClips => 'Lagre videoklipp når noe beveger seg';
  @override
  String get recordClipsHint =>
      'Klippene er uten lyd og starter noen sekunder før bevegelsen. Et klipp på 20 sekunder bruker ofte 5–20 MB. '
      'Det lages ingen når disken har for lite ledig plass, se «$tabSettings».';
  @override
  String get longestClip => 'Et klipp kan vare i';
  @override
  String get longestClipHint => 'Klippet slutter før hvis bevegelsen gjør det.';
  @override
  String get timeBetweenClips => 'Tid mellom klippene';
  @override
  String get timeBetweenClipsHint =>
      'Gjelder for hvert kamera. Uten dette kan en fugl som blir i kassen, fylle disken.';
  @override
  String get keepClipsFor => 'Behold klippene i';
  @override
  String get saveAndAddCamera => 'Lagre og legg til kamera';
  @override
  String get saveBox => 'Lagre kassen';
  @override
  String get deleteBox => 'Slett kassen';
  @override
  String confirmDeleteBox(String name) =>
      'Vil du slette «$name» med kameraer, bilder og videoklipp? Det kan ikke angres.';
  @override
  String get boxNotSaved => 'Kassen ble ikke lagret. Prøv igjen.';
  @override
  String get boxNotDeleted => 'Kassen ble ikke slettet. Prøv igjen.';

  @override
  String get newCamera => 'Nytt kamera';
  @override
  String get camera => 'Kameraet';
  @override
  String get cameraName => 'Navn på kameraet';
  @override
  String get cameraNameExample => 'For eksempel Taket';
  @override
  String get cameraInUse => 'Kameraet er i bruk';
  @override
  String get cameraInUseHint => 'Uten dette er kameraet satt på pause: ingen video og ingen nye bilder.';
  @override
  String get connection => 'Tilkobling';
  @override
  String get cameraAddress => 'Kameraets adresse';
  @override
  String get cameraAddressHint =>
      'Skriv IP-adressen, og brukernavnet og passordet under, og trykk «$findVideo». '
      'Du kan også skrive hele RTSP-adressen fra bruksanvisningen, uten brukernavn og passord.';
  @override
  String get username => 'Brukernavn';
  @override
  String get passwordIsSaved => 'Passordet er lagret. La feltet stå tomt for å beholde det.';
  @override
  String get findVideo => 'Finn video';
  @override
  String get finding => 'Leter…';
  @override
  String get testConnection => 'Test tilkoblingen';
  @override
  String get testing => 'Tester…';
  @override
  String get sound => 'Lyd';
  @override
  String get sendSound => 'Send lyd til besøkende';
  @override
  String get sendSoundHint =>
      'Uten dette henter serveren bare bildet, og ingen kan høre kameraet. '
      'Husk at det kan fange opp folk som snakker i nærheten.';
  @override
  String get movementAbout => 'Hva som lagres når noe beveger seg, velger du for kassen.';
  @override
  String get watchMovement => 'Se etter bevegelse';
  @override
  String get watchMovementHint =>
      'Uten dette gir kameraet ingen bilder eller videoklipp av bevegelse, og kassen viser ikke når noe skjer.';
  @override
  String get sensitivity => 'Følsomhet';
  @override
  String get sensitivityVeryHigh => 'Svært høy: også små bevegelser, men kan slå ut uten grunn';
  @override
  String get sensitivityHigh => 'Høy: passer for de fleste (anbefalt)';
  @override
  String get sensitivityMedium => 'Middels: bare tydelige bevegelser';
  @override
  String get sensitivityLow => 'Lav: bare store bevegelser';
  @override
  String sensitivityOwn(String percent) => 'Egen: $percent % av bildet';
  @override
  String get enoughMovement =>
      'Det siste minuttet var det nok bevegelse til å slå ut. '
      'Skjedde det ingenting foran kameraet, bør du velge lavere følsomhet.';
  @override
  String get tooLittleMovement =>
      'Det siste minuttet var det for lite bevegelse til å slå ut. '
      'Var det en fugl der, bør du velge høyere følsomhet.';
  @override
  String get smallVideo => 'Adressen til den lille videoen';
  @override
  String get smallVideoHint =>
      'De fleste kameraer sender også en liten video. Serveren får mye mindre å gjøre når den ser etter bevegelse i den. '
      'Direktevideo, bilder og klipp bruker fortsatt den store. '
      'Trykk «$findVideo» over for å få adressen, eller la feltet stå tomt.';
  @override
  String? smallVideoNow(DetectorVideo use) => switch (use) {
    DetectorVideo.large => null,
    DetectorVideo.small => 'Den lille videoen er i bruk nå.',
    DetectorVideo.largeSmallFailed =>
      'Den lille videoen virket ikke, så den store er i bruk. Den lille blir prøvd igjen innen en time. '
          'Sjekk adressen med «$testConnection».',
    DetectorVideo.largeFewKeyFrames =>
      'Den store videoen er i bruk, siden den har for få nøkkelbilder til å hente bilder på en annen måte. '
          'Velg et nøkkelbilde (I-frame) minst hvert 5. sekund i kameraets egne innstillinger.',
  };
  @override
  String get saveCamera => 'Lagre kameraet';
  @override
  String get deleteCamera => 'Slett kameraet';
  @override
  String get deleting => 'Sletter…';
  @override
  String confirmDeleteCamera(String name) =>
      'Vil du slette kameraet «$name» og alle bilder og videoklipp fra det? Det kan ikke angres.';
  @override
  String findProblem(CameraProblem problem) => switch (problem) {
    CameraProblem.unreachable =>
      'Fant ikke kameraet med ONVIF. Sjekk adressen, og at ONVIF er slått på i kameraets egne '
          'innstillinger. Du kan også skrive hele RTSP-adressen selv.',
    CameraProblem.unauthorized => 'Kameraet godtok ikke brukernavnet og passordet.',
    _ => 'Kameraet svarer, men sier ikke hvilken video det har. Skriv hele RTSP-adressen selv.',
  };
  @override
  String get foundOneVideo => 'Kameraet har én video, og adressen er fylt ut.';
  @override
  String get foundManyVideos => 'Velg videoen som skal vises. En stor er skarpest. En liten bruker mindre nettlinje.';
  @override
  String get smallVideoFilledIn => 'Den lille videoen er fylt ut under «$watchMovement».';
  @override
  String get preferH264 => 'Velg helst H.264. Mange nettlesere kan ikke spille av andre formater.';
  @override
  String pictureRate(int perSecond) => '$perSecond bilder/s';
  @override
  String testProblem(CameraProblem problem) => switch (problem) {
    CameraProblem.unreachable => 'Ingen svarer på denne adressen. Sjekk adressen, og at kameraet er slått på.',
    CameraProblem.unauthorized => 'Kameraet godtok ikke brukernavnet og passordet.',
    CameraProblem.notFound => 'Kameraet svarer, men har ingen video her. Sjekk den siste delen av adressen.',
    CameraProblem.noVideo => 'Kameraet svarer, men det kom ikke noe bilde. Prøv igjen.',
  };
  @override
  String get testPicture => 'Testbilde fra kameraet';
  @override
  String cameraWorks({required String size, required String format}) =>
      'Kameraet virker. Bildet er $size, videoformatet er $format.';
  @override
  String formatNotPlayed(String format) =>
      'Mange nettlesere kan ikke spille av $format. Velg H.264 i kameraets egne innstillinger.';
  @override
  String get soundIsSent =>
      'Kameraet sender lyd, og besøkende kan høre den. Den kan fange opp folk som snakker i nærheten.';
  @override
  String get soundIsNotSent => 'Kameraet har lyd, men den blir ikke sendt til besøkende.';
  @override
  String get cameraHasNoSound => 'Kameraet sender ikke lyd. Den kan være slått av i kameraets egne innstillinger.';
  @override
  String get smallVideoWorks => 'Den lille videoen virker også.';
  @override
  String smallVideoProblem(CameraProblem problem) => 'Den lille videoen virker ikke. ${testProblem(problem)}';

  @override
  String get settingsIntro =>
      'Felles for alle kassene. Det som gjelder én kasse eller ett kamera, velger du under «$tabBoxes».';
  @override
  String get takeRegularly => 'Ta bilder jevnlig';
  @override
  String get takeRegularlyHint => 'Tas også når ingenting skjer i kassen.';
  @override
  String get timeBetween => 'Tid mellom bildene';
  @override
  String get minutes => 'minutter';
  @override
  String get timeBetweenMovement => 'Tid mellom bildene når noe beveger seg';
  @override
  String get seconds => 'sekunder';
  @override
  String get timeBetweenMovementHint =>
      'Det første bildet tas med en gang. Varer bevegelsen lenger enn dette, tas det flere.';
  @override
  String get keepAllFor => 'Behold alle bilder i';
  @override
  String get days => 'dager';
  @override
  String get whenOlder => 'Når bildene blir eldre enn det';
  @override
  String get keepHourlyForever => 'Behold ett bilde i timen for alltid';
  @override
  String get keepHourlyForDays => 'Behold ett bilde i timen en stund til, og slett så resten';
  @override
  String get deleteOlder => 'Slett dem';
  @override
  String get keepHourlyFor => 'Behold ett bilde i timen i';
  @override
  String get moreDays => 'dager til';
  @override
  String get storagePlace => 'Lagringsplass';
  @override
  String storage({required int pictures, required String size, required String oldest}) =>
      'Nå er det lagret ${pictures == 1 ? '1 bilde' : '$pictures bilder'}. Det eldste er fra $oldest. '
      'Bilder og videoklipp bruker $size til sammen.';
  @override
  String cannotSavePictures(String problem) => 'Bilder kan ikke lagres nå. $problem';
  @override
  String get movingPictures => 'Bildene flyttes til den nye mappen. De kan ses som vanlig imens.';
  @override
  String get folder => 'Mappe på serveren';
  @override
  String get folderHint =>
      'La feltet stå tomt for å bruke standardmappen. Velger du en ny mappe, flyttes bildene du har dit.';
  @override
  String get dockerQuestion => 'Kjører serveren i Docker eller Kubernetes?';
  @override
  String get dockerIntro =>
      'Da ser serveren bare mapper som er montert i containeren. '
      'Uten montering forsvinner bildene når containeren byttes ut.';
  @override
  String get dockerMakeFolder =>
      'Lag en mappe på maskinen, for eksempel /mnt/disk/fuglekasse. Serveren må ha skrivetilgang til den.';
  @override
  String get dockerMount => 'Monter mappen i containeren, og start containeren på nytt. I Docker Compose:';
  @override
  String get dockerKubernetes => 'I Kubernetes bruker du et volum med mountPath: $exampleFolder.';
  @override
  String get dockerEnterPath =>
      'Skriv stien etter kolonet i feltet over, her $exampleFolder. '
      'Det er den serveren ser, ikke stien på maskinen.';
  @override
  String get alerts => 'Varsler på e-post';
  @override
  String get sendAlerts => 'Send meg varsler';
  @override
  String get sendAlertsHint =>
      'Du får en e-post når et kamera ikke har sendt video på 10 minutter, når det virker igjen, '
      'og når disken begynner å bli full.';
  @override
  String get alertEmail => 'Send dem til';
  @override
  String get smtpHost => 'E-postserver (SMTP)';
  @override
  String get smtpHostHint => 'Den e-postleverandøren din har for sending, for eksempel smtp.gmail.com.';
  @override
  String get smtpSecurity => 'Kryptering';
  @override
  String mailSecurity(MailSecurity security) => switch (security) {
    MailSecurity.startTls => 'STARTTLS (vanligst)',
    MailSecurity.tls => 'SSL/TLS',
    MailSecurity.none => 'Ingen, bare for en server på ditt eget nettverk',
  };
  @override
  String get smtpPort => 'Port';
  @override
  String get smtpUsername => 'Brukernavn på e-postserveren';
  @override
  String get smtpUsernameHint => 'Ofte e-postadressen din. La det stå tomt hvis serveren ikke krever innlogging.';
  @override
  String get smtpPasswordHint => 'Gmail og noen andre krever et app-passord, som du lager i kontoen din der.';
  @override
  String get alertSender => 'Send dem fra';
  @override
  String get alertSenderHint => 'La det stå tomt for å bruke adressen du logger inn på e-postserveren med.';
  @override
  String get alertLanguage => 'Språk i varslene';
  @override
  String get diskLimit => 'Minst ledig plass på disken';
  @override
  String get diskLimitHint =>
      'Er det mindre ledig, lages det ingen videoklipp, og du får et varsel hvis det er slått på.';
  @override
  String freeSpace(String size) => 'Nå er det $size ledig.';
  @override
  String get testAlert => 'Send et testvarsel';
  @override
  String get sendingAlert => 'Sender …';
  @override
  String get alertSent => 'Testvarselet er sendt. Sjekk at du får det, og lagre så innstillingene.';
  @override
  String alertProblem(AlertProblem problem) => switch (problem) {
    AlertProblem.unreachable => 'E-postserveren svarer ikke. Sjekk navnet på den og porten.',
    AlertProblem.notSecure =>
      'Fikk ikke sikker forbindelse med e-postserveren. Sjekk navnet på den, krypteringen og porten: '
          'STARTTLS bruker ofte 587, og SSL/TLS 465.',
    AlertProblem.unauthorized => 'E-postserveren godtok ikke brukernavnet og passordet.',
    AlertProblem.rejected =>
      'E-postserveren godtok ikke e-posten. Sjekk adressene den sendes til og fra. '
          'Loggen til serveren sier hvorfor.',
  };
  @override
  String lastAlertFailed(String problem) => 'Det siste varselet kunne ikke sendes. $problem';
  @override
  String get saveSettings => 'Lagre innstillingene';
  @override
  String get settingsSaved => 'Innstillingene er lagret.';
  @override
  String get numbersNeeded => 'Skriv et helt tall, minst 1, i alle feltene.';
  @override
  String get confirmKeepLess =>
      'Bilder og videoklipp som er eldre enn du nå har valgt, blir slettet med en gang. Det kan ikke angres. '
      'Vil du fortsette?';
  @override
  String get changePassword => 'Bytt passord';
  @override
  String get changePasswordIntro => 'Det du logger inn på denne siden med. Andre enheter blir logget ut.';
  @override
  String get currentPassword => 'Passordet du har nå';
  @override
  String get newPassword => 'Nytt passord';
  @override
  String get newPasswordHint => 'Minst 12 tegn.';
  @override
  String get newPasswordAgain => 'Nytt passord en gang til';
  @override
  String get passwordsDiffer => 'De to nye passordene er ikke like.';
  @override
  String get passwordChanged => 'Passordet er byttet.';

  @override
  String inputProblem(InputProblem problem, {String value = '', String lowest = '', String highest = ''}) {
    String outOfRange(String name, String unit) => '«$name» må være fra $lowest til $highest $unit.';
    return switch (problem) {
      InputProblem.boxGone => 'Denne kassen finnes ikke lenger.',
      InputProblem.cameraGone => 'Dette kameraet finnes ikke lenger.',
      InputProblem.boxNameMissing => 'Kassen må ha et navn.',
      InputProblem.slugInvalid =>
        'Nettadressen kan bare ha små bokstaver fra a til z, tall og enkle bindestreker mellom dem.',
      InputProblem.slugTaken => 'En annen kasse bruker allerede nettadressen «$value».',
      InputProblem.cameraNameMissing => 'Kameraet må ha et navn.',
      InputProblem.motionLimitOutOfRange => 'Grensen for bevegelse må være fra $lowest til $highest prosent.',
      InputProblem.sourceUrlInvalid =>
        'Adressen må se slik ut: rtsp://192.168.1.20:554/stream1. '
            'Trykk «$findVideo» hvis du bare har IP-adressen.',
      InputProblem.loginInSourceUrl => 'Skriv brukernavnet og passordet i egne felt, ikke i adressen.',
      InputProblem.smallVideoElsewhere =>
        'Den lille videoen må komme fra samme kamera som den store, så begge adressene må ha samme IP-adresse.',
      InputProblem.cameraHostInvalid => 'Skriv IP-adressen til kameraet, for eksempel 192.168.1.20.',
      InputProblem.cameraPasswordNeeded => 'Skriv inn passordet til kameraet på nytt, siden adressen er endret.',
      InputProblem.pictureIntervalOutOfRange => outOfRange(timeBetween, minutes),
      InputProblem.clipSecondsOutOfRange => outOfRange(longestClip, seconds),
      InputProblem.clipPauseOutOfRange => outOfRange(timeBetweenClips, minutes),
      InputProblem.keepClipsOutOfRange => outOfRange(keepClipsFor, days),
      InputProblem.motionIntervalOutOfRange => outOfRange(timeBetweenMovement, seconds),
      InputProblem.keepAllDaysOutOfRange => outOfRange(keepAllFor, days),
      InputProblem.keepHourlyDaysOutOfRange => outOfRange(keepHourlyFor, days),
      InputProblem.folderPathNotFull => 'Skriv hele stien til mappen, for eksempel $exampleFolder.',
      InputProblem.folderNotFound =>
        'Mappen «$value» finnes ikke der serveren kjører. '
            'I Docker må mappen være montert i containeren, og du må skrive '
            'stien inne i containeren, ikke stien på maskinen.',
      InputProblem.folderNotWritable =>
        'Serveren får ikke lagre i mappen «$value». '
            'Sjekk at den har skrivetilgang, og at disken ikke er full.',
      InputProblem.picturesStillMoving =>
        'Bildene flyttes fortsatt etter forrige endring. Vent til det er ferdig før du velger en ny mappe.',
      InputProblem.emailInvalid =>
        value.isEmpty ? 'Skriv e-postadressen som varslene skal sendes til.' : '«$value» er ikke en e-postadresse.',
      InputProblem.smtpHostInvalid => 'Skriv navnet på e-postserveren, for eksempel smtp.gmail.com.',
      InputProblem.smtpPortOutOfRange => 'Porten må være fra $lowest til $highest.',
      InputProblem.smtpPasswordNeeded =>
        'Skriv passordet til e-postserveren. Det må også skrives på nytt når du bytter server.',
      InputProblem.diskAlertOutOfRange => outOfRange(diskLimit, 'GB'),
      InputProblem.pictureGone => 'Bildet eller klippet er slettet.',
      InputProblem.diaryEntryGone => 'Dette er ikke lenger i dagboken.',
      InputProblem.diaryNoteTooLong => 'Teksten kan ha høyst $highest tegn.',
      InputProblem.currentPasswordWrong => 'Passordet du har nå, er feil.',
      InputProblem.tooManyPasswords => 'For mange feil passord. Vent noen minutter og prøv igjen.',
      InputProblem.newPasswordTooShort => 'Det nye passordet må ha minst $lowest tegn.',
    };
  }
}
