import 'package:test/test.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/util/day_date.dart';

// ---------------------------------------------------------------------------
// Budget month and day date test suite
// ---------------------------------------------------------------------------

int day(String value) => DayDate.parseToMs(value)!;

void main() {
  group('DayDate', () {
    test('parses to UTC midnight and formats back', () {
      final ms = day('2026-10-24');
      expect(ms, DateTime.utc(2026, 10, 24).millisecondsSinceEpoch);
      expect(DayDate.format(ms), '2026-10-24');
    });

    test('parses and formats a French date', () {
      final ms = day('24/10/2026');
      expect(ms, day('2026-10-24'));
      expect(DayDate.formatFr(ms), '24/10/2026');
    });

    test('rejects malformed and impossible dates', () {
      expect(DayDate.parseToMs('24-10-2026'), isNull);
      expect(DayDate.parseToMs('30/02/2026'), isNull);
      expect(DayDate.parseToMs('2026-02-30'), isNull);
      expect(DayDate.parseToMs('2026-13-01'), isNull);
    });
  });

  group('BudgetMonth', () {
    test('parses and formats a French month', () {
      expect(BudgetMonth.tryParse('02/2026'), const BudgetMonth(year: 2026, month: 2));
      expect(BudgetMonth.tryParse('13/2026'), isNull);
      expect(const BudgetMonth(year: 2026, month: 2).formatFr(), '02/2026');
    });

    test('uses the calendar month without a closing day', () {
      expect(BudgetMonth.forDate(day('2026-10-31')), const BudgetMonth(year: 2026, month: 10));
    });

    test('closing day keeps the closing date in the same month', () {
      expect(BudgetMonth.forDate(day('2026-10-23'), closingDay: 23), const BudgetMonth(year: 2026, month: 10));
    });

    test('closing day moves later dates to the next month', () {
      expect(BudgetMonth.forDate(day('2026-10-24'), closingDay: 23), const BudgetMonth(year: 2026, month: 11));
    });

    test('closing day in December rolls over the year', () {
      expect(BudgetMonth.forDate(day('2026-12-28'), closingDay: 23), const BudgetMonth(year: 2027, month: 1));
    });

    test('closing day past the month end keeps the whole month', () {
      expect(BudgetMonth.forDate(day('2026-02-28'), closingDay: 30), const BudgetMonth(year: 2026, month: 2));
    });

    test('parses and formats YYYY-MM', () {
      expect(BudgetMonth.tryParse('2026-11'), const BudgetMonth(year: 2026, month: 11));
      expect(BudgetMonth.tryParse('2026-13'), isNull);
      expect(BudgetMonth.tryParse('11-2026'), isNull);
      expect(const BudgetMonth(year: 2026, month: 3).toString(), '2026-03');
    });

    test('parses YYYY years', () {
      expect(BudgetMonth.tryParseYear('2026'), 2026);
      expect(BudgetMonth.tryParseYear(' 2026 '), 2026);
      expect(BudgetMonth.tryParseYear('26'), isNull);
      expect(BudgetMonth.tryParseYear('2026-11'), isNull);
    });
  });
}
