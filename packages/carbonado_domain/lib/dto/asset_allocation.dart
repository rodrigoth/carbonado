import 'package:carbonado_domain/dto/asset_class.dart';

// ---------------------------------------------------------------------------
// Total of one asset class, or of the unclassified investments
// ---------------------------------------------------------------------------

class AssetAllocationLine {
  final AssetClass? assetClass;
  final int cents;

  const AssetAllocationLine({required this.assetClass, required this.cents});
}

// ---------------------------------------------------------------------------
// Allocation of all investments by asset class
// ---------------------------------------------------------------------------

class AssetAllocation {
  final List<AssetAllocationLine> lines;

  const AssetAllocation({required this.lines});

  int get totalCents => lines.fold(0, (sum, line) => sum + line.cents);

  double rateOf(AssetAllocationLine line) => line.cents / totalCents;
}
