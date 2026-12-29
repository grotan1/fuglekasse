import 'dart:convert';

import 'package:serverpod/serverpod.dart';

/// Tells the web app where the API is, so that the same build works on any
/// domain.
class WebConfigRoute extends Route {
  WebConfigRoute(this._apiUrl);

  final Uri _apiUrl;

  @override
  Future<Result> handleCall(Session session, Request request) async =>
      Response.ok(
        body: Body.fromString(
          'var fuglekasseApiUrl = ${jsonEncode('$_apiUrl')};\n',
          mimeType: MimeType.parse('text/javascript'),
        ),
        headers: Headers.build((headers) {
          headers.cacheControl = CacheControlHeader(noCache: true);
        }),
      );
}
