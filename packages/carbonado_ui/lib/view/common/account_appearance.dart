import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_ui/view/common/category_appearance.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';

// ---------------------------------------------------------------------------
// Account icons and colors
// ---------------------------------------------------------------------------

class AccountAppearance {
  static const List<IconData> icons = [
    Icons.account_balance_outlined,
    Icons.account_balance_wallet_outlined,
    Icons.credit_card,
    Icons.payments_outlined,
    Icons.savings_outlined,
    Icons.trending_up,
    Icons.currency_bitcoin,
    Icons.home_outlined,
    Icons.directions_car_outlined,
    Icons.work_outline,
    Icons.card_giftcard,
    Icons.lock_outline,
  ];

  static List<Color> get colors => CategoryAppearance.colors;

  static IconData iconOf(int code) => icons.firstWhere((icon) => icon.codePoint == code, orElse: () => icons.first);

  static Color colorOf(int value) => Color(value);
}

// ---------------------------------------------------------------------------
// Account badge
// ---------------------------------------------------------------------------

class AccountBadge extends StatelessWidget {
  final Account account;
  final double size;
  final double iconSize;

  const AccountBadge(
    this.account, {
    super.key,
    this.size = ViewSettings.categoryBadgeSize,
    this.iconSize = ViewSettings.categoryBadgeIconSize,
  });

  @override
  Widget build(BuildContext context) {
    final color = AccountAppearance.colorOf(account.colorValue);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: ViewSettings.categoryBadgeAlpha),
        shape: BoxShape.circle,
      ),
      child: Icon(AccountAppearance.iconOf(account.iconCode), size: iconSize, color: color),
    );
  }
}
