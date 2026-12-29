/// The entrypoint, compiled to JavaScript and run in the browser.
library;

import 'package:jaspr/client.dart';

import 'api.dart';
import 'app.dart';

void main() async {
  // Only reads what the browser remembers, so it does not delay the page.
  await api.auth.restore();
  runApp(const App());
}
