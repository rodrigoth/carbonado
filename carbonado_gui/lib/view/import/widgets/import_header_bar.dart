import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/dto/import_preview.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/confirm_dialog.dart';
import 'package:carbonado_ui/view/common/op_result_feedback.dart';
import 'package:carbonado_ui/view/common/page_header_bar.dart';
import 'package:carbonado_ui/view/common/page_icons.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_gui/view/import/import_controller.dart';
import 'package:carbonado_gui/view/import/widgets/import_profile_dialog.dart';
import 'package:carbonado_ui/widgets/dropdown_widget.dart';

class ImportHeaderBar extends StatelessWidget {
  static const List<String> _csvExtensions = ['csv'];

  const ImportHeaderBar({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ImportController>();
    final loc = AppLocalizations.of(context)!;
    final account = controller.selectedAccount;

    return PageHeaderBar(
      key: ValueKey(controller.suggestionsEnabled),
      icon: PageIcons.csvImport,
      title: loc.nav_import,
      actions: (compact) => [
        SizedBox(
          width: ViewSettings.selectorWidth,
          child: DropdownWidget<Account>(
            value: account,
            items: controller.onBudgetAccounts,
            labelOf: (item) => item.name,
            onChanged: controller.selectAccount,
            icon: Icons.account_balance_outlined,
            hintText: loc.import_selectAccount,
          ),
        ),
        HeaderButton(
          compact: compact,
          width: ViewSettings.importHeaderButtonWidth,
          icon: Icons.upload_file_outlined,
          label: loc.import_stage,
          tooltip: loc.import_stageTooltip,
          onPressed: account == null ? null : () => _onImportPressed(context, account),
        ),
        HeaderButton(
          compact: compact,
          width: ViewSettings.importHeaderButtonWidth,
          icon: Icons.view_column_outlined,
          label: loc.import_profile,
          tooltip: loc.import_profileTooltip,
          onPressed: account == null ? null : () => _onProfilePressed(context, account),
        ),
        if (controller.suggestionsEnabled && !compact)
          HeaderButton(
            compact: compact,
            width: ViewSettings.importHeaderButtonWidth,
            icon: Icons.done_all,
            label: loc.import_postSuggested(controller.suggestedCount),
            tooltip: loc.import_postSuggestedTooltip,
            onPressed: controller.suggestedCount == 0 ? null : () => _onPostSuggestedPressed(context),
          ),
        HeaderButton(
          compact: compact,
          width: ViewSettings.importHeaderButtonWidth,
          icon: Icons.delete_sweep_outlined,
          label: loc.import_discardAll,
          tooltip: loc.import_discardAllTooltip,
          onPressed: account == null || controller.lines.isEmpty ? null : () => _onDiscardAllPressed(context, account),
        ),
      ],
    );
  }

  Future<void> _onImportPressed(BuildContext context, Account account) async {
    final controller = context.read<ImportController>();
    final loc = AppLocalizations.of(context)!;
    final file = await openFile(
      acceptedTypeGroups: [
        XTypeGroup(label: loc.import_csvFiles, extensions: _csvExtensions),
        XTypeGroup(label: loc.import_allFiles),
      ],
    );
    if (file == null) return;

    final bytes = await file.readAsBytes();
    if (!context.mounted) return;

    controller.useFile(bytes);
    if (controller.profile == null) {
      final saved = await _showProfileDialog(context, account, bytes);
      if (saved == null || !context.mounted) return;
    }

    _stage(context, account, bytes);
  }

  Future<void> _onProfilePressed(BuildContext context, Account account) async {
    final loc = AppLocalizations.of(context)!;
    final bytes = context.read<ImportController>().lastFile;
    final saved = await _showProfileDialog(context, account, bytes);
    if (saved == null || !context.mounted) return;
    if (bytes == null) {
      showOpResult(context, saved, successMessage: loc.import_profileSaved);
      return;
    }

    _stage(context, account, bytes);
  }

  Future<OpResult<Object?>?> _showProfileDialog(BuildContext context, Account account, Uint8List? bytes) {
    final loc = AppLocalizations.of(context)!;

    return showDialog<OpResult<Object?>>(
      context: context,
      builder: (_) => ImportProfileDialog(
        controller: context.read<ImportController>(),
        account: account,
        bytes: bytes,
        submitLabel: bytes == null ? loc.common_save : loc.import_saveAndImport,
      ),
    );
  }

  void _stage(BuildContext context, Account account, Uint8List bytes) {
    final loc = AppLocalizations.of(context)!;
    final result = context.read<ImportController>().stage(account, bytes);
    final staged = result.data;
    final skipped = staged?.errors.length ?? 0;
    showOpResult(
      context,
      result.withWarning(skipped == 0 ? null : loc.import_linesSkipped(skipped)),
      successMessage: staged == null ? null : _stagedMessage(loc, staged),
    );
  }

  String _stagedMessage(AppLocalizations loc, ImportStageResult staged) => [
    loc.import_staged(staged.stagedCount),
    if (staged.alreadyImportedCount > 0) loc.import_alreadyImportedCount(staged.alreadyImportedCount),
    if (staged.alreadyStagedCount > 0) loc.import_refreshedCount(staged.alreadyStagedCount),
  ].join(' ');

  Future<void> _onPostSuggestedPressed(BuildContext context) async {
    final controller = context.read<ImportController>();
    final loc = AppLocalizations.of(context)!;
    final confirmed = await showConfirmDialog(
      context,
      title: loc.import_postSuggestedTitle,
      message: loc.import_postSuggestedConfirm(controller.suggestedCount),
      confirmLabel: loc.import_postSuggestedTitle,
    );
    if (!context.mounted || !confirmed) return;

    final result = controller.postSuggested();
    final count = result.data;
    showOpResult(context, result, successMessage: count == null ? null : loc.import_postedSuggested(count));
  }

  Future<void> _onDiscardAllPressed(BuildContext context, Account account) async {
    final controller = context.read<ImportController>();
    final loc = AppLocalizations.of(context)!;
    final confirmed = await showConfirmDialog(
      context,
      title: loc.import_discardAll,
      message: loc.import_discardAllConfirm(controller.lines.length, account.name),
      confirmLabel: loc.import_discardAll,
    );
    if (!context.mounted || !confirmed) return;

    final result = controller.discardAll();
    final count = result.data;
    showOpResult(context, result, successMessage: count == null ? null : loc.import_discardedAll(count));
  }
}
