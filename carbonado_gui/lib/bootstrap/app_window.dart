import 'dart:io';
import 'dart:ui';

import 'package:window_manager/window_manager.dart';

// ---------------------------------------------------------------------------
// Application window
// ---------------------------------------------------------------------------

abstract final class AppWindow {
  static const _mainMinimumSize = Size(1100, 700);
  static final _resizableLogin = Platform.isLinux;

  static Future<void> fitLogin(Size size) async {
    if (await windowManager.isMaximized()) await windowManager.unmaximize();
    await windowManager.setMaximizable(false);
    await windowManager.setResizable(_resizableLogin);
    await windowManager.setMinimumSize(size);
    await windowManager.setSize(size);
    await windowManager.center();
    await windowManager.show();
    await windowManager.focus();
  }

  static Future<void> showMain() async {
    await windowManager.setResizable(true);
    await windowManager.setMaximizable(true);
    await windowManager.setMinimumSize(_mainMinimumSize);
    await windowManager.maximize();
    await windowManager.show();
    await windowManager.focus();
  }
}
