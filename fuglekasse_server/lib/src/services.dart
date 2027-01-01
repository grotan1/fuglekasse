import 'package:serverpod/serverpod.dart';

import 'addresses.dart';
import 'alerts/alert_job.dart';
import 'birdhouses/status_hub.dart';
import 'cameras/camera_monitor.dart';
import 'cameras/media_mtx.dart';
import 'motion/motion_monitor.dart';
import 'pictures/picture_store.dart';
import 'repeating_job.dart';
import 'required_password.dart';

/// Parts that live as long as the server and are shared by the endpoints.
final statusHub = StatusHub();
final mediaMtx = MediaMtx(
  mediaMtxApiUrl,
  password: Serverpod.instance.requiredPassword('mediaMtxPassword'),
);

/// Tests replace this, so that they never touch real pictures.
var pictureStore = PictureStore(pictureDirectory);

/// Set in server.dart. Null in tests, which do not run the jobs.
CameraMonitor? cameraMonitor;
MotionMonitor? motionMonitor;
AlertJob? alertJob;
RepeatingJob? cameraMonitorJob;
RepeatingJob? pictureCleanUpJob;
RepeatingJob? pictureMoveJob;
RepeatingJob? cameraAlertJob;
RepeatingJob? diskAlertJob;
