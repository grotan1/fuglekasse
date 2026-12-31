import 'dart:convert';

import 'package:fuglekasse_server/src/cameras/ffmpeg.dart';
import 'package:test/test.dart';

void main() {
  /// What ffmpeg says when it is asked to open [address].
  Future<String> open(String address) async {
    final process = await startFfmpeg(address, output: ['-f', 'null', '-']);
    return utf8.decodeStream(process.stderr);
  }

  // Nothing listens on port 1.
  for (final scheme in ['rtsp', 'rtsps']) {
    test('$scheme:// addresses are tried', () async {
      expect(await open('$scheme://127.0.0.1:1/a'), contains('refused'));
    });
  }

  test('other addresses are not opened', () async {
    for (final address in ['file:///etc/hostname', 'http://127.0.0.1:1/a']) {
      expect(await open(address), contains('not on whitelist'));
    }
  });
}
