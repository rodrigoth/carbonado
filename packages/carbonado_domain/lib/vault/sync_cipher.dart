import 'dart:convert';
import 'dart:typed_data';

import 'package:carbonado_domain/vault/slot_cipher.dart';
import 'package:cryptography/cryptography.dart';

// ---------------------------------------------------------------------------
// Sync cipher: encrypts the sync files
// ---------------------------------------------------------------------------

class SyncCipher {
  static const int version = 2;
  static const int _nonceLength = 24;
  static const int _macLength = 16;

  final Uint8List _key;
  final Xchacha20 _aead = Xchacha20.poly1305Aead();

  SyncCipher(this._key);

  Future<Uint8List> encrypt(List<int> content) async {
    final nonce = SlotCipher.randomBytes(_nonceLength);
    final box = await _aead.encrypt(content, secretKey: SecretKey(_key), nonce: nonce);
    return utf8.encode(
      jsonEncode({
        'version': version,
        'nonce': base64Encode(nonce),
        'data': base64Encode([...box.cipherText, ...box.mac.bytes]),
      }),
    );
  }

  Future<List<int>?> decrypt(List<int> bytes) async {
    try {
      final json = jsonDecode(utf8.decode(bytes));
      if (json case {'version': version, 'nonce': final String nonce, 'data': final String data}) {
        final sealed = base64Decode(data);
        if (sealed.length < _macLength) return null;
        final cipherLength = sealed.length - _macLength;
        final box = SecretBox(
          sealed.sublist(0, cipherLength),
          nonce: base64Decode(nonce),
          mac: Mac(sealed.sublist(cipherLength)),
        );
        return await _aead.decrypt(box, secretKey: SecretKey(_key));
      }
      return null;
    } on FormatException {
      return null;
    } on ArgumentError {
      return null;
    } on SecretBoxAuthenticationError {
      return null;
    }
  }
}
