import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/api/webdav_account_service.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/confirm_dialog.dart';

// ---------------------------------------------------------------------------
// Server certificate the system does not trust
// ---------------------------------------------------------------------------

Future<OpResult<T>?> withTrustedCertificate<T>(
  BuildContext context,
  WebDavAccountService accounts,
  String address,
  Future<OpResult<T>> Function(String? certificateSha256) action,
) async {
  final fingerprint = await accounts.untrustedCertificate(address);
  if (fingerprint == null) return action(null);
  if (!context.mounted) return null;

  final loc = AppLocalizations.of(context)!;
  final trusted = await showConfirmDialog(
    context,
    title: loc.certificate_title,
    message: loc.certificate_message(fingerprint),
    confirmLabel: loc.certificate_trust,
  );
  return trusted ? action(fingerprint) : null;
}
