import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/api/webdav_account_service.dart';
import 'package:carbonado_domain/auth/login_service.dart';
import 'package:carbonado_gui/bootstrap/app_window.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_gui/shell/app_shell_bar.dart';
import 'package:carbonado_gui/shell/sync_status_controller.dart';
import 'package:carbonado_ui/view/common/certificate_dialog.dart';
import 'package:carbonado_ui/view/common/disclaimer_dialog.dart';
import 'package:carbonado_gui/view/login/widgets/login_form_parts.dart';
import 'package:carbonado_gui/view/login/widgets/login_join_form.dart';
import 'package:carbonado_gui/view/login/widgets/login_recover_form.dart';
import 'package:carbonado_gui/view/login/widgets/login_recovery_code_card.dart';
import 'package:carbonado_gui/view/login/widgets/login_restore_form.dart';
import 'package:carbonado_gui/view/login/widgets/login_setup_form.dart';
import 'package:carbonado_gui/view/login/widgets/login_unlock_form.dart';
import 'package:carbonado_platform/config/app_version.dart';
import 'package:carbonado_platform/system_user/system_user_name.dart';
import 'package:window_manager/window_manager.dart';

// ---------------------------------------------------------------------------
// Login screen
// ---------------------------------------------------------------------------

enum _LoginStep { setup, unlock, recover, missingPassword, recoveryCode, join, restore }

class LoginPage extends StatefulWidget {
  static const cardWidth = 420.0;
  static const double _logoSize = 64;

  final LoginService loginService;
  final WebDavAccountService accounts;

  const LoginPage({super.key, required this.loginService, required this.accounts});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // ---------------------------------------------------------------------------
  // State
  // ---------------------------------------------------------------------------

  late _LoginStep _startStep = widget.loginService.hasPassword
      ? _LoginStep.unlock
      : widget.loginService.hasData
      ? _LoginStep.missingPassword
      : _LoginStep.setup;
  late _LoginStep _step = _startStep;
  late final String _systemUserName = SystemUserName.read();
  String _recoveryCode = '';
  bool _busy = false;

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: OverflowBox(
        minWidth: 0,
        maxWidth: LoginPage.cardWidth,
        minHeight: 0,
        maxHeight: double.infinity,
        alignment: Alignment.topCenter,
        child: _WindowFit(
          onSize: (size) => unawaited(AppWindow.fitLogin(size)),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Image.asset(AppShellBar.logoAsset, width: LoginPage._logoSize, height: LoginPage._logoSize),
                    const SizedBox(height: 16),
                    Text(
                      loc.login_title,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 12),
                    _buildStep(),
                    if (_step == _startStep)
                      Padding(
                        padding: const EdgeInsets.only(top: LoginLayout.hintGap),
                        child: OutlinedButton.icon(
                          onPressed: _busy ? null : widget.loginService.openDemo,
                          icon: const Icon(Icons.play_circle_outline),
                          label: Text(loc.login_demo),
                        ),
                      ),
                    const SizedBox(height: 16),
                    Text(
                      loc.login_footer_copyright(DateTime.now().year),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        _appVersion,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => unawaited(showDisclaimerDialog(context)),
                      child: Text(loc.disclaimer_title),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 0,
                right: 0,
                child: IconButton(icon: const Icon(Icons.close), tooltip: loc.login_close, onPressed: _handleClose),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  Widget _buildStep() {
    final login = widget.loginService;
    final loc = AppLocalizations.of(context)!;
    return switch (_step) {
      _LoginStep.setup => LoginSetupForm(
        initialName: _systemUserName,
        hint: loc.login_setup_hint,
        onCreate: _create,
        onJoin: () => setState(() => _step = _LoginStep.join),
        onRestore: () => setState(() => _step = _LoginStep.restore),
      ),
      _LoginStep.unlock => LoginUnlockForm(
        userName: login.userName,
        onUnlock: _unlock,
        onForgotPassword: () => setState(() => _step = _LoginStep.recover),
      ),
      _LoginStep.recover => LoginRecoverForm(
        hint: loc.login_recover_hint,
        onRecover: _recover,
        onBack: () => setState(() => _step = _LoginStep.unlock),
        onJoin: () => setState(() => _step = _LoginStep.join),
      ),
      _LoginStep.missingPassword => LoginRecoverForm(
        hint: loc.login_missingPassword_hint,
        onRecover: _recover,
        onJoin: () => setState(() => _step = _LoginStep.join),
      ),
      _LoginStep.recoveryCode => LoginRecoveryCodeCard(
        code: _recoveryCode,
        onContinue: () => login.confirmRecoveryCodeSaved().message,
      ),
      _LoginStep.join => LoginJoinForm(onJoin: _join, onBack: () => setState(() => _step = _startStep)),
      _LoginStep.restore => LoginRestoreForm(
        onRestore: _restore,
        onBack: () => setState(() => _step = _startStep),
      ),
    };
  }

  String get _appVersion => '${AppShellBar.appDisplayName} ${AppVersion.current}';

  Future<T> _whileBusy<T>(Future<T> Function() action) async {
    setState(() => _busy = true);
    final result = await action();
    if (mounted) setState(() => _busy = false);
    return result;
  }

  Future<String?> _create(String name, String password, String confirmPassword) async {
    final result = await _whileBusy(
      () => widget.loginService.createPassword(name: name, password: password, confirmPassword: confirmPassword),
    );
    return _showRecoveryCode(result.data) ?? result.message;
  }

  Future<String?> _recover(String recoveryCode, String newPassword, String confirmPassword) async {
    final result = await _whileBusy(
      () => widget.loginService.recover(
        recoveryCode: recoveryCode,
        newPassword: newPassword,
        confirmPassword: confirmPassword,
        name: _systemUserName,
      ),
    );
    return _showRecoveryCode(result.data) ?? result.message;
  }

  Future<String?> _unlock(String password) async {
    final result = await _whileBusy(() => widget.loginService.loginWithPassword(password));
    return result.ok ? null : result.message;
  }

  Future<String?> _join(LoginJoinRequest request) async {
    final result = await _whileBusy(
      () => withTrustedCertificate(
        context,
        widget.accounts,
        request.address,
        (certificateSha256) => widget.loginService.join(
          url: request.address,
          user: request.user,
          appPassword: request.appPassword,
          secret: request.password,
          certificateSha256: certificateSha256,
        ),
      ),
    );
    if (result == null || !result.ok) return result?.message;

    GetIt.instance<SyncStatusController>().requestFirstSync();
    return null;
  }

  Future<String?> _restore(String path, String secret) async {
    final login = widget.loginService;
    final result = await _whileBusy(() => login.restore(path: path, secret: secret));
    if (!result.ok) return result.message;
    if (!login.isLoggedIn && mounted) {
      setState(() {
        _startStep = _LoginStep.unlock;
        _step = _LoginStep.recover;
      });
    }
    return null;
  }

  String? _showRecoveryCode(String? code) {
    if (code == null || !mounted) return null;
    setState(() {
      _recoveryCode = code;
      _step = _LoginStep.recoveryCode;
    });
    return null;
  }

  void _handleClose() {
    windowManager.close();
  }
}

class _WindowFit extends SingleChildRenderObjectWidget {
  final ValueChanged<Size> onSize;

  const _WindowFit({required this.onSize, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderWindowFit(onSize);

  @override
  void updateRenderObject(BuildContext context, _RenderWindowFit renderObject) => renderObject.onSize = onSize;
}

class _RenderWindowFit extends RenderProxyBox {
  ValueChanged<Size> onSize;
  Size? _reportedSize;

  _RenderWindowFit(this.onSize);

  @override
  void performLayout() {
    super.performLayout();
    if (size == _reportedSize) return;
    final fitted = size;
    _reportedSize = fitted;
    SchedulerBinding.instance.addPostFrameCallback((_) => onSize(fitted));
  }
}
