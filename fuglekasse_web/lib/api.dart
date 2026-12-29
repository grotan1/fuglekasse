import 'package:fuglekasse_client/fuglekasse_client.dart';

/// The connection to Serverpod. Set the address for other environments with
/// `jaspr build --dart-define=API_URL=https://...`.
final api = Client(
  const String.fromEnvironment('API_URL', defaultValue: 'http://localhost:8080/'),
);
