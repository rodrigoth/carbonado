import 'package:carbonado_domain/dto/investment/investment_position.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/entities/investment.dart';

// ---------------------------------------------------------------------------
// Split of the investments between the asset classes
// ---------------------------------------------------------------------------

class Allocation {
  final int totalCents;
  final List<AllocationLevel> levels;
  final RiskSummary risks;
  final List<AllocationHolding> holdings;

  const Allocation({required this.totalCents, required this.levels, required this.risks, required this.holdings});
}

// ---------------------------------------------------------------------------
// Amount, share and target of one asset class
// ---------------------------------------------------------------------------

class AllocationLevel {
  final AssetClass assetClass;
  final int amountCents;
  final int shareTenths;
  final int? targetPercent;

  const AllocationLevel({
    required this.assetClass,
    required this.amountCents,
    required this.shareTenths,
    this.targetPercent,
  });
}

// ---------------------------------------------------------------------------
// Share of the money by risk
// ---------------------------------------------------------------------------

class RiskSummary {
  final int lowPercent;
  final int mediumPercent;
  final int highPercent;

  const RiskSummary({required this.lowPercent, required this.mediumPercent, required this.highPercent});
}

// ---------------------------------------------------------------------------
// Holding with its account
// ---------------------------------------------------------------------------

class AllocationHolding {
  final Account account;
  final InvestmentPosition position;

  const AllocationHolding({required this.account, required this.position});
}
