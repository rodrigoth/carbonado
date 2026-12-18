import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/entities/category.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';

// ---------------------------------------------------------------------------
// Category icons and colors
// ---------------------------------------------------------------------------

class CategoryAppearance {
  static const List<IconData> icons = [
    Icons.shopping_cart_outlined,
    Icons.home_outlined,
    Icons.restaurant_outlined,
    Icons.directions_car_outlined,
    Icons.local_gas_station_outlined,
    Icons.bolt_outlined,
    Icons.water_drop_outlined,
    Icons.wifi,
    Icons.phone_android,
    Icons.local_hospital_outlined,
    Icons.school_outlined,
    Icons.fitness_center,
    Icons.pets_outlined,
    Icons.child_care,
    Icons.checkroom,
    Icons.movie_outlined,
    Icons.flight_outlined,
    Icons.card_giftcard,
    Icons.payments_outlined,
    Icons.work_outline,
    Icons.savings_outlined,
    Icons.account_balance_outlined,
    Icons.trending_up,
    Icons.receipt_long_outlined,
  ];

  static const List<Color> colors = [
    Color(0xFF1E88E5),
    Color(0xFF3949AB),
    Color(0xFF8E24AA),
    Color(0xFFD81B60),
    Color(0xFFE53935),
    Color(0xFFFB8C00),
    Color(0xFFFFB300),
    Color(0xFF43A047),
    Color(0xFF00897B),
    Color(0xFF00ACC1),
    Color(0xFF6D4C41),
    Color(0xFF546E7A),
  ];

  static IconData iconOf(int code) => icons.firstWhere((icon) => icon.codePoint == code, orElse: () => icons.first);

  static Color colorOf(int value) => Color(value);
}

// ---------------------------------------------------------------------------
// Category badge
// ---------------------------------------------------------------------------

class CategoryBadge extends StatelessWidget {
  final Category category;
  final double size;
  final double iconSize;

  const CategoryBadge(
    this.category, {
    super.key,
    this.size = ViewSettings.categoryBadgeSize,
    this.iconSize = ViewSettings.categoryBadgeIconSize,
  });

  @override
  Widget build(BuildContext context) {
    final color = CategoryAppearance.colorOf(category.colorValue);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: ViewSettings.categoryBadgeAlpha),
        shape: BoxShape.circle,
      ),
      child: Icon(
        CategoryAppearance.iconOf(category.iconCode),
        size: iconSize,
        color: color,
      ),
    );
  }
}
