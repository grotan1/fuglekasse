import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/export.dart';

/// Encrypts the passwords of cameras, and of the mail server for alerts, before
/// they are stored, with AES-256-GCM.
class CameraPasswords {
  /// [hexKey] is 32 random bytes as 64 hexadecimal digits.
  CameraPasswords(String hexKey) : _key = _parseKey(hexKey);

  static const _nonceLength = 12;
  static const _tagBits = 128;

  final Uint8List _key;
  final _random = Random.secure();

  String encrypt(String password) {
    final nonce = Uint8List.fromList(
      List.generate(_nonceLength, (_) => _random.nextInt(256)),
    );
    final encrypted = _cipher(true, nonce).process(utf8.encode(password));
    return base64.encode([...nonce, ...encrypted]);
  }

  /// Throws if [stored] was changed or was encrypted with another key.
  String decrypt(String stored) {
    final bytes = base64.decode(stored);
    final nonce = Uint8List.sublistView(bytes, 0, _nonceLength);
    final encrypted = Uint8List.sublistView(bytes, _nonceLength);
    return utf8.decode(_cipher(false, nonce).process(encrypted));
  }

  GCMBlockCipher _cipher(bool encrypt, Uint8List nonce) =>
      GCMBlockCipher(AESEngine())..init(
        encrypt,
        AEADParameters(KeyParameter(_key), _tagBits, nonce, Uint8List(0)),
      );

  static Uint8List _parseKey(String hexKey) {
    if (!RegExp(r'^[0-9a-fA-F]{64}$').hasMatch(hexKey)) {
      throw ArgumentError(
        'The password "cameraPasswordKey" must be 64 hexadecimal digits. '
        'Create one with: openssl rand -hex 32',
      );
    }
    return Uint8List.fromList([
      for (var i = 0; i < hexKey.length; i += 2)
        int.parse(hexKey.substring(i, i + 2), radix: 16),
    ]);
  }
}
