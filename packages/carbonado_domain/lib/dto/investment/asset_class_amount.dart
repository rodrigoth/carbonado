import 'package:carbonado_domain/entities/investment.dart';

// ---------------------------------------------------------------------------
// Amount of one asset class
// ---------------------------------------------------------------------------

class AssetClassAmount {
  final AssetClass assetClass;
  final int amountCents;

  const AssetClassAmount({required this.assetClass, required this.amountCents});
}
