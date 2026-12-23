// ---------------------------------------------------------------------------
// Budget month value
// ---------------------------------------------------------------------------

class BudgetMonth {
  static final RegExp _pattern = RegExp(r'^(?<year>\d{4})-(?<month>\d{2})$');
  static final RegExp _patternFr = RegExp(r'^(?<month>\d{2})/(?<year>\d{4})$');
  static final RegExp _yearPattern = RegExp(r'^\d{4}$');
  static const int monthsInYear = 12;
  static const int _yearWidth = 4;
  static const int _monthWidth = 2;

  final int year;
  final int month;

  const BudgetMonth({required this.year, required this.month});

  factory BudgetMonth.forDate(int dateMs, {int? closingDay}) {
    final date = DateTime.fromMillisecondsSinceEpoch(dateMs, isUtc: true);
    final budgetMonth = BudgetMonth(year: date.year, month: date.month);
    return closingDay != null && date.day > closingDay ? budgetMonth.next() : budgetMonth;
  }

  static BudgetMonth? tryParse(String value) {
    final text = value.trim();
    final match = _pattern.firstMatch(text) ?? _patternFr.firstMatch(text);
    if (match == null) {
      return null;
    }
    final month = int.parse(match.namedGroup('month')!);
    if (month < 1 || month > monthsInYear) {
      return null;
    }
    return BudgetMonth(year: int.parse(match.namedGroup('year')!), month: month);
  }

  static int? tryParseYear(String value) {
    final match = _yearPattern.firstMatch(value.trim());
    return match == null ? null : int.parse(match.group(0)!);
  }

  String formatFr() => '${month.toString().padLeft(_monthWidth, '0')}/${year.toString().padLeft(_yearWidth, '0')}';

  int get sortKey => year * monthsInYear + month;

  BudgetMonth next() =>
      month == monthsInYear ? BudgetMonth(year: year + 1, month: 1) : BudgetMonth(year: year, month: month + 1);

  BudgetMonth previous() =>
      month == 1 ? BudgetMonth(year: year - 1, month: monthsInYear) : BudgetMonth(year: year, month: month - 1);

  @override
  bool operator ==(Object other) => other is BudgetMonth && other.year == year && other.month == month;

  @override
  int get hashCode => Object.hash(year, month);

  @override
  String toString() => '${year.toString().padLeft(_yearWidth, '0')}-${month.toString().padLeft(_monthWidth, '0')}';
}
