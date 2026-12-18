import 'dart:async';

import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/api/settings_service.dart';
import 'package:carbonado_domain/api/webdav_account_service.dart';
import 'package:carbonado_domain/auth/login_service.dart';
import 'package:carbonado_gui/bootstrap/app_window.dart';
import 'package:carbonado_gui/bootstrap/bootstrap_dependencies.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_gui/shell/app_shell.dart';
import 'package:carbonado_gui/shell/auto_logoff_timer.dart';
import 'package:carbonado_gui/shell/sync_status_controller.dart';
import 'package:carbonado_gui/theme/app_theme.dart';
import 'package:carbonado_gui/view/login/login_screen.dart';
import 'package:carbonado_ui/controller/page_nav_controller.dart';

// ---------------------------------------------------------------------------
// Application root
// ---------------------------------------------------------------------------

class AppRoot extends StatefulWidget {
  final PageNavController navController;
  final GlobalKey<NavigatorState> navigatorKey;

  const AppRoot({super.key, required this.navController, required this.navigatorKey});

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  // ---------------------------------------------------------------------------
  // State
  // ---------------------------------------------------------------------------

  final loginService = GetIt.instance<LoginService>();
  SettingsService? _settings;
  AutoLogoffTimer? _autoLogoff;

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  @override
  void initState() {
    super.initState();
    loginService.addListener(_onAuthStateChanged);
    Intl.defaultLocale = SettingsService.french;
    SettingsService.applyStrings(SettingsService.french);
  }

  @override
  void dispose() {
    loginService.removeListener(_onAuthStateChanged);
    _autoLogoff?.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: widget.navigatorKey,
      debugShowCheckedModeBanner: false,
      locale: const Locale(SettingsService.french),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        ...AppLocalizations.localizationsDelegates,
        ...GlobalMaterialLocalizations.delegates,
      ],
      theme: AppTheme.dark,
      home: _settings == null
          ? LoginPage(loginService: loginService, accounts: GetIt.instance<WebDavAccountService>())
          : AppShell(navController: widget.navController),
    );
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  void _onAuthStateChanged() => unawaited(_applyAuthState());

  Future<void> _applyAuthState() async {
    final store = loginService.store;
    _settings = null;
    _autoLogoff?.dispose();
    _autoLogoff = null;
    if (store == null) {
      closeSessionDependencies();
    } else {
      final settings = openSessionDependencies(store);
      await AppWindow.showMain();
      _settings = settings;
      _autoLogoff = AutoLogoffTimer(
        settings,
        GetIt.instance<SyncStatusController>(),
        loginService,
        widget.navigatorKey,
      );
    }
    if (mounted) setState(() {});
  }
}
