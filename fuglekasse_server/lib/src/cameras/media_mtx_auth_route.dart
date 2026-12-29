import 'dart:convert';

import 'package:serverpod/serverpod.dart';

import '../birdhouses/birdhouse_access.dart';
import '../video_config.dart';

/// MediaMTX asks here before it lets anyone watch, send video or use its
/// control API.
///
/// See `authHTTPAddress` in deploy/mediamtx.yml. Must not be reachable from
/// the internet.
class MediaMtxAuthRoute extends Route {
  MediaMtxAuthRoute(this._serverPassword) : super(methods: {Method.post});

  /// The password the server itself uses.
  final String _serverPassword;

  @override
  Future<Result> handleCall(Session session, Request request) async {
    final Object? question;
    try {
      question = jsonDecode(await request.readAsString(maxLength: 16 * 1024));
    } on FormatException {
      return Response.badRequest();
    }
    if (question is! Map) return Response.badRequest();

    // Only the server itself sends video to MediaMTX, see SilentVideo.
    final allowed = switch (question['action']) {
      'read' => _isServer(question) || await _isVisitor(session, question),
      'publish' || 'api' => _isServer(question),
      _ => false,
    };
    // MediaMTX wants 401 here, so that players are asked to sign in.
    return allowed ? Response.ok() : Response.unauthorized();
  }

  bool _isServer(Map question) =>
      question['user'] == mediaMtxUser &&
      question['password'] == _serverPassword;

  Future<bool> _isVisitor(Session session, Map question) async {
    final path = question['path'];
    return question['protocol'] == 'hls' &&
        path is String &&
        await BirdhouseAccess.mayWatch(session, path);
  }
}
