import 'dart:convert';
import 'dart:typed_data';

// ---------------------------------------------------------------------------
// Key slot: the master key encrypted with one secret
// ---------------------------------------------------------------------------

enum KeySlotType { password, recovery, agent }

class Argon2Params {
  static const String algorithm = 'argon2id';

  final int memoryKiB;
  final int iterations;
  final int parallelism;

  const Argon2Params({required this.memoryKiB, required this.iterations, required this.parallelism});
}

class KeySlot {
  static const String cipher = 'xchacha20-poly1305';
  static const String hkdfAlgorithm = 'hkdf-sha256';

  final String id;
  final KeySlotType type;
  final String? name;
  final int? createdMs;
  final Argon2Params? argon2;
  final Uint8List salt;
  final Uint8List nonce;
  final Uint8List wrappedKey;

  const KeySlot({
    required this.id,
    required this.type,
    required this.salt,
    required this.nonce,
    required this.wrappedKey,
    this.name,
    this.createdMs,
    this.argon2,
  });

  Map<String, Object?> toJson() {
    final params = argon2;
    return {
      'id': id,
      'type': type.name,
      if (name != null) 'name': name,
      if (createdMs != null) 'createdMs': createdMs,
      'kdf': {
        'algorithm': params == null ? hkdfAlgorithm : Argon2Params.algorithm,
        if (params != null) ...{
          'memoryKiB': params.memoryKiB,
          'iterations': params.iterations,
          'parallelism': params.parallelism,
        },
        'salt': base64Encode(salt),
      },
      'cipher': cipher,
      'nonce': base64Encode(nonce),
      'wrappedKey': base64Encode(wrappedKey),
    };
  }

  static KeySlot fromJson(Object? json) {
    if (json case {
      'id': final String id,
      'type': final String type,
      'kdf': {'algorithm': final String algorithm, 'salt': final String salt} && final Map<String, Object?> kdf,
      'cipher': cipher,
      'nonce': final String nonce,
      'wrappedKey': final String wrappedKey,
    }) {
      final slotType = KeySlotType.values.asNameMap()[type];
      if (slotType != null) {
        return KeySlot(
          id: id,
          type: slotType,
          name: json['name'] as String?,
          createdMs: json['createdMs'] as int?,
          argon2: algorithm == Argon2Params.algorithm ? _argon2FromJson(kdf) : null,
          salt: base64Decode(salt),
          nonce: base64Decode(nonce),
          wrappedKey: base64Decode(wrappedKey),
        );
      }
    }
    throw FormatException('Invalid key slot: $json');
  }

  static Argon2Params _argon2FromJson(Map<String, Object?> kdf) {
    if (kdf case {
      'memoryKiB': final int memory,
      'iterations': final int iterations,
      'parallelism': final int parallelism,
    }) {
      return Argon2Params(memoryKiB: memory, iterations: iterations, parallelism: parallelism);
    }
    throw FormatException('Invalid Argon2id parameters: $kdf');
  }
}
