import 'dart:async';
import 'dart:io';

import 'package:carbonado_domain/api/agent_token_service.dart';
import 'package:carbonado_domain/api/history_service.dart';
import 'package:carbonado_domain/api/vault_service.dart';
import 'package:carbonado_domain/dto/agent_token_info.dart';
import 'package:carbonado_domain/dto/created_agent_token.dart';
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/auth/login_service.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/form_dialog.dart';
import 'package:carbonado_ui/view/common/form_fields.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_gui/view/login/widgets/recovery_code_panel.dart';
import 'package:carbonado_ui/controller/page_nav_controller.dart';
import 'package:carbonado_ui/widgets/snack_widget.dart';
import 'package:window_manager/window_manager.dart';

part 'appbar_support/app_shell_bar_logged_user_menu.dart';
part 'appbar_support/app_shell_bar_agent_tokens_dialog.dart';
part 'appbar_support/app_shell_bar_change_password_dialog.dart';
part 'appbar_support/app_shell_bar_recovery_code_dialog.dart';

// ---------------------------------------------------------------------------
// App bar
// ---------------------------------------------------------------------------

class AppShellBar extends StatefulWidget {
  static const appDisplayName = 'Carbonado Budget';
  static const logoAsset = 'assets/logo/carbonado.png';
  static const double _toolbarHeight = 52;
  static const double _logoSize = 28;
  static const double _nameFontSize = 16;

  final PageNavController navController;
  final bool isDemo;

  const AppShellBar({super.key, required this.navController, required this.isDemo});

  @override
  State<AppShellBar> createState() => _AppShellBarState();
}

class _AppShellBarState extends State<AppShellBar> {
  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return AppBar(
      toolbarHeight: AppShellBar._toolbarHeight,
      backgroundColor: cs.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      titleSpacing: 12,
      title: Row(
        children: [
          Expanded(
            child: DragToMoveArea(
              child: SizedBox(
                height: AppShellBar._toolbarHeight,
                child: Row(
                  children: [
                    Image.asset(AppShellBar.logoAsset, width: AppShellBar._logoSize, height: AppShellBar._logoSize),
                    const SizedBox(width: 8),
                    Text(
                      AppShellBar.appDisplayName,
                      style: TextStyle(
                        color: cs.onSurface,
                        fontSize: AppShellBar._nameFontSize,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          if (!widget.isDemo) ...[const _LoggedUserMenu(), const SizedBox(width: 8)],
          FilledButton(
            onPressed: _minimizeApp,
            style: FilledButton.styleFrom(
              backgroundColor: cs.surfaceContainerHighest,
              foregroundColor: cs.onSurface,
              padding: const EdgeInsets.all(8),
              minimumSize: const Size(40, 36),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            ),
            child: const Icon(Icons.minimize, size: 20),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: _exitApp,
            style: FilledButton.styleFrom(
              backgroundColor: cs.surfaceContainerHighest,
              foregroundColor: cs.onSurface,
              padding: const EdgeInsets.all(8),
              minimumSize: const Size(40, 36),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            ),
            child: const Icon(Icons.close, size: 20),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Window actions
  // ---------------------------------------------------------------------------

  void _minimizeApp() {
    unawaited(windowManager.minimize());
  }

  void _exitApp() {
    exit(0);
  }
}
