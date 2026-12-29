import 'dart:io';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';

import 'src/accounts/admin_account.dart';
import 'src/cameras/camera_monitor.dart';
import 'src/cameras/camera_passwords.dart';
import 'src/cameras/media_mtx_auth_route.dart';
import 'src/development_data.dart';
import 'src/generated/serverpod.dart' as generated;
import 'src/motion/motion_monitor.dart';
import 'src/pictures/picture_address.dart';
import 'src/pictures/picture_job.dart';
import 'src/pictures/picture_route.dart';
import 'src/repeating_job.dart';
import 'src/required_password.dart';
import 'src/services.dart';
import 'src/video_config.dart';

/// The starting point of the Serverpod server.
void run(List<String> args) async {
  final pod = generated.Serverpod(args);

  pod.initializeAuthServices(
    tokenManagerBuilders: [JwtConfigFromPasswords()],
    identityProviderBuilders: [EmailIdpConfigFromPasswords()],
  );

  final serverPassword = pod.requiredPassword('mediaMtxPassword');
  pod.webServer.addRoute(
    MediaMtxAuthRoute(serverPassword),
    '/internal/mediamtx/auth',
  );
  pod.webServer.addRoute(PictureRoute(pictureStore), picturePath);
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
    if (pod.runMode == ServerpodRunMode.development) {
      await addDevelopmentData(session);
    }
  } finally {
    await session.close();
  }

  _startJobs(pod, serverPassword);
}

void _startJobs(Serverpod pod, String serverPassword) {
  final monitor = cameraMonitor = CameraMonitor(
    mediaMtx,
    CameraPasswords(pod.requiredPassword('cameraPasswordKey')),
    statusHub,
  );
  String streamUrl(String streamPath) => rtspUrlFor(streamPath, serverPassword);
  final motion = motionMonitor = MotionMonitor(
    pod,
    pictureStore,
    statusHub,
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
    interval: pictureInterval,
    streamUrl: streamUrl,
  );
  // Looks often, so that a new camera gets its first picture at once.
  RepeatingJob(
    pod,
    'Still pictures',
    checkInterval,
    pictures.takeDuePictures,
  ).start();
  RepeatingJob(
    pod,
    'Picture clean-up',
    const Duration(hours: 1),
    pictures.removeOldPictures,
  ).start();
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
