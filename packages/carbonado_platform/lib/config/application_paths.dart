import 'dart:io';

// ---------------------------------------------------------------------------
// Application paths
// ---------------------------------------------------------------------------

class ApplicationPaths {
  static const String _releaseFolder = 'carbonado';
  static const String _devFolder = 'carbonado-dev';
  static const String _appDataVariable = 'APPDATA';
  static const String _appFolder = 'carbonado';
  static const String _dataFolder = bool.fromEnvironment('dart.vm.product') ? _releaseFolder : _devFolder;

  static String get baseDir {
    final separator = Platform.pathSeparator;
    return '${Platform.environment[_appDataVariable]}$separator$_appFolder$separator$_dataFolder';
  }

  static String filePath(String fileName) {
    final dir = Directory(baseDir);
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    return '${dir.path}${Platform.pathSeparator}$fileName';
  }
}
