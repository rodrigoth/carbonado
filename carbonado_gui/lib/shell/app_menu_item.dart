import 'package:material_ui/material_ui.dart';

// ---------------------------------------------------------------------------
// Menu item
// ---------------------------------------------------------------------------

class MenuItem {
  final IconData icon;
  final String label;
  final String? category;
  final bool hasDot;

  const MenuItem({required this.icon, required this.label, this.category, this.hasDot = false});
}
