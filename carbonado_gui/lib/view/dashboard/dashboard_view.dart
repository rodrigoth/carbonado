import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:carbonado_gui/navigation/transactions_navigator.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_gui/view/dashboard/dashboard_controller.dart';
import 'package:carbonado_gui/view/dashboard/widgets/dashboard_content.dart';
import 'package:carbonado_gui/view/dashboard/widgets/dashboard_header_bar.dart';
import 'package:carbonado_ui/controller/page_nav_controller.dart';

class DashboardView extends StatelessWidget {
  final String pageId;
  final PageNavController pageNavController;
  final TransactionsNavigator transactionsNavigator;

  const DashboardView({
    super.key,
    required this.pageId,
    required this.pageNavController,
    required this.transactionsNavigator,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<DashboardController>(
      create: (_) => DashboardController(
        pageId: pageId,
        pageNavController: pageNavController,
        transactionsNavigator: transactionsNavigator,
      )..init(),
      child: const Padding(
        padding: EdgeInsets.all(ViewSettings.pagePadding),
        child: Column(
          children: [
            DashboardHeaderBar(),
            SizedBox(height: ViewSettings.sectionSpacing),
            Expanded(child: DashboardContent()),
          ],
        ),
      ),
    );
  }
}
