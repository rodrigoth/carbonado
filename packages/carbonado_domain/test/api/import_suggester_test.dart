import 'package:test/test.dart';
import 'package:carbonado_domain/api/import_suggester.dart';
import 'package:carbonado_domain/dto/import_suggestion.dart';
import 'package:carbonado_domain/dto/staged_transaction.dart';
import 'package:carbonado_domain/entities/transaction.dart';
import 'package:carbonado_domain/util/day_date.dart';

// ---------------------------------------------------------------------------
// Import suggester test suite
// ---------------------------------------------------------------------------

void main() {
  const groceries = 'groceries';
  const health = 'health';
  const gifts = 'gifts';
  var nextId = 0;

  Transaction past(
    String payee,
    String? categoryId, {
    String date = '2026-11-01',
    int amountCents = -1000,
    String? transferAccountId,
  }) => Transaction(
    id: '${nextId++}',
    accountId: 'checking',
    categoryId: categoryId,
    transferAccountId: transferAccountId,
    payee: payee,
    amountCents: amountCents,
    dateOccurred: DayDate.parseToMs(date)!,
    budgetMonth: 11,
    budgetYear: 2026,
  );

  ImportSuggestion? suggest(List<Transaction> history, String payee, {int amountCents = -1000}) =>
      ImportSuggester(history).suggest(
        StagedTransaction(
          id: 'row',
          accountId: 'checking',
          fingerprint: 'row',
          lineIndex: 0,
          dateMs: DayDate.parseToMs('2026-12-01')!,
          payee: payee,
          amountCents: amountCents,
          notes: '',
        ),
      );

  final shops = [
    past('CARTE 01/11 CARREFOUR CITY PARIS 1111', groceries),
    past('CARTE 02/11 PHARMACIE CENTRALE PARIS 2222', health),
    past('CARTE 03/11 LIBRAIRIE DU PARC PARIS 3333', gifts),
    past('CARTE 04/11 BOULANGERIE MARTIN PARIS 4444', groceries),
  ];

  test('the same description with another date and reference gets its category', () {
    expect(suggest(shops, 'CARTE 09/01 CARREFOUR CITY PARIS 7788')?.categoryId, groceries);
  });

  test('a similar description gets the category', () {
    expect(suggest(shops, 'CARTE PHARMACIE CENTRALE LYON')?.categoryId, health);
  });

  test('common words are not enough', () {
    expect(suggest(shops, 'CARTE GARAGE PARIS'), isNull);
  });

  test('an unknown or empty description gets nothing', () {
    expect(suggest(shops, 'NETFLIX'), isNull);
    expect(suggest(shops, '12/12 4521'), isNull);
    expect(suggest(const [], 'NETFLIX'), isNull);
  });

  test('a disagreement gets nothing', () {
    expect(
      suggest([
        for (var count = 0; count < 3; count++) past('AMAZON', groceries),
        for (var count = 0; count < 2; count++) past('AMAZON', gifts),
      ], 'AMAZON'),
      isNull,
    );
  });

  test('four votes of five are enough', () {
    expect(
      suggest([
        for (var count = 0; count < 4; count++) past('AMAZON', groceries),
        past('AMAZON', gifts),
      ], 'AMAZON')?.categoryId,
      groceries,
    );
  });

  test('the similarity limit separates close descriptions', () {
    final history = [past('alpha beta gamma', groceries)];

    expect(suggest(history, 'alpha beta delta')?.categoryId, isNull);
    expect(suggest(history, 'alpha beta')?.categoryId, groceries);
  });

  test('the word order does not hide the most recent transactions', () {
    expect(
      suggest([
        for (var count = 0; count < 5; count++) past('CENTRALE PHARMACIE PARIS', gifts, date: '2026-10-01'),
        for (var count = 0; count < 5; count++) past('PARIS PHARMACIE CENTRALE', health),
      ], 'PHARMACIE CENTRALE PARIS NORD')?.categoryId,
      health,
    );
  });

  test('only the most recent transactions vote', () {
    expect(
      suggest([
        for (var count = 0; count < 20; count++) past('AMAZON', gifts, date: '2026-10-01'),
        for (var count = 0; count < 5; count++) past('AMAZON', groceries),
      ], 'AMAZON')?.categoryId,
      groceries,
    );
  });

  test('the same description wins over the similar ones', () {
    expect(
      suggest([
        past('PHARMACIE CENTRALE', health),
        for (var count = 0; count < 5; count++) past('PHARMACIE CENTRALE NORD', gifts),
      ], 'PHARMACIE CENTRALE')?.categoryId,
      health,
    );
  });

  test('money in and money out are separate', () {
    expect(suggest(shops, 'CARTE CARREFOUR CITY PARIS', amountCents: 1000), isNull);
  });

  test('a transfer suggests its account', () {
    final suggestion = suggest([past('VIREMENT LIVRET', null, transferAccountId: 'savings')], 'VIREMENT LIVRET');

    expect(suggestion, const ImportSuggestion(transferAccountId: 'savings'));
  });
}
