import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:carbonado_gui/view/ai_chat/ai_chat_controller.dart';
import 'package:carbonado_gui/view/ai_chat/widgets/ai_chat_content.dart';
import 'package:carbonado_gui/view/ai_chat/widgets/ai_chat_header_bar.dart';
import 'package:carbonado_ui/controller/page_nav_controller.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';

class AiChatView extends StatelessWidget {
  final String pageId;
  final PageNavController pageNavController;

  const AiChatView({super.key, required this.pageId, required this.pageNavController});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AiChatController>(
      create: (_) => AiChatController(pageId: pageId, pageNavController: pageNavController)..init(),
      child: const Padding(
        padding: EdgeInsets.all(ViewSettings.pagePadding),
        child: Column(
          children: [
            AiChatHeaderBar(),
            SizedBox(height: ViewSettings.sectionSpacing),
            Expanded(child: AiChatContent()),
          ],
        ),
      ),
    );
  }
}
