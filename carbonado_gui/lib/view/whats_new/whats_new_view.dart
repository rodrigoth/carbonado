import 'package:carbonado_gui/dto/release_notes.dart';
import 'package:carbonado_gui/view/whats_new/release_notes_list.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/theme/status_colors.dart';
import 'package:carbonado_ui/view/common/page_header_bar.dart';
import 'package:carbonado_ui/view/common/page_icons.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_ui/widgets/app_panel_bar.dart';
import 'package:carbonado_ui/widgets/settings_section_widget.dart';
import 'package:material_ui/material_ui.dart';

// ---------------------------------------------------------------------------
// What's new page
// ---------------------------------------------------------------------------

class WhatsNewView extends StatefulWidget {
  const WhatsNewView({super.key});

  @override
  State<WhatsNewView> createState() => _WhatsNewViewState();
}

class _WhatsNewViewState extends State<WhatsNewView> {
  final ScrollController _scrollController = ScrollController();

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.all(ViewSettings.pagePadding),
      child: Column(
        children: [
          PageHeaderBar(icon: PageIcons.whatsNew, title: loc.nav_whatsNew, actions: (_) => const []),
          const SizedBox(height: ViewSettings.sectionSpacing),
          Expanded(
            child: AppPanelBar(
              child: Scrollbar(
                controller: _scrollController,
                child: SingleChildScrollView(
                  controller: _scrollController,
                  padding: const EdgeInsets.only(right: ViewSettings.scrollbarGutter),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: ViewSettings.categorySectionPadding,
                    children: [for (final release in releaseNotesList(loc)) _release(loc, release)],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  Widget _release(AppLocalizations loc, ReleaseNotes release) => SettingsSectionWidget(
    title: release.version,
    children: [
      if (release.hasNewDatabase)
        _ChangeRow(icon: Icons.warning_amber_rounded, color: StatusColors.warning, text: loc.whatsNew_newDatabase),
      for (final change in release.changes) _ChangeRow(icon: Icons.check, text: change),
    ],
  );
}

// ---------------------------------------------------------------------------
// Change row
// ---------------------------------------------------------------------------

class _ChangeRow extends StatelessWidget {
  static const EdgeInsets _padding = EdgeInsets.symmetric(horizontal: 16, vertical: 12);

  final IconData icon;
  final String text;
  final Color? color;

  const _ChangeRow({required this.icon, required this.text, this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: _padding,
      child: Row(
        spacing: ViewSettings.headerIconGap,
        children: [
          Icon(icon, size: ViewSettings.headerIconSize, color: color ?? Theme.of(context).colorScheme.primary),
          Expanded(
            child: Text(text, style: TextStyle(color: color)),
          ),
        ],
      ),
    );
  }
}
