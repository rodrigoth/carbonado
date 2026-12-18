import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:carbonado_gui/view/categories/categories_controller.dart';
import 'package:carbonado_gui/view/categories/widgets/categories_content.dart';
import 'package:carbonado_gui/view/categories/widgets/categories_header_bar.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_ui/controller/page_nav_controller.dart';

class CategoriesView extends StatelessWidget {
  final String pageId;
  final PageNavController pageNavController;

  const CategoriesView({super.key, required this.pageId, required this.pageNavController});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<CategoriesController>(
      create: (_) => CategoriesController(pageId: pageId, pageNavController: pageNavController)..init(),
      child: const Padding(
        padding: EdgeInsets.all(ViewSettings.pagePadding),
        child: Column(
          children: [
            CategoriesHeaderBar(),
            SizedBox(height: ViewSettings.sectionSpacing),
            Expanded(child: CategoriesContent()),
          ],
        ),
      ),
    );
  }
}
