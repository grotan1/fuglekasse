import 'dart:io';

/// Makes every server in this program answer only this machine.
///
/// Serverpod always listens on all networks. That is needed in Docker, but not
/// during development, where nothing is encrypted, or in an LXC container, where
/// others must go through the gateway. Only works with the `httpAdapter` called
/// io, see config/development.yaml.
final class OnlyThisMachine extends IOOverrides {
  @override
  Future<ServerSocket> serverSocketBind(
    dynamic address,
    int port, {
    int backlog = 0,
    bool v6Only = false,
    bool shared = false,
  }) => super.serverSocketBind(
    InternetAddress.loopbackIPv4,
    port,
    backlog: backlog,
    shared: shared,
  );
}
