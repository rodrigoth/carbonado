import 'dart:math';

// ---------------------------------------------------------------------------
// Random id generator
// ---------------------------------------------------------------------------

const int idBytes = 16;
const int _byteValues = 256;
const int _hexRadix = 16;
const int _hexByteWidth = 2;

final Random _random = Random.secure();

String newId() => List.generate(
  idBytes,
  (_) => _random.nextInt(_byteValues).toRadixString(_hexRadix).padLeft(_hexByteWidth, '0'),
).join();
