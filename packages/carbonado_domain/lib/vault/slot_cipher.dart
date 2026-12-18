import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:carbonado_domain/dto/key_slot.dart';
import 'package:cryptography/cryptography.dart';

// ---------------------------------------------------------------------------
// Slot cipher: wraps and unwraps the master key
// ---------------------------------------------------------------------------

abstract final class SlotCipher {
  static const int keyLength = 32;
  static const int saltLength = 16;
  static const int _nonceLength = 24;
  static const int _macLength = 16;
  static const int _byteValues = 256;
  static const String _recoveryInfo = 'carbonado recovery slot';
  static const String _agentInfo = 'carbonado agent slot';
  static const Argon2Params defaultArgon2 = Argon2Params(memoryKiB: 65536, iterations: 3, parallelism: 1);

  static final Random _random = Random.secure();
  static final Xchacha20 _aead = Xchacha20.poly1305Aead();

  static Uint8List randomBytes(int length) =>
      Uint8List.fromList(List<int>.generate(length, (_) => _random.nextInt(_byteValues)));

  static Future<KeySlot> passwordSlot({
    required String id,
    required String name,
    required String password,
    required Uint8List masterKey,
    required Argon2Params argon2,
  }) async {
    final salt = randomBytes(saltLength);
    final key = await _passwordKey(password, salt, argon2);
    return _wrap(
      id: id,
      type: KeySlotType.password,
      name: name,
      argon2: argon2,
      salt: salt,
      key: key,
      masterKey: masterKey,
    );
  }

  static Future<KeySlot> recoverySlot({required String id, required String code, required Uint8List masterKey}) async {
    final salt = randomBytes(saltLength);
    final key = await _randomSecretKey(code, salt, _recoveryInfo);
    return _wrap(id: id, type: KeySlotType.recovery, salt: salt, key: key, masterKey: masterKey);
  }

  static Future<KeySlot> agentSlot({
    required String id,
    required String name,
    required String token,
    required Uint8List masterKey,
  }) async {
    final salt = randomBytes(saltLength);
    final key = await _randomSecretKey(token, salt, _agentInfo);
    return _wrap(
      id: id,
      type: KeySlotType.agent,
      name: name,
      createdMs: DateTime.now().millisecondsSinceEpoch,
      salt: salt,
      key: key,
      masterKey: masterKey,
    );
  }

  static Future<Uint8List?> open(KeySlot slot, String secret) async {
    final argon2 = slot.argon2;
    final key = argon2 == null
        ? await _randomSecretKey(secret, slot.salt, slot.type == KeySlotType.agent ? _agentInfo : _recoveryInfo)
        : await _passwordKey(secret, slot.salt, argon2);
    final cipherLength = slot.wrappedKey.length - _macLength;
    final box = SecretBox(
      slot.wrappedKey.sublist(0, cipherLength),
      nonce: slot.nonce,
      mac: Mac(slot.wrappedKey.sublist(cipherLength)),
    );
    try {
      return Uint8List.fromList(await _aead.decrypt(box, secretKey: SecretKey(key)));
    } on SecretBoxAuthenticationError {
      return null;
    } finally {
      key.fillRange(0, key.length, 0);
    }
  }

  static Future<KeySlot> _wrap({
    required String id,
    required KeySlotType type,
    required Uint8List salt,
    required Uint8List key,
    required Uint8List masterKey,
    String? name,
    int? createdMs,
    Argon2Params? argon2,
  }) async {
    final nonce = randomBytes(_nonceLength);
    final box = await _aead.encrypt(masterKey, secretKey: SecretKey(key), nonce: nonce);
    key.fillRange(0, key.length, 0);
    return KeySlot(
      id: id,
      type: type,
      name: name,
      createdMs: createdMs,
      argon2: argon2,
      salt: salt,
      nonce: nonce,
      wrappedKey: Uint8List.fromList([...box.cipherText, ...box.mac.bytes]),
    );
  }

  static Future<Uint8List> _passwordKey(String password, Uint8List salt, Argon2Params argon2) => Isolate.run(() async {
    final algorithm = Argon2id(
      memory: argon2.memoryKiB,
      iterations: argon2.iterations,
      parallelism: argon2.parallelism,
      hashLength: keyLength,
    );
    final key = await algorithm.deriveKey(secretKey: SecretKey(utf8.encode(password)), nonce: salt);
    return Uint8List.fromList(await key.extractBytes());
  });

  static Future<Uint8List> _randomSecretKey(String secret, Uint8List salt, String info) async {
    final algorithm = Hkdf(hmac: Hmac.sha256(), outputLength: keyLength);
    final key = await algorithm.deriveKey(
      secretKey: SecretKey(utf8.encode(secret)),
      nonce: salt,
      info: utf8.encode(info),
    );
    return Uint8List.fromList(await key.extractBytes());
  }
}
