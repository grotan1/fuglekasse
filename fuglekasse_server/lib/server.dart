import 'dart:io';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';

import 'src/accounts/admin_account.dart';
import 'src/accounts/signed_in.dart';
import 'src/addresses.dart';
import 'src/alerts/alert_job.dart';
import 'src/cameras/camera_monitor.dart';
import 'src/cameras/camera_passwords.dart';
import 'src/cameras/media_mtx_auth_route.dart';
import 'src/cameras/silent_video.dart';
import 'src/clips/clip_route.dart';
import 'src/development_data.dart';
import 'src/generated/serverpod.dart' as generated;
import 'src/link_previews/page_route.dart';
import 'src/motion/motion_monitor.dart';
import 'src/only_this_machine.dart';
import 'src/pictures/picture_address.dart';
import 'src/pictures/picture_job.dart';
import 'src/pictures/picture_route.dart';
import 'src/repeating_job.dart';
import 'src/required_password.dart';
import 'src/services.dart';
import 'src/settings/settings_store.dart';
import 'src/web_config_route.dart';

/// The starting point of the Serverpod server.
void run(List<String> args) async {
  final pod = generated.Serverpod(args);
  if (pod.runMode == ServerpodRunMode.development || onlyThisMachine) {
    IOOverrides.global = OnlyThisMachine();
  }

  pod.initializeAuthServices(
    tokenManagerBuilders: [JwtConfigFromPasswords()],
    identityProviderBuilders: [
      EmailIdpConfigFromPasswords(
        // This counts everyone who tries the same email. It is higher than what
        // deploy/gateway.cfg allows from one address, so that a stranger
        // cannot lock the admin out alone.
        failedLoginRateLimit: const RateLimit(
          maxAttempts: 50,
          timeframe: Duration(minutes: 5),
        ),
      ),
    ],
  );

  refuseSignedOutTokens(pod);

  final serverPassword = pod.requiredPassword('mediaMtxPassword');
  pod.webServer.addRoute(
    MediaMtxAuthRoute(serverPassword),
    '/internal/mediamtx/auth',
  );
  pod.webServer.addRoute(PictureRoute(pictureStore), picturePath);
  pod.webServer.addRoute(ClipRoute(pictureStore), clipPath);
  pod.webServer.addRoute(WebConfigRoute(apiBaseUrl), '/config.js');
  _addWebApp(pod);

  await pod.start();

  final session = await pod.createSession();
  try {
    final email = pod.getPassword('adminEmail');
    final password = pod.getPassword('adminPassword');
    if (email != null && password != null) {
      await ensureAdminAccount(session, email: email, password: password);
    } else {
      stderr.writeln(
        'Nobody can sign in to the admin page until the passwords '
        '"adminEmail" and "adminPassword" are set.',
      );
    }
    await MotionMonitor.closeOldEvents(session);
    await pictureStore.use(await loadSettings(session));
    if (pod.runMode == ServerpodRunMode.development) {
      await addDevelopmentData(session);
    }
  } finally {
    await session.close();
  }

  _startJobs(pod, serverPassword);
}

void _startJobs(Serverpod pod, String serverPassword) {
  String streamUrl(String streamPath) => rtspUrlFor(streamPath, serverPassword);
  final passwords = CameraPasswords(pod.requiredPassword('cameraPasswordKey'));
  final monitor = cameraMonitor = CameraMonitor(
    mediaMtx,
    passwords,
    statusHub,
    SilentVideo(publishUrl: streamUrl),
  );
  final motion = motionMonitor = MotionMonitor(
    pod,
    pictureStore,
    statusHub,
    passwords,
    streamUrl: streamUrl,
  );
  const checkInterval = Duration(seconds: 10);
  cameraMonitorJob = RepeatingJob(
    pod,
    'Camera check',
    checkInterval,
    (session) async {
      await monitor.check(session);
      await motion.sync(session);
    },
  )..start();

  final pictures = PictureJob(
    pictureStore,
    statusHub,
    streamUrl: streamUrl,
  );
  // Looks often, so that a new camera gets its first picture at once.
  RepeatingJob(
    pod,
    'Still pictures',
    checkInterval,
    pictures.takeDuePictures,
  ).start();
  pictureCleanUpJob = RepeatingJob(
    pod,
    'Picture clean-up',
    const Duration(hours: 1),
    (session) async {
      await pictures.removeOldPictures(session);
      await pictures.removeOldClips(session);
      await pictureStore.removeUnfinished();
    },
  )..start();
  pictureMoveJob = RepeatingJob(
    pod,
    'Moving pictures',
    const Duration(minutes: 1),
    (session) => movePictures(session, pictureStore),
  )..start();

  final alerts = alertJob = AlertJob(
    videoServerOnline: () => monitor.videoServerOnline,
    freeBytes: pictureStore.freeBytes,
  );
  cameraAlertJob = RepeatingJob(
    pod,
    'Alerts about cameras',
    const Duration(minutes: 1),
    alerts.checkCameras,
  )..start();
  // On its own, since a network disk that hangs must not stop the other alerts.
  diskAlertJob = RepeatingJob(
    pod,
    'Alerts about disk space',
    const Duration(minutes: 5),
    alerts.checkDisk,
  )..start();
}

/// The built Jaspr app. Unknown paths get index.html, so that addresses like
/// /box/garden work when opened directly.
void _addWebApp(Serverpod pod) {
  final webApp = Directory('web/app');
  final index = File('${webApp.path}/index.html');
  if (!index.existsSync()) {
    stderr.writeln('No web app in ${webApp.path}. Run tool/build_web.sh.');
    return;
  }
  // The pages that people share links to.
  for (final path in ['/', '/box/:slug']) {
    pod.webServer.addRoute(PageRoute(index), path);
  }
  pod.webServer.addRoute(
    SpaRoute(
      webApp,
      fallback: index,
      // Browsers check for a new version each time, so that a deploy is never
      // mixed with old files.
      cacheControlFactory: StaticRoute.privateNoCache(),
    ),
  );
}
