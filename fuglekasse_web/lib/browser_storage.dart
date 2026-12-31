import 'package:universal_web/web.dart' as web;

/// Stores text in this browser. It is never sent to the server by itself.
///
/// The visitor can set the browser to store nothing, and then every use of
/// localStorage fails. The page must still work, but remembers nothing.
abstract final class BrowserStorage {
  static String? read(String name) {
    try {
      return web.window.localStorage.getItem('fuglekasse_$name');
    } catch (_) {
      return null;
    }
  }

  /// Removes what is stored when [value] is null.
  static void save(String name, String? value) {
    try {
      if (value == null) {
        web.window.localStorage.removeItem('fuglekasse_$name');
      } else {
        web.window.localStorage.setItem('fuglekasse_$name', value);
      }
    } catch (_) {}
  }
}
