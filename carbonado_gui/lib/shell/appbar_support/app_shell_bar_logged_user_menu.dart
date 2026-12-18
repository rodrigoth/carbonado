part of '../app_shell_bar.dart';

// ---------------------------------------------------------------------------
// Logged user menu
// ---------------------------------------------------------------------------

class _LoggedUserMenu extends StatefulWidget {
  const _LoggedUserMenu();

  @override
  State<_LoggedUserMenu> createState() => _LoggedUserMenuState();
}

class _LoggedUserMenuState extends State<_LoggedUserMenu> {
  // ---------------------------------------------------------------------------
  // Services
  // ---------------------------------------------------------------------------

  final loginService = GetIt.instance<LoginService>();

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Theme(
      data: Theme.of(context).copyWith(
        hoverColor: Colors.transparent,
        highlightColor: Colors.transparent,
        splashColor: Colors.transparent,
      ),
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTapDown: (_) => _showMenu(context),
        child: Container(
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: cs.surfaceContainerHigh,
            border: Border.all(color: cs.outlineVariant.withValues(alpha: .4)),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.person_outline, size: 18),
              const SizedBox(width: 6),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 140),
                child: Text(
                  loginService.userName,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 14, color: cs.onSurface, fontWeight: FontWeight.w600),
                ),
              ),
              const Icon(Icons.arrow_drop_down, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  Future<void> _showMenu(BuildContext context) async {
    final cs = Theme.of(context).colorScheme;
    final loc = AppLocalizations.of(context)!;
    final button = context.findRenderObject() as RenderBox;
    final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
    final buttonRect = Rect.fromPoints(
      button.localToGlobal(Offset.zero, ancestor: overlay),
      button.localToGlobal(button.size.bottomRight(Offset.zero), ancestor: overlay),
    );

    const menuGap = 6.0;
    const menuRadius = 20.0;
    const menuElevation = 3.0;
    const menuItemHeight = 36.0;
    const menuVerticalPadding = 4.0;
    final menuAnchor = Rect.fromLTWH(buttonRect.left, buttonRect.bottom + menuGap, buttonRect.width, 0);

    final value = await showMenu<String>(
      context: context,
      position: RelativeRect.fromRect(menuAnchor, Offset.zero & overlay.size),
      color: cs.surfaceContainerHigh,
      elevation: menuElevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(menuRadius),
        side: BorderSide(color: cs.outlineVariant.withValues(alpha: .4)),
      ),
      clipBehavior: Clip.antiAlias,
      menuPadding: const EdgeInsets.symmetric(vertical: menuVerticalPadding),
      constraints: BoxConstraints(minWidth: buttonRect.width),
      items: [
        PopupMenuItem(
          value: 'agentTokens',
          height: menuItemHeight,
          child: Row(
            children: [
              Icon(Icons.key, size: 18, color: cs.onSurface),
              const SizedBox(width: 8),
              Text(loc.agentTokens_title, style: TextStyle(color: cs.onSurface)),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'changePassword',
          height: menuItemHeight,
          child: Row(
            children: [
              Icon(Icons.password, size: 18, color: cs.onSurface),
              const SizedBox(width: 8),
              Text(loc.changePassword_title, style: TextStyle(color: cs.onSurface)),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'recoveryCode',
          height: menuItemHeight,
          child: Row(
            children: [
              Icon(Icons.vpn_key_outlined, size: 18, color: cs.onSurface),
              const SizedBox(width: 8),
              Text(loc.recoveryCode_title, style: TextStyle(color: cs.onSurface)),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'logout',
          height: menuItemHeight,
          child: Row(
            children: [
              Icon(Icons.logout, size: 18, color: cs.error),
              const SizedBox(width: 8),
              Text(loc.appbar_dialog_logout, style: TextStyle(color: cs.error)),
            ],
          ),
        ),
      ],
    );

    if (value == 'agentTokens') {
      await _handleAgentTokens();
    }
    if (value == 'changePassword') {
      await _handleChangePassword();
    }
    if (value == 'recoveryCode') {
      await _handleRecoveryCode();
    }
    if (value == 'logout') {
      await _handleLogout();
    }
  }

  Future<void> _handleAgentTokens() async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => const _AgentTokensDialog(),
    );
  }

  Future<void> _handleChangePassword() async {
    final loc = AppLocalizations.of(context)!;
    await showFormDialog(context, dialog: const _ChangePasswordDialog(), successMessage: loc.changePassword_done);
  }

  Future<void> _handleRecoveryCode() async {
    final loc = AppLocalizations.of(context)!;
    await showFormDialog(
      context,
      dialog: const _RecoveryCodeDialog(),
      successMessage: loc.recoveryCode_done,
      barrierDismissible: false,
    );
  }

  Future<void> _handleLogout() async {
    final loc = AppLocalizations.of(context)!;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(loc.appbar_dialog_logout_title),
        content: Text(loc.appbar_dialog_logout_message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(loc.common_cancel)),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(loc.appbar_dialog_logout),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      loginService.logout();
    }
  }
}
