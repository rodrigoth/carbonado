import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/page_header_bar.dart';
import 'package:carbonado_ui/view/common/page_icons.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_gui/view/dashboard/dashboard_controller.dart';
import 'package:carbonado_ui/widgets/dropdown_widget.dart';

class DashboardHeaderBar extends StatelessWidget {
  const DashboardHeaderBar({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<DashboardController>();
    final loc = AppLocalizations.of(context)!;

    return PageHeaderBar(
      icon: PageIcons.dashboard,
      title: loc.nav_dashboard,
      actions: (_) => [
        SizedBox(
          width: ViewSettings.yearFilterWidth,
          child: DropdownWidget<int>(
            value: controller.year,
            items: controller.years,
            labelOf: (year) => '$year',
            onChanged: controller.selectYear,
            icon: Icons.event_outlined,
            hintText: loc.dashboard_year,
          ),
        ),
      ],
    );
  }
}
