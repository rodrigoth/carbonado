import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:carbonado_gui/view/ai_chat/ai_chat_controller.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/page_header_bar.dart';
import 'package:carbonado_ui/view/common/page_icons.dart';

class AiChatHeaderBar extends StatelessWidget {
  const AiChatHeaderBar({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AiChatController>();
    final loc = AppLocalizations.of(context)!;

    return PageHeaderBar(
      icon: PageIcons.aiChat,
      title: loc.nav_aiChat,
      actions: (compact) => [
        HeaderButton(
          compact: compact,
          icon: Icons.add_comment_outlined,
          label: loc.aiChat_new,
          onPressed: controller.canClear ? controller.clear : null,
        ),
      ],
    );
  }
}
