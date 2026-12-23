import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/dto/staged_transaction.dart';
import 'package:carbonado_domain/util/day_date.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/flex_table.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';

// ---------------------------------------------------------------------------
// Staged entry summary
// ---------------------------------------------------------------------------

class EntrySummary extends StatelessWidget {
  final StagedLine line;
  final String accountName;

  const EntrySummary({super.key, required this.line, required this.accountName});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final row = line.row;
    final match = line.match;
    final mutedStyle = TextStyle(fontSize: ViewSettings.tableHeaderFontSize, color: cs.onSurfaceVariant);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(ViewSettings.fieldRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(ViewSettings.summaryTilePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: TableText(
                    row.payee,
                    style: const TextStyle(fontSize: ViewSettings.fieldFontSize, fontWeight: FontWeight.w600),
                  ),
                ),
                MoneyText(row.amountCents, bold: true, colorPositive: true),
              ],
            ),
            const SizedBox(height: ViewSettings.labelGap),
            Text('${DayDate.formatFr(row.dateMs)} · $accountName', style: mutedStyle),
            if (row.notes.isNotEmpty) Text(row.notes, style: mutedStyle),
            if (match != null) ...[
              const SizedBox(height: ViewSettings.labelGap),
              Row(
                children: [
                  StatusPill(loc.import_possibleDuplicate, warning: true),
                  const SizedBox(width: ViewSettings.labelGap),
                  Expanded(
                    child: TableText(
                      loc.import_duplicateOf(DayDate.formatFr(match.dateOccurred), match.payee),
                      style: mutedStyle,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
