import 'dart:convert';

import 'package:fuglekasse_client/fuglekasse_client.dart';
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart' hide Protocol;
import 'package:universal_web/js_interop.dart';
import 'package:universal_web/web.dart' as web;

export 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart' show ClientAuthSessionManagerExtension;

/// Set by config.js, which the server makes. Missing with `jaspr serve`.
@JS('fuglekasseApiUrl')
external String? get _apiUrl;

/// The connection to Serverpod.
final api =
    Client(
        _apiUrl ?? 'http://localhost:8080/',
      )
      ..cookieAuth = true
      ..authSessionManager = ClientAuthSessionManager(storage: _BrowserStorage());

/// Remembers who is signed in when the page is reloaded.
///
/// The secret that keeps the user signed in is not stored here. It is in a
/// cookie that scripts cannot read.
class _BrowserStorage implements ClientAuthSuccessStorage {
  static const _key = 'fuglekasse_account';

  @override
  Future<AuthSuccess?> get() async {
    final stored = web.window.localStorage.getItem(_key);
    if (stored == null) return null;
    try {
      return AuthSuccess.fromJson(jsonDecode(stored) as Map<String, dynamic>);
    } catch (_) {
      // Written by an older version. Signing in again replaces it.
      return null;
    }
  }

  @override
  Future<void> set(AuthSuccess? account) async {
    if (account == null) {
      web.window.localStorage.removeItem(_key);
    } else {
      web.window.localStorage.setItem(_key, jsonEncode(account.toJson()));
    }
  }
}
