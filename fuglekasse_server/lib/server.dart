import 'dart:io';

import 'package:serverpod_auth_idp_server/core.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';

import 'src/development_data.dart';
import 'src/generated/serverpod.dart';

/// The starting point of the Serverpod server.
void run(List<String> args) async {
  final pod = Serverpod(args);

  // Sign-in is not used by the web app until the admin page in phase 2.
  pod.initializeAuthServices(
    tokenManagerBuilders: [JwtConfigFromPasswords()],
    identityProviderBuilders: [
      // Logs verification codes to the console in development.
      ServerpodCloudEmailIdpConfig(appDisplayName: 'Fuglekasse'),
    ],
  );

  // The built Jaspr app. Unknown paths get index.html, so that addresses like
  // /box/garden work when opened directly.
  final webApp = Directory('web/app');
  final index = File('${webApp.path}/index.html');
  if (index.existsSync()) {
    pod.webServer.addRoute(
      SpaRoute(
        webApp,
        fallback: index,
        // Browsers check for a new version each time, so that a deploy is
        // never mixed with old files.
        cacheControlFactory: StaticRoute.privateNoCache(),
      ),
    );
  } else {
    stderr.writeln('No web app in ${webApp.path}. Run tool/build_web.sh.');
  }

  await pod.start();

  if (pod.runMode == ServerpodRunMode.development) {
    final session = await pod.createSession();
    try {
      await addDevelopmentData(session);
    } finally {
      await session.close();
    }
  }
}
