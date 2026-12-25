import 'dart:io';

// ---------------------------------------------------------------------------
// Application paths
// ---------------------------------------------------------------------------

class ApplicationPaths {
  static const String _releaseFolder = 'carbonado';
  static const String _devFolder = 'carbonado-dev';
  static const String _appDataVariable = 'APPDATA';
  static const String _dataHomeVariable = 'CARBONADO_DATA_HOME';
  static const String _xdgDataVariable = 'XDG_DATA_HOME';
  static const String _homeVariable = 'HOME';
  static const String _homeDataFolder = '.local/share';
  static const String _appFolder = 'carbonado';
  static const String _dataFolder = bool.fromEnvironment('dart.vm.product') ? _releaseFolder : _devFolder;

  static String get baseDir {
    final separator = Platform.pathSeparator;
    return '$_userDataDir$separator$_appFolder$separator$_dataFolder';
  }

  static String filePath(String fileName) {
    final dir = Directory(baseDir);
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    return '${dir.path}${Platform.pathSeparator}$fileName';
  }

  static String get _userDataDir {
    final environment = Platform.environment;
    if (Platform.isWindows) return '${environment[_appDataVariable]}';
    final dataHome = environment[_dataHomeVariable] ?? '';
    if (dataHome.isNotEmpty) return dataHome;
    final xdgData = environment[_xdgDataVariable] ?? '';
    return xdgData.isEmpty ? '${environment[_homeVariable]}/$_homeDataFolder' : xdgData;
  }
}
