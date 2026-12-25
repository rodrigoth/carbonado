import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/dto/ai/ai_answer.dart';
import 'package:carbonado_domain/dto/ai/ai_provider.dart';
import 'package:carbonado_domain/dto/ai/ai_usage.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_gui/dto/ai_chat_entry.dart';
import 'package:carbonado_gui/navigation/shell_page_factory.dart';
import 'package:carbonado_gui/view/ai_chat/ai_chat_controller.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/form_fields.dart';
import 'package:carbonado_ui/view/common/op_result_feedback.dart';
import 'package:carbonado_ui/view/common/page_icons.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_ui/widgets/app_panel_bar.dart';
import 'package:carbonado_ui/widgets/outlined_button.dart';

class AiChatContent extends StatelessWidget {
  static const double messageMaxWidth = 860;
  static const double progressSize = 16;
  static const double progressStroke = 2;
  static const double usageIconSize = 16;
  static const double reportIconSize = 16;

  const AiChatContent({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AiChatController>();

    return AppPanelBar(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ViewSettings.fieldGap,
        children: [
          Expanded(
            child: controller.entries.isEmpty && !controller.busy
                ? _EmptyChat(controller)
                : _Conversation(controller),
          ),
          if (controller.provider case final provider? when controller.ready) _QuestionForm(controller, provider),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Empty chat
// ---------------------------------------------------------------------------

class _EmptyChat extends StatelessWidget {
  final AiChatController controller;

  const _EmptyChat(this.controller);

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: ViewSettings.fieldGap,
        children: [
          Text(
            controller.ready ? loc.aiChat_empty : loc.aiChat_setup,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: ViewSettings.fieldFontSize,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          if (!controller.ready)
            ButtonWidget(
              icon: PageIcons.settings,
              label: loc.aiChat_openSettings,
              onPressed: () => controller.pageNavController.goTo(ShellPageFactory.settingsPageId),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Conversation
// ---------------------------------------------------------------------------

class _Conversation extends StatelessWidget {
  final AiChatController controller;

  const _Conversation(this.controller);

  @override
  Widget build(BuildContext context) {
    final pending = controller.pendingQuestion;
    final messages = [
      if (pending != null) ...[const _Waiting(), _Question(pending)],
      for (final entry in controller.entries.reversed) ...[_Answer(entry), _Question(entry.question)],
    ];

    return Scrollbar(
      controller: controller.scrollController,
      child: ListView.separated(
        controller: controller.scrollController,
        reverse: true,
        padding: const EdgeInsets.only(right: ViewSettings.scrollbarGutter),
        itemCount: messages.length,
        separatorBuilder: (_, _) => const SizedBox(height: ViewSettings.fieldGap),
        itemBuilder: (_, index) => messages[index],
      ),
    );
  }
}

class _Question extends StatelessWidget {
  final String text;

  const _Question(this.text);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return _Message(
      alignment: Alignment.centerRight,
      color: cs.primaryContainer,
      child: SelectableText(
        text,
        style: TextStyle(fontSize: ViewSettings.fieldFontSize, color: cs.onPrimaryContainer),
      ),
    );
  }
}

class _Answer extends StatelessWidget {
  final AiChatEntry entry;

  const _Answer(this.entry);

  @override
  Widget build(BuildContext context) {
    return _Message(
      alignment: Alignment.centerLeft,
      color: Theme.of(context).colorScheme.surfaceContainerLowest,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: ViewSettings.titleGap,
        children: [
          Flexible(
            child: SelectableText(
              entry.answer.text,
              style: const TextStyle(fontSize: ViewSettings.fieldFontSize),
            ),
          ),
          _UsageButton(entry.answer.usage),
        ],
      ),
    );
  }
}

class _UsageButton extends StatelessWidget {
  final AiUsage usage;

  const _UsageButton(this.usage);

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;

    return PopupMenuButton<void>(
      tooltip: loc.aiChat_usage,
      itemBuilder: (_) => [
        PopupMenuItem<void>(
          enabled: false,
          child: Text(
            loc.aiChat_tokens(
              usage.inputTokens,
              usage.cachedInputTokens,
              usage.outputTokens,
            ),
            style: TextStyle(fontSize: ViewSettings.labelFontSize, color: cs.onSurface),
          ),
        ),
      ],
      child: Icon(Icons.info_outline, size: AiChatContent.usageIconSize, color: cs.onSurfaceVariant),
    );
  }
}

class _Waiting extends StatelessWidget {
  const _Waiting();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return _Message(
      alignment: Alignment.centerLeft,
      color: cs.surfaceContainerLowest,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: ViewSettings.titleGap,
        children: [
          const SizedBox.square(
            dimension: AiChatContent.progressSize,
            child: CircularProgressIndicator(strokeWidth: AiChatContent.progressStroke),
          ),
          Flexible(
            child: Text(
              AppLocalizations.of(context)!.aiChat_waiting,
              style: TextStyle(fontSize: ViewSettings.fieldFontSize, color: cs.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  final Alignment alignment;
  final Color color;
  final Widget child;

  const _Message({required this.alignment, required this.color, required this.child});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: Container(
        constraints: const BoxConstraints(maxWidth: AiChatContent.messageMaxWidth),
        padding: const EdgeInsets.all(ViewSettings.panelPadding),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(ViewSettings.panelRadius)),
        child: child,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Question form
// ---------------------------------------------------------------------------

class _QuestionForm extends StatelessWidget {
  static const int _maxLines = 5;

  final AiChatController controller;
  final AiProvider provider;

  const _QuestionForm(this.controller, this.provider);

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: ViewSettings.titleGap,
      children: [
        Row(
          spacing: ViewSettings.toolbarSpacing,
          children: [
            Expanded(
              child: TextField(
                controller: controller.questionController,
                minLines: 1,
                maxLines: _maxLines,
                keyboardType: TextInputType.text,
                textInputAction: TextInputAction.send,
                onEditingComplete: () => _onSendPressed(context),
                style: const TextStyle(fontSize: ViewSettings.fieldFontSize),
                decoration: fieldDecoration(hint: loc.aiChat_question),
              ),
            ),
            if (controller.busy)
              ButtonWidget(icon: Icons.stop_outlined, label: loc.common_cancel, onPressed: controller.cancel)
            else
              ButtonWidget(
                icon: Icons.send_outlined,
                label: loc.aiChat_send,
                onPressed: () => _onSendPressed(context),
              ),
          ],
        ),
        Text(
          '${AiStrings.privacy(provider)}\n${loc.aiChat_notice}',
          style: TextStyle(
            fontSize: ViewSettings.labelFontSize,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const _ReportLink(),
      ],
    );
  }

  Future<void> _onSendPressed(BuildContext context) async {
    final OpResult<AiAnswer>? result = await controller.send();
    if (result == null || result.code == OpErrorCode.cancelled || !context.mounted) return;

    showOpResult(context, result);
  }
}

// ---------------------------------------------------------------------------
// Report link
// ---------------------------------------------------------------------------

class _ReportLink extends StatelessWidget {
  static final Uri _reportUrl = Uri.parse('https://github.com/rodrigoth/carbonado/issues/new?template=ai_answer.yml');

  const _ReportLink();

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Row(
      spacing: ViewSettings.titleGap,
      children: [
        TextButton.icon(
          onPressed: () => launchUrl(_reportUrl),
          icon: const Icon(Icons.flag_outlined, size: AiChatContent.reportIconSize),
          label: Text(loc.aiChat_report, style: const TextStyle(fontSize: ViewSettings.labelFontSize)),
        ),
        Expanded(
          child: Text(
            loc.aiChat_reportNotice,
            style: TextStyle(
              fontSize: ViewSettings.labelFontSize,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
