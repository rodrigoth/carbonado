// ---------------------------------------------------------------------------
// Date pattern like dd/MM/yyyy
// ---------------------------------------------------------------------------

enum _DatePart { day, month, year, shortYear }

class _DateToken {
  final String text;
  final _DatePart part;
  final String group;

  const _DateToken(this.text, this.part, this.group);
}

class DatePattern {
  static const String _yearGroup = r'(\d{4})';
  static const String _shortYearGroup = r'(\d{2})';
  static const String _dayOrMonthGroup = r'(\d{1,2})';
  static const int _shortYearBase = 2000;
  static const List<_DateToken> _tokens = [
    _DateToken('yyyy', _DatePart.year, _yearGroup),
    _DateToken('yy', _DatePart.shortYear, _shortYearGroup),
    _DateToken('MM', _DatePart.month, _dayOrMonthGroup),
    _DateToken('M', _DatePart.month, _dayOrMonthGroup),
    _DateToken('dd', _DatePart.day, _dayOrMonthGroup),
    _DateToken('d', _DatePart.day, _dayOrMonthGroup),
  ];

  final RegExp _regex;
  final List<_DatePart> _parts;

  const DatePattern._(this._regex, this._parts);

  static DatePattern? tryParse(String format) {
    final pattern = StringBuffer('^');
    final parts = <_DatePart>[];
    var index = 0;
    while (index < format.length) {
      final token = _tokens.where((token) => format.startsWith(token.text, index)).firstOrNull;
      if (token == null) {
        pattern.write(RegExp.escape(format[index]));
        index++;
      } else {
        parts.add(token.part);
        pattern.write(token.group);
        index += token.text.length;
      }
    }

    final years = parts.where((part) => part == _DatePart.year || part == _DatePart.shortYear).length;
    final months = parts.where((part) => part == _DatePart.month).length;
    final days = parts.where((part) => part == _DatePart.day).length;
    if (years != 1 || months != 1 || days != 1) {
      return null;
    }
    return DatePattern._(RegExp(pattern.toString()), parts);
  }

  int? parseToMs(String value) {
    final match = _regex.firstMatch(value.trim());
    if (match == null) {
      return null;
    }
    var year = 0;
    var month = 0;
    var day = 0;
    for (var index = 0; index < _parts.length; index++) {
      final number = int.parse(match.group(index + 1)!);
      switch (_parts[index]) {
        case _DatePart.day:
          day = number;
        case _DatePart.month:
          month = number;
        case _DatePart.year:
          year = number;
        case _DatePart.shortYear:
          year = _shortYearBase + number;
      }
    }
    final date = DateTime.utc(year, month, day);
    if (date.year != year || date.month != month || date.day != day) {
      return null;
    }
    return date.millisecondsSinceEpoch;
  }
}
