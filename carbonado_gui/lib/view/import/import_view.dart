import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_gui/view/import/import_controller.dart';
import 'package:carbonado_gui/view/import/widgets/import_content.dart';
import 'package:carbonado_gui/view/import/widgets/import_header_bar.dart';
import 'package:carbonado_ui/controller/page_nav_controller.dart';

class ImportView extends StatelessWidget {
  final String pageId;
  final PageNavController pageNavController;

  const ImportView({super.key, required this.pageId, required this.pageNavController});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ImportController>(
      create: (_) => ImportController(pageId: pageId, pageNavController: pageNavController)..init(),
      child: const Padding(
        padding: EdgeInsets.all(ViewSettings.pagePadding),
        child: Column(
          children: [
            ImportHeaderBar(),
            SizedBox(height: ViewSettings.sectionSpacing),
            Expanded(child: ImportContent()),
          ],
        ),
      ),
    );
  }
}
