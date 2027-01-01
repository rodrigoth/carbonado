import 'dart:async';

import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/api/whats_new_service.dart';
import 'package:carbonado_domain/auth/login_service.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_gui/navigation/app_page.dart';
import 'package:carbonado_gui/navigation/shell_page_factory.dart';
import 'package:carbonado_gui/shell/app_menu_item.dart';
import 'package:carbonado_gui/shell/app_shell_bar.dart';
import 'package:carbonado_gui/shell/app_shell_body.dart';
import 'package:carbonado_gui/shell/app_sidebar.dart';
import 'package:carbonado_gui/shell/backup_status_chip.dart';
import 'package:carbonado_gui/shell/first_launch_dialog.dart';
import 'package:carbonado_gui/shell/sync_status_chip.dart';
import 'package:carbonado_platform/config/app_version.dart';
import 'package:carbonado_ui/controller/page_nav_controller.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';

// ---------------------------------------------------------------------------
// Shell screen
// ---------------------------------------------------------------------------

class AppShell extends StatefulWidget {
  final PageNavController navController;

  const AppShell({super.key, required this.navController});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  // ---------------------------------------------------------------------------
  // Dependencies
  // ---------------------------------------------------------------------------

  final LoginService _loginService = GetIt.instance<LoginService>();
  final WhatsNewService _whatsNew = GetIt.instance<WhatsNewService>();
  late final ShellPageFactory _shellPageFactory;

  // ---------------------------------------------------------------------------
  // State
  // ---------------------------------------------------------------------------

  List<AppPage> _pages = [];
  Locale? _pagesLocale;

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  @override
  void initState() {
    super.initState();

    _shellPageFactory = ShellPageFactory(navController: widget.navController, isDemo: _loginService.isDemo);

    widget.navController.pageId.value = null;
    widget.navController.pageId.addListener(_onPageChanged);
    if (_loginService.isNewUser) WidgetsBinding.instance.addPostFrameCallback((_) => _showFirstLaunch());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final locale = Localizations.localeOf(context);
    if (locale == _pagesLocale) return;

    _pagesLocale = locale;
    _rebuildPages();
  }

  @override
  void dispose() {
    widget.navController.pageId.removeListener(_onPageChanged);
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(50),
        child: AppShellBar(navController: widget.navController, isDemo: _loginService.isDemo),
      ),
      body: Row(
        children: [
          ValueListenableBuilder<String?>(
            valueListenable: widget.navController.pageId,
            builder: (context, _, _) {
              return AppSidebar(
                items: _buildMenu(),
                selectedIndex: _selectedIndex(),
                onTap: (i) => widget.navController.goTo(_pages[i].id),
              );
            },
          ),
          Expanded(
            child: Container(
              decoration: BoxDecoration(color: cs.surfaceContainerLow),
              child: Column(
                children: [
                  if (_loginService.isDemo) _DemoBanner(onExit: _loginService.logout),
                  Expanded(
                    child: AppShellBody(
                      nav: widget.navController,
                      pages: _pages,
                      topPadding: _loginService.isDemo ? _DemoBanner.gapBelow : ViewSettings.shellPadding,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _StatusBar(
        version: AppVersion.current,
        navController: widget.navController,
        isDemo: _loginService.isDemo,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // First launch
  // ---------------------------------------------------------------------------

  void _showFirstLaunch() {
    if (!mounted) return;

    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => FirstLaunchDialog(navController: widget.navController),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Page rebuilding
  // ---------------------------------------------------------------------------

  void _rebuildPages() {
    final nextPages = _shellPageFactory.build(AppLocalizations.of(context)!)
      ..sort((a, b) => a.order.compareTo(b.order));

    final currentPageId = widget.navController.pageId.value;
    final stillExists = nextPages.any((p) => p.id == currentPageId);

    if (nextPages.isNotEmpty && !stillExists) {
      widget.navController.goTo(nextPages.first.id);
    }

    _pages = nextPages;
  }

  // ---------------------------------------------------------------------------
  // Page/menu helpers
  // ---------------------------------------------------------------------------

  List<MenuItem> _buildMenu() {
    return [
      for (final page in _pages)
        MenuItem(
          icon: page.icon,
          label: page.label,
          category: page.category,
          hasDot: page.id == ShellPageFactory.whatsNewPageId && _whatsNew.hasUnseenChanges,
        ),
    ];
  }

  void _onPageChanged() {
    if (widget.navController.pageId.value == ShellPageFactory.whatsNewPageId) _whatsNew.markSeen();
  }

  int _selectedIndex() {
    final currentPageId = widget.navController.pageId.value;
    final index = _pages.indexWhere((p) => p.id == currentPageId);

    return index >= 0 ? index : 0;
  }
}

// ---------------------------------------------------------------------------
// Demo banner
// ---------------------------------------------------------------------------

class _DemoBanner extends StatelessWidget {
  static const double gapBelow = ViewSettings.sectionSpacing - ViewSettings.pagePadding;
  static const double _margin = ViewSettings.shellPadding + ViewSettings.pagePadding;

  final VoidCallback onExit;

  const _DemoBanner({required this.onExit});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.fromLTRB(_margin, _margin, _margin, 0),
      padding: ViewSettings.demoBannerPadding,
      decoration: BoxDecoration(
        color: cs.secondaryContainer,
        borderRadius: BorderRadius.circular(ViewSettings.panelRadius),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Row(
        spacing: ViewSettings.headerIconGap,
        children: [
          SizedBox(
            width: ViewSettings.headerIconBox,
            child: Icon(Icons.info_outline, size: ViewSettings.headerIconSize, color: cs.onSecondaryContainer),
          ),
          Expanded(
            child: Text(loc.demo_notice, style: TextStyle(color: cs.onSecondaryContainer)),
          ),
          FilledButton.icon(onPressed: onExit, icon: const Icon(Icons.logout), label: Text(loc.demo_exit)),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Status bar
// ---------------------------------------------------------------------------

class _StatusBar extends StatelessWidget {
  final String version;
  final PageNavController navController;
  final bool isDemo;

  const _StatusBar({required this.version, required this.navController, required this.isDemo});

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        border: Border(top: BorderSide(color: cs.outlineVariant)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (!isDemo) ...[
            BackupStatusChip(navController: navController),
            SyncStatusChip(navController: navController),
          ],
          const SizedBox(width: 12),
          InkWell(
            onTap: () => navController.goTo(ShellPageFactory.whatsNewPageId),
            child: _versionText(context),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  Widget _versionText(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final style = theme.textTheme.bodySmall?.copyWith(fontSize: 12);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(AppLocalizations.of(context)!.statusBar_version, style: style?.copyWith(color: cs.onSurfaceVariant)),
        const SizedBox(width: 6),
        Text(
          version,
          style: style?.copyWith(color: cs.onSurface, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
