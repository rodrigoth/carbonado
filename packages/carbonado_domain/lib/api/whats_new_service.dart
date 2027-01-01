import 'dart:io';

import 'package:carbonado_platform/config/app_version.dart';
import 'package:carbonado_platform/config/application_paths.dart';
import 'package:carbonado_platform/logger/log_service.dart';

// ---------------------------------------------------------------------------
// Last version whose changes were seen on this device (local file)
// ---------------------------------------------------------------------------

class WhatsNewService {
  static const String fileName = 'whats_new';

  final LogService _log;
  final File _file = File(ApplicationPaths.filePath(fileName));
  late bool _hasUnseenChanges;

  WhatsNewService(this._log, {required bool isNewInstallation}) {
    _hasUnseenChanges = _savedVersion() != AppVersion.current;
    if (isNewInstallation) markSeen();
  }

  bool get hasUnseenChanges => _hasUnseenChanges;

  void markSeen() {
    if (!_hasUnseenChanges) return;
    _hasUnseenChanges = false;
    try {
      _file.writeAsStringSync(AppVersion.current);
      _log.info('Changes of version ${AppVersion.current} marked as seen');
    } on FileSystemException catch (error) {
      _log.warn('Seen version ${AppVersion.current} not saved: $error');
    }
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  String? _savedVersion() {
    if (!_file.existsSync()) return null;
    try {
      return _file.readAsStringSync().trim();
    } on FileSystemException catch (error) {
      _log.warn('Seen version file ${_file.path} cannot be read: $error');
      return null;
    }
  }
}
