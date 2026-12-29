// Simulates many viewers of a low-latency HLS stream from MediaMTX.
//
//   dart tool/hls_load_test.dart [playlist-url] [viewers] [seconds]
//
// Every viewer has its own connection and session, waits for each new part the
// way a real player does, and downloads it. A stall is a gap of more than one
// second between parts.
import 'dart:async';
import 'dart:io';

const stallLimit = Duration(seconds: 1);
const requestTimeout = Duration(seconds: 15);

final partPattern = RegExp(r'#EXT-X-PART:.*URI="([^"]+)"');
final sequencePattern = RegExp(r'#EXT-X-MEDIA-SEQUENCE:(\d+)');

/// Traffic is only counted while this is true, so start-up is left out.
var measuring = false;

class Viewer {
  Viewer(this.url);

  final Uri url;
  final client = HttpClient()..connectionTimeout = requestTimeout;

  int bytes = 0;
  int stalls = 0;
  Duration longestGap = Duration.zero;
  bool playing = false;
  String? error;

  Future<List<int>> _get(Uri uri) async {
    final request = await client.getUrl(uri);
    final response = await request.close();
    final body = <int>[];
    await response.forEach(body.addAll);
    if (response.statusCode != 200) {
      throw HttpException('status ${response.statusCode}', uri: uri);
    }
    if (measuring) bytes += body.length;
    return body;
  }

  Future<String> _getText(Uri uri) async =>
      String.fromCharCodes(await _get(uri).timeout(requestTimeout));

  Future<void> run(bool Function() stopped) async {
    try {
      final master = await _getText(url);
      final media = url.resolve(
        master
            .split('\n')
            .firstWhere((l) => l.isNotEmpty && !l.startsWith('#'))
            .trim(),
      );

      var playlist = await _getText(media);
      final seen = <String>{};
      // Start at the live edge instead of downloading the backlog.
      for (final m in partPattern.allMatches(playlist)) {
        seen.add(m[1]!);
      }

      final sinceLastPart = Stopwatch()..start();
      while (!stopped()) {
        final (sequence, part) = _next(playlist);
        playlist = await _getText(
          media.replace(
            queryParameters: {
              ...media.queryParameters,
              '_HLS_msn': '$sequence',
              '_HLS_part': '$part',
            },
          ),
        );
        for (final m in partPattern.allMatches(playlist)) {
          if (!seen.add(m[1]!)) continue;
          await _get(media.resolve(m[1]!)).timeout(requestTimeout);
          final gap = sinceLastPart.elapsed;
          sinceLastPart.reset();
          playing = true;
          if (measuring) {
            if (gap > longestGap) longestGap = gap;
            if (gap > stallLimit) stalls++;
          }
        }
      }
    } catch (e) {
      error = '$e';
    } finally {
      client.close(force: true);
    }
  }

  /// The media sequence number and part index that come next.
  (int, int) _next(String playlist) {
    var sequence = int.parse(sequencePattern.firstMatch(playlist)![1]!);
    var part = 0;
    for (final line in playlist.split('\n')) {
      if (line.startsWith('#EXTINF:')) {
        sequence++;
        part = 0;
      } else if (line.startsWith('#EXT-X-PART:')) {
        part++;
      }
    }
    return (sequence, part);
  }
}

Future<void> main(List<String> args) async {
  final url = Uri.parse(
    args.isNotEmpty ? args[0] : 'http://127.0.0.1:8888/test/index.m3u8',
  );
  final count = args.length > 1 ? int.parse(args[1]) : 50;
  final seconds = args.length > 2 ? int.parse(args[2]) : 30;

  var stop = false;
  final viewers = List.generate(count, (_) => Viewer(url));
  final runs = <Future<void>>[];
  for (final viewer in viewers) {
    runs.add(viewer.run(() => stop));
    await Future<void>.delayed(const Duration(milliseconds: 40));
  }
  await Future<void>.delayed(const Duration(seconds: 5));

  measuring = true;
  final watch = Stopwatch()..start();
  await Future<void>.delayed(Duration(seconds: seconds));
  measuring = false;
  final elapsed = watch.elapsedMilliseconds / 1000;
  stop = true;
  await Future.wait(runs);

  final failed = viewers.where((v) => v.error != null || !v.playing).toList();
  final bytes = viewers.fold(0, (sum, v) => sum + v.bytes);
  final stalls = viewers.fold(0, (sum, v) => sum + v.stalls);
  final gap = viewers
      .map((v) => v.longestGap.inMilliseconds)
      .reduce((a, b) => a > b ? a : b);
  final mbit = bytes * 8 / elapsed / 1e6;

  print(
    'viewers: $count, failed: ${failed.length}, '
    'total: ${mbit.toStringAsFixed(1)} Mbit/s, '
    'per viewer: ${(mbit / count).toStringAsFixed(2)} Mbit/s, '
    'stalls: $stalls, longest gap: $gap ms',
  );
  if (failed.isNotEmpty) {
    print('first error: ${failed.first.error ?? 'no video received'}');
    exitCode = 1;
  }
}
