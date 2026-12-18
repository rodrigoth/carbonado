import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_gui/view/sync/sync_controller.dart';
import 'package:carbonado_gui/view/sync/widgets/sync_content.dart';
import 'package:carbonado_gui/view/sync/widgets/sync_header_bar.dart';
import 'package:carbonado_ui/controller/page_nav_controller.dart';

class SyncView extends StatelessWidget {
  final String pageId;
  final PageNavController pageNavController;

  const SyncView({super.key, required this.pageId, required this.pageNavController});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<SyncController>(
      create: (_) => SyncController(pageId: pageId, pageNavController: pageNavController)..init(),
      child: const Padding(
        padding: EdgeInsets.all(ViewSettings.pagePadding),
        child: Column(
          children: [
            SyncHeaderBar(),
            SizedBox(height: ViewSettings.sectionSpacing),
            Expanded(child: SyncContent()),
          ],
        ),
      ),
    );
  }
}
