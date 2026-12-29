import 'dart:convert';

import 'package:http/http.dart' as http;

import '../video_config.dart';

/// Talks to MediaMTX's control API.
/// See https://github.com/bluenviron/mediamtx/blob/v1.23.0/api/openapi.yaml
class MediaMtx {
  /// The source of a path that MediaMTX does not fetch itself, because the
  /// server sends video to it.
  static const sentByServer = 'publisher';

  MediaMtx(this._baseUrl, {required String password})
    : _login = base64.encode(utf8.encode('$mediaMtxUser:$password'));

  static const _timeout = Duration(seconds: 5);

  final String _baseUrl;
  final String _login;
  final _http = http.Client();

  /// The paths MediaMTX is set up with.
  Future<Set<String>> paths() async => {
    for (final path in await _list('/v3/config/paths/list'))
      path['name'] as String,
  };

  /// How many bytes each connected path has received since it connected.
  Future<Map<String, int>> receivedBytes() async => {
    for (final path in await _list('/v3/paths/list'))
      if (path['online'] == true)
        path['name'] as String: path['inboundBytes'] as int,
  };

  Future<void> addPath(String name, String source) =>
      _send('POST', '/v3/config/paths/add/$name', _pathConfig(source));

  Future<void> updatePath(String name, String source) =>
      _send('PATCH', '/v3/config/paths/patch/$name', _pathConfig(source));

  Future<void> removePath(String name) =>
      _send('DELETE', '/v3/config/paths/delete/$name');

  /// Disconnects everyone who watches one of [paths].
  Future<void> disconnectViewers(Set<String> paths) async {
    for (final session in await _list('/v3/hls/sessions/list')) {
      if (paths.contains(session['path'])) {
        await _send('POST', '/v3/hls/sessions/kick/${session['id']}');
      }
    }
  }

  // UDP often loses packets over Wi-Fi, which shows as grey smears.
  static Map<String, String> _pathConfig(String source) => {
    'source': source,
    'rtspTransport': 'tcp',
  };

  Future<List<Map<String, dynamic>>> _list(String path) async {
    final items = <Map<String, dynamic>>[];
    var page = 0;
    int pageCount;
    do {
      final body = await _send('GET', '$path?itemsPerPage=100&page=$page');
      final json = jsonDecode(body) as Map<String, dynamic>;
      items.addAll((json['items'] as List).cast());
      pageCount = json['pageCount'] as int;
      page++;
    } while (page < pageCount);
    return items;
  }

  Future<String> _send(
    String method,
    String path, [
    Map<String, String>? body,
  ]) async {
    final request = http.Request(method, Uri.parse('$_baseUrl$path'));
    request.headers['authorization'] = 'Basic $_login';
    if (body != null) {
      request.headers['content-type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    final response = await _http
        .send(request)
        .then(http.Response.fromStream)
        .timeout(_timeout);
    if (response.statusCode >= 300) {
      // The body is left out because it can repeat a camera address.
      throw http.ClientException(
        'MediaMTX answered ${response.statusCode} to $method',
        request.url,
      );
    }
    return response.body;
  }
}
