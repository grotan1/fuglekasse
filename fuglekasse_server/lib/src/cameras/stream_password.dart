import 'dart:convert';
import 'dart:typed_data';

import 'package:pointycastle/export.dart';

/// The password for one path in MediaMTX, made from the password of the server.
///
/// ffmpeg shows the address it sends video to in the list of programs. This one
/// only works for that path, and does not reveal the password of the server.
String streamPassword(String serverPassword, String streamPath) =>
    signature(serverPassword, 'stream:$streamPath');

/// Shows that [text] comes from someone who knows [password], without revealing
/// it. Each use must begin its text with a word of its own.
String signature(String password, String text) {
  final hmac = HMac(SHA256Digest(), 64)
    ..init(KeyParameter(utf8.encode(password)));
  final bytes = hmac.process(utf8.encode(text));
  return [
    for (final byte in bytes) byte.toRadixString(16).padLeft(2, '0'),
  ].join();
}

/// Compares in the same time no matter how much is right, so that a password
/// cannot be guessed bit by bit.
bool samePassword(Object? given, String expected) {
  if (given is! String) return false;
  final a = SHA256Digest().process(Uint8List.fromList(utf8.encode(given)));
  final b = SHA256Digest().process(Uint8List.fromList(utf8.encode(expected)));
  var difference = 0;
  for (var i = 0; i < a.length; i++) {
    difference |= a[i] ^ b[i];
  }
  return difference == 0;
}
