import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_gui/view/history/history_controller.dart';
import 'package:carbonado_gui/view/history/widgets/history_content.dart';
import 'package:carbonado_gui/view/history/widgets/history_header_bar.dart';
import 'package:carbonado_ui/controller/page_nav_controller.dart';

class HistoryView extends StatelessWidget {
  final String pageId;
  final PageNavController pageNavController;

  const HistoryView({super.key, required this.pageId, required this.pageNavController});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<HistoryController>(
      create: (_) => HistoryController(pageId: pageId, pageNavController: pageNavController)..init(),
      child: const Padding(
        padding: EdgeInsets.all(ViewSettings.pagePadding),
        child: Column(
          children: [
            HistoryHeaderBar(),
            SizedBox(height: ViewSettings.sectionSpacing),
            Expanded(child: HistoryContent()),
          ],
        ),
      ),
    );
  }
}
