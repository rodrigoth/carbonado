import 'dart:typed_data';

// ---------------------------------------------------------------------------
// Test master key
// ---------------------------------------------------------------------------

const int _keyLength = 32;
const int _keyByte = 7;

final Uint8List testKey = Uint8List.fromList(List.filled(_keyLength, _keyByte));
