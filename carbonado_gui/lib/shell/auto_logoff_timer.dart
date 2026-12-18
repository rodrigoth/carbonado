import 'dart:async';

import 'package:carbonado_domain/api/settings_service.dart';
import 'package:carbonado_domain/auth/login_service.dart';
import 'package:carbonado_gui/shell/sync_status_controller.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

// ---------------------------------------------------------------------------
// Auto log off
// ---------------------------------------------------------------------------

class AutoLogoffTimer {
  final SettingsService _settings;
  final SyncStatusController _sync;
  final LoginService _login;
  final GlobalKey<NavigatorState> _navigatorKey;
  final Stopwatch _idle = Stopwatch();
  Timer? _timer;

  AutoLogoffTimer(this._settings, this._sync, this._login, this._navigatorKey) {
    GestureBinding.instance.pointerRouter.addGlobalRoute(_onPointer);
    HardwareKeyboard.instance.addHandler(_onKey);
    _settings.addListener(_checkSoon);
    _sync.addListener(_onSyncChanged);
    _idle.start();
    _check();
  }

  void dispose() {
    _timer?.cancel();
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_onPointer);
    HardwareKeyboard.instance.removeHandler(_onKey);
    _settings.removeListener(_checkSoon);
    _sync.removeListener(_onSyncChanged);
  }

  Duration get _limit => Duration(minutes: _settings.autoLogoffMinutes);

  void _onPointer(PointerEvent event) => _idle.reset();

  bool _onKey(KeyEvent event) {
    _idle.reset();
    return false;
  }

  void _onSyncChanged() {
    if (!_sync.running) _checkSoon();
  }

  void _checkSoon() {
    _timer?.cancel();
    _timer = Timer(Duration.zero, _check);
  }

  void _check() {
    _timer?.cancel();
    final remaining = _limit - _idle.elapsed;
    if (remaining > Duration.zero) {
      _timer = Timer(remaining, _check);
      return;
    }
    if (_sync.running) return;
    _navigatorKey.currentState?.popUntil((route) => route.isFirst);
    _login.logoutAfterIdle(_settings.autoLogoffMinutes);
  }
}
