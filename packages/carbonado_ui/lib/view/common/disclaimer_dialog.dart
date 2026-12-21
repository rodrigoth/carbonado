import 'package:material_ui/material_ui.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';

// ---------------------------------------------------------------------------
// Disclaimer dialog
// ---------------------------------------------------------------------------

Future<void> showDisclaimerDialog(BuildContext context) =>
    showDialog<void>(context: context, builder: (_) => const _DisclaimerDialog());

class _DisclaimerDialog extends StatelessWidget {
  static const double _windowMargin = 16;
  static const double _scrollbarGap = 16;

  const _DisclaimerDialog();

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return AlertDialog(
      insetPadding: const EdgeInsets.all(_windowMargin),
      title: Text(loc.disclaimer_title),
      content: SizedBox(
        width: ViewSettings.dialogWidth,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(right: _scrollbarGap),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: ViewSettings.fieldGap,
            children: [
              Text(loc.disclaimer_purpose),
              Text(loc.disclaimer_balances),
              Text(loc.disclaimer_aiChat),
              Text(loc.disclaimer_responsibility),
              Text(loc.disclaimer_agents),
              Text(loc.disclaimer_recovery, style: const TextStyle(fontWeight: FontWeight.w600)),
              Text(loc.disclaimer_warranty),
            ],
          ),
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(loc.common_close))],
    );
  }
}
