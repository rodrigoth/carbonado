import 'dart:math';

// ---------------------------------------------------------------------------
// Recovery code
// ---------------------------------------------------------------------------

abstract final class RecoveryCode {
  static const String alphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
  static const int length = 24;
  static const int groupLength = 4;
  static const String separator = '-';
  static const int confirmLength = groupLength;

  static final Random _random = Random.secure();
  static final RegExp _ignored = RegExp('[^A-Z0-9]');

  static String generate() {
    final characters = List.generate(length, (_) => alphabet[_random.nextInt(alphabet.length)]).join();
    return [
      for (var start = 0; start < length; start += groupLength) characters.substring(start, start + groupLength),
    ].join(separator);
  }

  static String normalize(String code) => code.toUpperCase().replaceAll(_ignored, '');

  static bool confirms(String code, String typed) {
    final normalized = normalize(code);
    return normalize(typed) == normalized.substring(normalized.length - confirmLength);
  }
}
