import 'package:carbonado_domain/dto/key_slot.dart';

// ---------------------------------------------------------------------------
// Key record: one slot, or the mark that it was removed
// ---------------------------------------------------------------------------

class KeyRecord {
  static const int version = 1;

  final String id;
  final String keyId;
  final int updatedMs;
  final KeySlot? slot;
  final String mac;

  const KeyRecord({required this.id, required this.keyId, required this.updatedMs, required this.mac, this.slot});

  Map<String, Object?> signedFields() => {
    'version': version,
    'keyId': keyId,
    'id': id,
    'updatedMs': updatedMs,
    'slot': slot?.toJson(),
  };

  Map<String, Object?> toJson() => {...signedFields(), 'mac': mac};

  static KeyRecord fromJson(Object? json) {
    if (json case {
      'version': version,
      'keyId': final String keyId,
      'id': final String id,
      'updatedMs': final int updatedMs,
      'slot': final Object? slot,
      'mac': final String mac,
    }) {
      return KeyRecord(
        id: id,
        keyId: keyId,
        updatedMs: updatedMs,
        slot: slot == null ? null : KeySlot.fromJson(slot),
        mac: mac,
      );
    }
    throw FormatException('Invalid key record: $json');
  }
}
