import 'dart:io';

import 'package:test/test.dart';

// ---------------------------------------------------------------------------
// Application paths test suite
// ---------------------------------------------------------------------------

const _script = 'test/config/print_base_dir.dart';
const _appData = r'C:\Users\ada\AppData\Roaming';
const _xdgData = '/data/ada';
const _dataHome = '/home/ada/snap/carbonado/common';
const _home = '/home/ada';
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
  }, testOn: 'windows');

  test('the data is in the CARBONADO_DATA_HOME folder', () async {
    final base = await baseDirWith({'HOME': _home, 'XDG_DATA_HOME': _xdgData, 'CARBONADO_DATA_HOME': _dataHome});

    expect(base, '$_dataHome/carbonado/$_product');
  }, testOn: 'linux');

  test('the data is in the XDG_DATA_HOME folder', () async {
    final base = await baseDirWith({'HOME': _home, 'XDG_DATA_HOME': _xdgData});

    expect(base, '$_xdgData/carbonado/$_product');
  }, testOn: 'linux');

  test('the data is in the home folder without XDG_DATA_HOME', () async {
    final base = await baseDirWith({'HOME': _home});

    expect(base, '$_home/.local/share/carbonado/$_product');
  }, testOn: 'linux');
}
