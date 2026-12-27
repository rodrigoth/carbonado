import 'package:test/test.dart';
import 'package:carbonado_domain/util/payee_text.dart';

// ---------------------------------------------------------------------------
// Payee text test suite
// ---------------------------------------------------------------------------

void main() {
  test('removes the dates, card numbers and references', () {
    expect(PayeeText.clean('CARTE 12/12 CARREFOUR CITY PARIS 4521'), 'carrefour carte city paris');
    expect(PayeeText.clean('PAIEMENT CB1234 DU 09.01.27 FNAC REF:AB12CD34'), 'du fnac paiement ref');
  });

  test('keeps the short names with a digit', () {
    expect(PayeeText.clean('H2O Piscine'), 'h2o piscine');
  });

  test('removes the accents, also the combining ones', () {
    expect(PayeeText.clean('Électricité GÉNÉRALE Œuvre'), 'electricite generale oeuvre');
    expect(PayeeText.clean('Cafe\u0301'), 'cafe');
  });

  test('keeps the letters of other alphabets', () {
    expect(PayeeText.clean('Магазин 24'), 'магазин');
  });

  test('is the same for repeated words and another order', () {
    expect(PayeeText.clean('MARKET PARIS CARTE PARIS'), PayeeText.clean('CARTE MARKET PARIS'));
  });

  test('uses the notes only when the payee has no word', () {
    expect(PayeeText.of(payee: '', notes: 'CARTE 12/12 Market'), 'carte market');
    expect(PayeeText.of(payee: '4521', notes: 'Market'), 'market');
    expect(PayeeText.of(payee: 'Bistro', notes: 'Market'), 'bistro');
  });

  test('is empty without a word', () {
    expect(PayeeText.clean(' 12/12 *4521* '), isEmpty);
  });
}
