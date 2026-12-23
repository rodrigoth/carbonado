// ---------------------------------------------------------------------------
// Whole units shared in proportion to weights
// ---------------------------------------------------------------------------

List<int> splitProportionally(int total, List<int> weights) {
  final weightSum = weights.fold(BigInt.zero, (sum, weight) => sum + BigInt.from(weight));
  if (weightSum == BigInt.zero) {
    return List.filled(weights.length, 0);
  }
  final products = [for (final weight in weights) BigInt.from(total) * BigInt.from(weight)];
  final shares = [for (final product in products) (product ~/ weightSum).toInt()];
  final byRemainder = List.generate(weights.length, (index) => index)
    ..sort((a, b) {
      final order = (products[b] % weightSum).compareTo(products[a] % weightSum);
      return order != 0 ? order : a.compareTo(b);
    });
  final missing = total - shares.fold<int>(0, (sum, share) => sum + share);
  for (final index in byRemainder.take(missing)) {
    shares[index]++;
  }
  return shares;
}
