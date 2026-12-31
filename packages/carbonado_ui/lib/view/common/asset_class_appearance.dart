import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/dto/asset_class.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';

// ---------------------------------------------------------------------------
// Icon and color of the asset classes
// ---------------------------------------------------------------------------

class AssetClassAppearance {
  static IconData iconOf(AssetClass? assetClass) => switch (assetClass) {
    AssetClass.stocks => Icons.trending_up,
    AssetClass.bonds => Icons.account_balance_outlined,
    AssetClass.realEstate => Icons.home_work_outlined,
    AssetClass.crypto => Icons.currency_bitcoin,
    AssetClass.guaranteedFunds => Icons.shield_outlined,
    AssetClass.savings => Icons.savings_outlined,
    AssetClass.cash => Icons.payments_outlined,
    AssetClass.other => Icons.category_outlined,
    null => Icons.help_outline,
  };

  static Color colorOf(AssetClass? assetClass) => switch (assetClass) {
    AssetClass.stocks => const Color(0xFF8E24AA),
    AssetClass.bonds => const Color(0xFF1E88E5),
    AssetClass.realEstate => const Color(0xFF6D4C41),
    AssetClass.crypto => const Color(0xFFFB8C00),
    AssetClass.guaranteedFunds => const Color(0xFF00897B),
    AssetClass.savings => const Color(0xFFD81B60),
    AssetClass.cash => const Color(0xFF43A047),
    AssetClass.other => const Color(0xFF546E7A),
    null => const Color(0xFF9E9E9E),
  };
}

// ---------------------------------------------------------------------------
// Asset class badge
// ---------------------------------------------------------------------------

class AssetClassBadge extends StatelessWidget {
  final AssetClass? assetClass;

  const AssetClassBadge(this.assetClass, {super.key});

  @override
  Widget build(BuildContext context) {
    final color = AssetClassAppearance.colorOf(assetClass);

    return Container(
      width: ViewSettings.categoryBadgeSize,
      height: ViewSettings.categoryBadgeSize,
      decoration: BoxDecoration(
        color: color.withValues(alpha: ViewSettings.categoryBadgeAlpha),
        borderRadius: BorderRadius.circular(ViewSettings.fieldRadius),
      ),
      child: Icon(AssetClassAppearance.iconOf(assetClass), size: ViewSettings.categoryBadgeIconSize, color: color),
    );
  }
}
