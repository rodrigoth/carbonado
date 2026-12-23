import 'package:test/test.dart';
import 'package:carbonado_domain/util/proportional_split.dart';

// ---------------------------------------------------------------------------
// Proportional split test suite
// ---------------------------------------------------------------------------

void main() {
  test('the parts always total the amount', () {
    expect(splitProportionally(100, [1, 1, 1]), [34, 33, 33]);
    expect(splitProportionally(100000, [140000, 15000, 160000]), [44444, 4762, 50794]);
    expect(splitProportionally(1, [1, 2, 0]), [0, 1, 0]);
  });

  test('very large amounts keep their precision', () {
    expect(splitProportionally(900000000000000, [900000000000000000, 900000000000000000]), [
      450000000000000,
      450000000000000,
    ]);
  });

  test('without weights every part is zero', () {
    expect(splitProportionally(100, [0, 0]), [0, 0]);
  });
}
