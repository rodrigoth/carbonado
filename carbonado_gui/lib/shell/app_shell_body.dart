import 'package:material_ui/material_ui.dart';
import 'package:carbonado_gui/navigation/app_page.dart';
import 'package:carbonado_ui/controller/page_nav_controller.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';

// ---------------------------------------------------------------------------
// Shell body
// ---------------------------------------------------------------------------

class AppShellBody extends StatefulWidget {
  final PageNavController nav;
  final List<AppPage> pages;
  final double topPadding;

  const AppShellBody({
    super.key,
    required this.nav,
    required this.pages,
    this.topPadding = ViewSettings.shellPadding,
  });

  @override
  State<AppShellBody> createState() => _AppShellBodyState();
}

class _AppShellBodyState extends State<AppShellBody> {
  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  @override
  void initState() {
    super.initState();
    widget.nav.pageId.addListener(_syncPageController);
  }

  @override
  void didUpdateWidget(covariant AppShellBody oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.nav != widget.nav) {
      oldWidget.nav.pageId.removeListener(_syncPageController);
      widget.nav.pageId.addListener(_syncPageController);
    }

    final pagesChanged = !_samePageIds(oldWidget.pages, widget.pages);
    if (pagesChanged) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _syncPageController();
      });
    }
  }

  @override
  void dispose() {
    widget.nav.pageId.removeListener(_syncPageController);
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);

    return PageView.builder(
      controller: widget.nav.pageController,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: widget.pages.length,
      itemBuilder: (context, index) {
        final page = widget.pages[index];

        return Padding(
          padding: const EdgeInsets.all(ViewSettings.shellPadding).copyWith(top: widget.topPadding),
          child: _KeepAlivePage(
            key: ValueKey(locale),
            child: FocusTraversalGroup(child: Builder(builder: page.builder)),
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  bool _samePageIds(List<AppPage> a, List<AppPage> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].id != b[i].id) return false;
    }
    return true;
  }

  void _syncPageController() {
    final currentPageId = widget.nav.pageId.value;
    final index = widget.pages.indexWhere((p) => p.id == currentPageId);

    if (index < 0) return;
    if (!widget.nav.pageController.hasClients) return;

    final currentPage = widget.nav.pageController.page?.round();
    if (currentPage == index) return;

    widget.nav.pageController.jumpToPage(index);
  }
}

// ---------------------------------------------------------------------------
// Keep-alive page wrapper
// ---------------------------------------------------------------------------

class _KeepAlivePage extends StatefulWidget {
  final Widget child;

  const _KeepAlivePage({super.key, required this.child});

  @override
  State<_KeepAlivePage> createState() => _KeepAlivePageState();
}

class _KeepAlivePageState extends State<_KeepAlivePage> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
