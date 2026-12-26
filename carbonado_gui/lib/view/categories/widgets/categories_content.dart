import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:carbonado_domain/entities/category.dart';
import 'package:carbonado_domain/util/day_date.dart';
import 'package:carbonado_domain/util/money.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_gui/view/categories/categories_controller.dart';
import 'package:carbonado_gui/view/categories/widgets/category_form_dialog.dart';
import 'package:carbonado_ui/view/common/category_appearance.dart';
import 'package:carbonado_ui/view/common/confirm_dialog.dart';
import 'package:carbonado_ui/view/common/flex_table.dart';
import 'package:carbonado_ui/view/common/form_dialog.dart';
import 'package:carbonado_ui/view/common/labels.dart';
import 'package:carbonado_ui/view/common/op_result_feedback.dart';
import 'package:carbonado_ui/view/common/tile_section.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_ui/widgets/app_panel_bar.dart';

class CategoriesContent extends StatelessWidget {
  const CategoriesContent({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<CategoriesController>();

    return AppPanelBar(
      child: Scrollbar(
        controller: controller.scrollController,
        child: SingleChildScrollView(
          controller: controller.scrollController,
          padding: const EdgeInsets.only(right: ViewSettings.scrollbarGutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: ViewSettings.categorySectionGap,
            children: [
              for (final type in CategoryType.values) _TypeSection(type),
              if (controller.archived.isNotEmpty) const _ArchivedSection(),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Type section
// ---------------------------------------------------------------------------

class _TypeSection extends StatelessWidget {
  final CategoryType type;

  const _TypeSection(this.type);

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<CategoriesController>();
    final loc = AppLocalizations.of(context)!;
    final categories = controller.ofType(type);

    return TileSection(
      tileWidth: ViewSettings.categoryTileWidth,
      icon: _icon,
      title: loc.categories_sectionTitle(categoryTypeLabel(loc, type), categories.length),
      trailing: loc.categories_yearToDate(Money.formatCurrency(controller.yearTotalOf(type))),
      tiles: [
        for (final category in categories) _CategoryTile(category),
        AddTile(
          width: ViewSettings.categoryTileWidth,
          height: ViewSettings.categoryTileHeight,
          label: loc.categories_add,
          onTap: () => _onAddPressed(context),
        ),
      ],
    );
  }

  void _onAddPressed(BuildContext context) {
    showFormDialog(
      context,
      dialog: CategoryFormDialog(controller: context.read<CategoriesController>(), initialType: type),
      successMessage: AppLocalizations.of(context)!.categories_created,
    );
  }

  IconData get _icon => switch (type) {
    CategoryType.income => Icons.south_west,
    CategoryType.debt => Icons.credit_card_outlined,
    CategoryType.expense => Icons.north_east,
    CategoryType.saving => Icons.savings_outlined,
  };
}

// ---------------------------------------------------------------------------
// Archived section
// ---------------------------------------------------------------------------

class _ArchivedSection extends StatelessWidget {
  const _ArchivedSection();

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final categories = context.watch<CategoriesController>().archived;

    return TileSection(
      tileWidth: ViewSettings.categoryTileWidth,
      icon: Icons.archive_outlined,
      title: loc.categories_sectionTitle(loc.categories_archivedSection, categories.length),
      trailing: '',
      tiles: [for (final category in categories) _CategoryTile(category)],
    );
  }
}

// ---------------------------------------------------------------------------
// Category tile
// ---------------------------------------------------------------------------

class _CategoryTile extends StatefulWidget {
  final Category category;

  const _CategoryTile(this.category);

  @override
  State<_CategoryTile> createState() => _CategoryTileState();
}

class _CategoryTileState extends State<_CategoryTile> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final loc = AppLocalizations.of(context)!;
    final category = widget.category;
    final color = CategoryAppearance.colorOf(category.colorValue);

    return TileFrame(
      width: ViewSettings.categoryTileWidth,
      height: ViewSettings.categoryTileHeight,
      borderColor: _hovering ? color : cs.outlineVariant.withValues(alpha: ViewSettings.panelBorderAlpha),
      onHover: (hovering) => setState(() => _hovering = hovering),
      onTap: _onEditPressed,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CategoryBadge(
                category,
                size: ViewSettings.categoryTileBadgeSize,
                iconSize: ViewSettings.categoryTileIconSize,
              ),
              const Spacer(),
              if (_hovering)
                RowActions([
                  RowAction(icon: Icons.edit_outlined, tooltip: loc.categories_edit, onPressed: _onEditPressed),
                  if (category.archived)
                    RowAction(
                      icon: Icons.unarchive_outlined,
                      tooltip: loc.categories_restore,
                      onPressed: _onRestorePressed,
                    )
                  else
                    RowAction(
                      icon: Icons.archive_outlined,
                      tooltip: loc.categories_archive,
                      onPressed: _onArchivePressed,
                    ),
                  RowAction(icon: Icons.delete_outline, tooltip: loc.common_delete, onPressed: _onDeletePressed),
                ])
              else if (category.isRecurrent)
                Tooltip(
                  message: loc.column_recurrent,
                  child: Icon(Icons.repeat, size: ViewSettings.rowActionSize, color: cs.primary),
                ),
            ],
          ),
          const SizedBox(height: ViewSettings.categoryTileSectionGap),
          TableText(category.name, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: ViewSettings.categoryTileTextGap),
          TableText(category.note, style: TextStyle(color: cs.onSurfaceVariant)),
          const Spacer(),
          const Divider(height: ViewSettings.categoryTileSectionGap),
          _buildStats(context),
        ],
      ),
    );
  }

  Widget _buildStats(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final loc = AppLocalizations.of(context)!;
    final stats = context.read<CategoriesController>().statsOf(widget.category);
    final average = stats.monthlyAverageCents;
    final lastUsed = stats.lastUsedMs;
    final usage = lastUsed == null
        ? loc.categories_transactions(stats.transactionCount)
        : loc.categories_usage(
            loc.categories_transactions(stats.transactionCount),
            loc.categories_lastUsed(DayDate.daysSince(lastUsed)),
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStatRow(
          context,
          loc.categories_monthlyAverageLabel,
          average == null ? '' : Money.formatCurrency(average),
        ),
        const SizedBox(height: ViewSettings.categoryTileTextGap),
        _buildStatRow(context, loc.categories_yearToDateLabel, Money.formatCurrency(stats.yearCents)),
        const SizedBox(height: ViewSettings.categoryTileTextGap),
        TableText(
          usage,
          style: TextStyle(fontSize: ViewSettings.tableHeaderFontSize, color: cs.onSurfaceVariant),
        ),
      ],
    );
  }

  Widget _buildStatRow(BuildContext context, String label, String value) {
    return Row(
      children: [
        Expanded(
          child: TableText(label, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w600, fontFeatures: [FontFeature.tabularFigures()]),
        ),
      ],
    );
  }

  void _onEditPressed() {
    showFormDialog(
      context,
      dialog: CategoryFormDialog(controller: context.read<CategoriesController>(), category: widget.category),
      successMessage: AppLocalizations.of(context)!.categories_updated,
    );
  }

  Future<void> _onArchivePressed() async {
    final controller = context.read<CategoriesController>();
    final loc = AppLocalizations.of(context)!;
    final confirmed = await showConfirmDialog(
      context,
      title: loc.categories_archive,
      message: loc.categories_archiveConfirm(widget.category.name),
      confirmLabel: loc.common_archive,
    );
    if (!mounted || !confirmed) return;

    showOpResult(context, controller.archive(widget.category), successMessage: loc.categories_archived);
  }

  void _onRestorePressed() {
    showOpResult(
      context,
      context.read<CategoriesController>().restore(widget.category),
      successMessage: AppLocalizations.of(context)!.categories_restored,
    );
  }

  Future<void> _onDeletePressed() async {
    final controller = context.read<CategoriesController>();
    final loc = AppLocalizations.of(context)!;
    final confirmed = await showConfirmDialog(
      context,
      title: loc.categories_delete,
      message: loc.categories_deleteConfirm(widget.category.name),
      confirmLabel: loc.common_delete,
    );
    if (!mounted || !confirmed) return;

    showOpResult(context, controller.delete(widget.category), successMessage: loc.categories_deleted);
  }
}
