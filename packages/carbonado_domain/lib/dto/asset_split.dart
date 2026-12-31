import 'package:carbonado_domain/dto/asset_class.dart';

// ---------------------------------------------------------------------------
// Amount of one asset class
// ---------------------------------------------------------------------------

class AssetAmount {
  final AssetClass assetClass;
  final int cents;

  const AssetAmount({required this.assetClass, required this.cents});
}

// ---------------------------------------------------------------------------
// Last known split of an investment between asset classes
// ---------------------------------------------------------------------------

class AssetSplit {
  static const AssetSplit unclassified = AssetSplit([]);
  static const int _singleWeight = 1;
  static const String _entrySeparator = ',';
  static const String _codeSeparator = ':';

  final List<AssetAmount> amounts;

  const AssetSplit(this.amounts);

  AssetSplit.single(AssetClass assetClass) : this([AssetAmount(assetClass: assetClass, cents: _singleWeight)]);

  factory AssetSplit.decode(String text) => text.isEmpty
      ? unclassified
      : AssetSplit([for (final part in text.split(_entrySeparator)) _decodeAmount(part)]);

  bool get isUnclassified => amounts.isEmpty;

  bool get isMixed => amounts.length > 1;

  int get totalCents => amounts.fold(0, (sum, amount) => sum + amount.cents);

  AssetSplit get normalized => amounts.length == 1 ? AssetSplit.single(amounts.single.assetClass) : this;

  String encode() =>
      amounts.map((amount) => '${amount.assetClass.code}$_codeSeparator${amount.cents}').join(_entrySeparator);

  List<AssetAmount> allocate(int balanceCents) {
    final total = BigInt.from(totalCents);
    final shares = <AssetAmount>[];
    var weight = 0;
    var allocatedCents = 0;
    for (final amount in amounts) {
      weight += amount.cents;
      final throughCents =
          (BigInt.from(balanceCents) * BigInt.from(weight) ~/ total).toInt();
      shares.add(AssetAmount(assetClass: amount.assetClass, cents: throughCents - allocatedCents));
      allocatedCents = throughCents;
    }
    return shares;
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  static AssetAmount _decodeAmount(String text) {
    final [code, cents] = text.split(_codeSeparator);
    return AssetAmount(
      assetClass: AssetClass.fromCode(code) ?? AssetClass.other,
      cents: int.parse(cents),
    );
  }
}
