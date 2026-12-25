import 'dart:io';

import 'package:intl/intl.dart';
import 'package:carbonado_domain/api/op_helpers.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/dto/app_language.dart';
import 'package:carbonado_domain/strings/domain_strings.dart';
import 'package:carbonado_domain/strings/domain_strings_en.dart';
import 'package:carbonado_domain/strings/domain_strings_fr.dart';
import 'package:carbonado_domain/strings/domain_strings_pt.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/util/money.dart';
import 'package:carbonado_platform/config/application_paths.dart';
import 'package:carbonado_platform/logger/log_service.dart';
import 'package:carbonado_platform/notifier/platform_notifier.dart';

// ---------------------------------------------------------------------------
// Language of this device (local file, readable before the login)
// ---------------------------------------------------------------------------

class LanguageService extends PlatformNotifier {
  static const String fileName = 'language';

  final LogService _log;
  final File _file;
  late AppLanguage _language;

  LanguageService(this._log, {String? path, String? systemLocale})
    : _file = File(path ?? ApplicationPaths.filePath(fileName)) {
    _language = _saved() ?? AppLanguage.forLocale(systemLocale ?? Platform.localeName);
    apply(_language);
  }

  AppLanguage get language => _language;

  OpResult<void> setLanguage(String code) {
    final chosen = AppLanguage.fromCode(code.trim());
    if (chosen == null) {
      return failWithLog(
        _log,
        code: OpErrorCode.invalidValue,
        message: SettingsStrings.languageUnknown(code, AppLanguage.codes),
        detail: 'Language rejected: unknown code "$code"',
      );
    }
    try {
      _file.writeAsStringSync(chosen.code);
    } on FileSystemException catch (error) {
      return failWithLog(
        _log,
        code: OpErrorCode.serviceFailure,
        message: StorageStrings.writeFailed,
        detail: 'Language "${chosen.code}" not saved: $error',
      );
    }
    _log.info('Language set to ${chosen.code}');
    _language = chosen;
    apply(chosen);
    notifyListeners();
    return const OpResult.ok();
  }

  static void apply(AppLanguage language) {
    Intl.defaultLocale = language.locale;
    Money.useLocale(language.locale);
    DomainStrings.current = switch (language) {
      AppLanguage.english => const DomainStringsEn(),
      AppLanguage.french => const DomainStringsFr(),
      AppLanguage.brazilianPortuguese => const DomainStringsPt(),
    };
  }

  // -------------------------------------------------------------------------
  // Helpers
  // -------------------------------------------------------------------------

  AppLanguage? _saved() {
    if (!_file.existsSync()) return null;
    try {
      return AppLanguage.fromCode(_file.readAsStringSync().trim());
    } on FileSystemException catch (error) {
      _log.warn('Language file ${_file.path} cannot be read: $error');
      return null;
    }
  }
}
