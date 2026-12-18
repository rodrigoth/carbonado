import 'package:material_ui/material_ui.dart';

// ---------------------------------------------------------------------------
// Application page descriptor
// ---------------------------------------------------------------------------

class AppPage {
  final String id;
  final String label;
  final IconData icon;
  final WidgetBuilder builder;
  final int order;
  final String? category;

  const AppPage({
    required this.id,
    required this.label,
    required this.icon,
    required this.builder,
    required this.order,
    this.category,
  });
}
