import 'dart:io';

import 'package:test/test.dart';

// ---------------------------------------------------------------------------
// Application paths test suite
// ---------------------------------------------------------------------------

const _script = 'test/config/print_base_dir.dart';
const _appData = r'C:\Users\ada\AppData\Roaming';
const _product = 'carbonado-dev';

Future<String> baseDirWith(Map<String, String> environment) async {
  final result = await Process.run(
    Platform.resolvedExecutable,
    [_script],
    environment: {
      'PATH': Platform.environment['PATH'] ?? '',
      'SYSTEMROOT': Platform.environment['SYSTEMROOT'] ?? '',
      ...environment,
    },
    includeParentEnvironment: false,
  );
  return (result.stdout as String).trim();
}

void main() {
  test('the data is in the APPDATA folder', () async {
    final base = await baseDirWith({'APPDATA': _appData});
    final separator = Platform.pathSeparator;

    expect(base, '$_appData${separator}carbonado$separator$_product');
  });
}
