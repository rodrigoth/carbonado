import 'package:material_ui/material_ui.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_gui/view/login/widgets/login_form_parts.dart';
import 'package:carbonado_gui/view/login/widgets/recovery_code_panel.dart';

// ---------------------------------------------------------------------------
// Recovery code shown once
// ---------------------------------------------------------------------------

class LoginRecoveryCodeCard extends StatefulWidget {
  final String code;
  final String? Function() onContinue;

  const LoginRecoveryCodeCard({super.key, required this.code, required this.onContinue});

  @override
  State<LoginRecoveryCodeCard> createState() => _LoginRecoveryCodeCardState();
}

class _LoginRecoveryCodeCardState extends State<LoginRecoveryCodeCard> {
  // ---------------------------------------------------------------------------
  // State
  // ---------------------------------------------------------------------------

  bool _confirmed = false;
  String? _error;

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(loc.login_code_title, textAlign: TextAlign.center, style: theme.textTheme.titleSmall),
        const SizedBox(height: LoginLayout.hintGap),
        RecoveryCodePanel(code: widget.code, onConfirmedChanged: (confirmed) => setState(() => _confirmed = confirmed)),
        const SizedBox(height: LoginLayout.sectionGap),
        LoginError(_error),
        LoginSubmitButton(
          label: loc.login_code_continue,
          busyLabel: loc.login_code_continue,
          icon: Icons.arrow_forward,
          busy: false,
          onPressed: _confirmed ? _continue : null,
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  void _continue() {
    final error = widget.onContinue();
    if (error != null) setState(() => _error = error);
  }
}
