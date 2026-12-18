import 'package:carbonado_domain/api/op_helpers.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/database/schema.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/domain_strings.dart';
import 'package:carbonado_domain/strings/domain_strings_en.dart';
import 'package:carbonado_domain/strings/domain_strings_fr.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_platform/logger/log_service.dart';
import 'package:carbonado_platform/notifier/platform_notifier.dart';
import 'package:sqlite3/sqlite3.dart';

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

  Database get _db => _store.database.db;

  int get autoLogoffMinutes => int.tryParse(_meta(autoLogoffKey) ?? '') ?? autoLogoffDefault;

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
    _setMeta(autoLogoffKey, '$parsed');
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

  void _setMeta(String key, String value) =>
      _db.execute('INSERT OR REPLACE INTO ${Tables.localMeta} (key, value) VALUES (?, ?)', [key, value]);

  String? _meta(String key) {
    final rows = _db.select('SELECT value FROM ${Tables.localMeta} WHERE key = ?', [key]);
    return rows.isEmpty ? null : rows.first['value'] as String;
  }
}
