import 'dart:io';

import 'package:serverpod/serverpod.dart';

import 'link_preview.dart';

/// Sends the web app with a link preview in it. Those who make previews only read
/// the page, and do not run the app.
class PageRoute extends Route {
  PageRoute(this._index) : super(methods: {Method.get, Method.head});

  /// The index.html of the web app.
  final File _index;

  @override
  Future<Result> handleCall(Session session, Request request) async {
    final html = await _index.readAsString();
    return Response.ok(
      body: Body.fromString(
        await _withPreview(session, html, request.rawPathParameters[#slug]),
        mimeType: MimeType.html,
      ),
      // Browsers ask each time, as for the rest of the app.
      headers: Headers.build((headers) {
        headers.cacheControl = CacheControlHeader(
          noCache: true,
          privateCache: true,
        );
      }),
    );
  }

  /// The page must open even if the database does not answer. The app then tells
  /// what is wrong, and tries again.
  Future<String> _withPreview(
    Session session,
    String html,
    String? slug,
  ) async {
    try {
      return (await LinkPreview.find(session, slug)).addTo(html);
    } on Exception catch (e, stackTrace) {
      session.log(
        'Could not make a link preview',
        level: LogLevel.warning,
        exception: e,
        stackTrace: stackTrace,
      );
      return html;
    }
  }
}
