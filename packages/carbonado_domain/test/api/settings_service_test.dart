import 'package:test/test.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/api/settings_service.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_platform/logger/log_service_null.dart';

// ---------------------------------------------------------------------------
// Settings service test suite
// ---------------------------------------------------------------------------

void main() {
  const log = NullLogService();
  late SettingsService settings;

  setUp(() => settings = SettingsService(LocalStore.inMemory(), log));

  group('auto log off', () {
    test('defaults to 10 minutes', () {
      expect(settings.autoLogoffMinutes, SettingsService.autoLogoffDefault);
    });

    test('saves minutes in the allowed range and notifies', () {
      var notified = 0;
      settings.addListener(() => notified++);

      expect(settings.setAutoLogoff(' 30 ').ok, isTrue);
      expect(settings.autoLogoffMinutes, 30);
      expect(notified, 1);
    });

    test('rejects values outside the range or not a number', () {
      for (final value in ['0', '121', 'ten', '', '0x10', '+5']) {
        final result = settings.setAutoLogoff(value);

        expect(result.ok, isFalse, reason: value);
        expect(result.code, OpErrorCode.invalidValue);
      }
      expect(settings.autoLogoffMinutes, SettingsService.autoLogoffDefault);
    });
  });
}
