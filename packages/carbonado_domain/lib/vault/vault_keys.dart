import 'dart:convert';
import 'dart:typed_data';

import 'package:carbonado_domain/dto/key_record.dart';
import 'package:carbonado_domain/dto/key_slot.dart';
import 'package:crypto/crypto.dart';

// ---------------------------------------------------------------------------
// Values derived from the master key, and key record signatures
// ---------------------------------------------------------------------------

abstract final class VaultKeys {
  static const String _keyIdLabel = 'carbonado key id';
  static const String _recordLabel = 'carbonado key record';
  static const String _syncLabel = 'carbonado sync files';
  static const String _accountLabel = 'carbonado webdav account';
  static const int _keyIdLength = 32;

  static String keyId(Uint8List masterKey) => _derive(masterKey, _keyIdLabel).toString().substring(0, _keyIdLength);

  static Uint8List syncKey(Uint8List masterKey) => Uint8List.fromList(_derive(masterKey, _syncLabel).bytes);

  static Uint8List accountKey(Uint8List masterKey) => Uint8List.fromList(_derive(masterKey, _accountLabel).bytes);

  static KeyRecord sign({required String id, required Uint8List masterKey, required int updatedMs, KeySlot? slot}) {
    final unsigned = KeyRecord(id: id, keyId: keyId(masterKey), updatedMs: updatedMs, slot: slot, mac: '');
    return KeyRecord(id: id, keyId: unsigned.keyId, updatedMs: updatedMs, slot: slot, mac: _mac(unsigned, masterKey));
  }

  static bool verify(KeyRecord record, Uint8List masterKey) =>
      record.keyId == keyId(masterKey) && record.mac == _mac(record, masterKey);

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  static String _mac(KeyRecord record, Uint8List masterKey) => Hmac(
    sha256,
    _derive(masterKey, _recordLabel).bytes,
  ).convert(utf8.encode(jsonEncode(record.signedFields()))).toString();

  static Digest _derive(Uint8List masterKey, String label) => Hmac(sha256, masterKey).convert(utf8.encode(label));
}
