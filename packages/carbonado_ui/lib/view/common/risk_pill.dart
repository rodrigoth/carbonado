import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/entities/investment.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_ui/theme/status_colors.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';

// ---------------------------------------------------------------------------
// Risk of an asset class
// ---------------------------------------------------------------------------

class RiskPill extends StatelessWidget {
  final AssetClass assetClass;

  const RiskPill(this.assetClass, {super.key});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: InvestmentStrings.riskExplanations[assetClass.name]!,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: ViewSettings.pillPaddingHorizontal,
          vertical: ViewSettings.pillPaddingVertical,
        ),
        decoration: BoxDecoration(
          color: riskColor(assetClass.risk),
          borderRadius: BorderRadius.circular(ViewSettings.pillRadius),
        ),
        child: Text(
          toBeginningOfSentenceCase(InvestmentStrings.riskLevels[assetClass.risk.name]!),
          maxLines: 1,
          style: const TextStyle(
            fontSize: ViewSettings.pillFontSize,
            fontWeight: FontWeight.w600,
            color: StatusColors.onStatus,
          ),
        ),
      ),
    );
  }
}

Color riskColor(RiskLevel risk) => switch (risk) {
  RiskLevel.veryLow => StatusColors.riskVeryLow,
  RiskLevel.low => StatusColors.riskLow,
  RiskLevel.medium => StatusColors.riskMedium,
  RiskLevel.high => StatusColors.riskHigh,
  RiskLevel.veryHigh => StatusColors.riskVeryHigh,
};
