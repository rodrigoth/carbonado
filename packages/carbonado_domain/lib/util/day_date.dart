// ---------------------------------------------------------------------------
// Calendar day stored as UTC midnight
// ---------------------------------------------------------------------------

class DayDate {
  static final RegExp _pattern = RegExp(r'^(?<year>\d{4})-(?<month>\d{2})-(?<day>\d{2})$');
  static final RegExp _patternFr = RegExp(r'^(?<day>\d{2})/(?<month>\d{2})/(?<year>\d{4})$');
  static const int _yearWidth = 4;
  static const int _partWidth = 2;

  static int? parseToMs(String value) {
    final text = value.trim();
    final match = _pattern.firstMatch(text) ?? _patternFr.firstMatch(text);
    if (match == null) {
      return null;
    }
    final year = int.parse(match.namedGroup('year')!);
    final month = int.parse(match.namedGroup('month')!);
    final day = int.parse(match.namedGroup('day')!);
    final date = DateTime.utc(year, month, day);
    if (date.year != year || date.month != month || date.day != day) {
      return null;
    }
    return date.millisecondsSinceEpoch;
  }

  static String format(int ms) {
    final date = DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
    return '${_pad(date.year, _yearWidth)}-${_pad(date.month, _partWidth)}-${_pad(date.day, _partWidth)}';
  }

  static String formatFr(int ms) {
    final date = DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
    return '${_pad(date.day, _partWidth)}/${_pad(date.month, _partWidth)}/${_pad(date.year, _yearWidth)}';
  }

  static int daysSince(int ms) {
    final now = DateTime.now();
    final today = DateTime.utc(now.year, now.month, now.day);
    final days = today.difference(DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true)).inDays;
    return days < 0 ? 0 : days;
  }

  static String _pad(int value, int width) => value.toString().padLeft(width, '0');
}
