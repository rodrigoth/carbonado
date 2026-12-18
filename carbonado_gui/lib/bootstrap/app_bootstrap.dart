import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/core/domain_config.dart';
import 'package:carbonado_gui/app_root.dart';
import 'package:carbonado_gui/bootstrap/bootstrap_dependencies.dart';
import 'package:carbonado_platform/logger/log_service.dart';
import 'package:carbonado_platform/logger/log_service_composite.dart';
import 'package:carbonado_platform/logger/log_service_pretty.dart';
import 'package:carbonado_ui/controller/page_nav_controller.dart';
import 'package:window_manager/window_manager.dart';

// ---------------------------------------------------------------------------
// Application bootstrap
// ---------------------------------------------------------------------------

Future<void> bootstrapApp({
  required DomainConfig config,
}) async {
  WidgetsFlutterBinding.ensureInitialized();

  final navController = PageNavController();
  final logService = getIt.registerSingleton<LogService>(
    LogServiceComposite([if (config.debugMode) LogServicePretty()]),
  );

  _installErrorHooks(logService);

  final navigatorKey = GlobalKey<NavigatorState>();

  await _configureWindow();

  await setupDependencies(config, logService);

  runApp(AppRoot(navController: navController, navigatorKey: navigatorKey));
}

void _installErrorHooks(LogService logService) {
  FlutterError.onError = (details) {
    logService.error('Uncaught Flutter error: ${details.exceptionAsString()}\n${details.stack}');
    FlutterError.presentError(details);
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    logService.error('Uncaught error: $error\n$stack');

    return false;
  };
}

Future<void> _configureWindow() async {
  await windowManager.ensureInitialized();
  await windowManager.setTitleBarStyle(TitleBarStyle.hidden);
}
