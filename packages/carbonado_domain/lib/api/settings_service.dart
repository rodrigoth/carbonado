import 'package:carbonado_domain/api/op_helpers.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/domain_strings.dart';
import 'package:carbonado_domain/strings/domain_strings_en.dart';
import 'package:carbonado_domain/strings/domain_strings_fr.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_platform/logger/log_service.dart';
import 'package:carbonado_platform/notifier/platform_notifier.dart';

// ---------------------------------------------------------------------------
// Device settings
// ---------------------------------------------------------------------------

class SettingsService extends PlatformNotifier {
  static const String english = 'en';
  static const String french = 'fr';
  static const String autoLogoffKey = 'auto_logoff';
  static const int autoLogoffDefault = 10;
  static const int autoLogoffMin = 1;
  static const int autoLogoffMax = 120;
  static final RegExp _minutesPattern = RegExp(r'^\d{1,3}$');

  final LocalStore _store;
  final LogService _log;
  final String language;

  SettingsService(this._store, this._log, {this.language = french}) {
    applyStrings(language);
  }

  int get autoLogoffMinutes => int.tryParse(_store.meta(autoLogoffKey) ?? '') ?? autoLogoffDefault;

  OpResult<void> setAutoLogoff(String minutes) {
    final value = minutes.trim();
    final parsed = _minutesPattern.hasMatch(value) ? int.parse(value) : null;
    if (parsed == null || parsed < autoLogoffMin || parsed > autoLogoffMax) {
      return failWithLog(
        _log,
        code: OpErrorCode.invalidValue,
        message: SettingsStrings.autoLogoffRange(value, autoLogoffMin, autoLogoffMax),
        detail: 'Auto log off "$value" rejected, allowed: $autoLogoffMin to $autoLogoffMax minutes',
      );
    }
    _store.setMeta(autoLogoffKey, '$parsed');
    _log.info('Auto log off set to $parsed minutes');
    notifyListeners();
    return const OpResult.ok();
  }

  static void applyStrings(String code) {
    DomainStrings.current = switch (code) {
      french => const DomainStringsFr(),
      _ => const DomainStringsEn(),
    };
  }
}
