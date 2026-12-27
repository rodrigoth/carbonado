// ---------------------------------------------------------------------------
// Bank description reduced to its stable words, in alphabetical order
// ---------------------------------------------------------------------------

class PayeeText {
  static const int referenceDigits = 3;
  static const String _space = ' ';
  static final RegExp _marks = RegExp(r'\p{M}', unicode: true);
  static final RegExp _separators = RegExp(r'[^\p{L}\p{N}]+', unicode: true);
  static final RegExp _digit = RegExp(r'\d');
  static final RegExp _onlyDigits = RegExp(r'^\d+$');
  static const Map<String, String> _letters = {
    'a': 'àáâãäå',
    'ae': 'æ',
    'c': 'ç',
    'e': 'èéêë',
    'i': 'ìíîï',
    'n': 'ñ',
    'o': 'òóôõöø',
    'oe': 'œ',
    'ss': 'ß',
    'u': 'ùúûü',
    'y': 'ýÿ',
  };
  static final Map<String, String> _plainLetters = {
    for (final MapEntry(key: plain, value: accented) in _letters.entries)
      for (final letter in accented.split('')) letter: plain,
  };
  static final RegExp _accented = RegExp('[${_letters.values.join()}]');

  static String of({required String payee, required String notes}) {
    final cleaned = clean(payee);
    return cleaned.isEmpty ? clean(notes) : cleaned;
  }

  static String clean(String text) {
    final words = text
        .toLowerCase()
        .replaceAll(_marks, '')
        .replaceAllMapped(_accented, (match) => _plainLetters[match[0]]!)
        .split(_separators)
        .where((word) => word.isNotEmpty && !_isReference(word))
        .toSet()
        .toList();
    return (words..sort()).join(_space);
  }

  static Set<String> words(String cleaned) => cleaned.split(_space).toSet();

  static bool _isReference(String word) =>
      _onlyDigits.hasMatch(word) || _digit.allMatches(word).length >= referenceDigits;
}
