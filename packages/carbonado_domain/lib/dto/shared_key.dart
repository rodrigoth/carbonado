import 'dart:typed_data';

import 'package:carbonado_domain/dto/key_record.dart';

// ---------------------------------------------------------------------------
// Master key opened from the key files on the server
// ---------------------------------------------------------------------------

class SharedKey {
  final Uint8List masterKey;
  final List<KeyRecord> records;
  final bool isAgent;

  const SharedKey({required this.masterKey, required this.records, required this.isAgent});
}
