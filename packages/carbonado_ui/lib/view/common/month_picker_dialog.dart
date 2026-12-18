import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';

// ---------------------------------------------------------------------------
// Month picker dialog
// ---------------------------------------------------------------------------

class MonthPickerDialog extends StatefulWidget {
  final BudgetMonth? selected;

  const MonthPickerDialog({super.key, this.selected});

  @override
  State<MonthPickerDialog> createState() => _MonthPickerDialogState();
}

class _MonthPickerDialogState extends State<MonthPickerDialog> {
  late int _year = (widget.selected?.year ?? DateTime.now().year).clamp(
    ViewSettings.firstPickerYear,
    ViewSettings.lastPickerYear,
  );

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return AlertDialog(
      title: Row(
        children: [
          IconButton(
            tooltip: loc.monthPicker_previousYear,
            icon: const Icon(Icons.chevron_left),
            onPressed: _year > ViewSettings.firstPickerYear ? () => setState(() => _year--) : null,
          ),
          Expanded(child: Text('$_year', textAlign: TextAlign.center)),
          IconButton(
            tooltip: loc.monthPicker_nextYear,
            icon: const Icon(Icons.chevron_right),
            onPressed: _year < ViewSettings.lastPickerYear ? () => setState(() => _year++) : null,
          ),
        ],
      ),
      content: SizedBox(
        width: ViewSettings.monthPickerWidth,
        child: Wrap(
          spacing: ViewSettings.monthPickerSpacing,
          runSpacing: ViewSettings.monthPickerSpacing,
          children: [
            for (var month = 1; month <= BudgetMonth.monthsInYear; month++)
              _monthButton(BudgetMonth(year: _year, month: month)),
          ],
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(loc.common_cancel))],
    );
  }

  Widget _monthButton(BudgetMonth month) {
    final label = Text(DateFormat.MMM().format(DateTime(month.year, month.month)));
    void select() => Navigator.pop(context, month);

    return SizedBox(
      width: ViewSettings.monthPickerButtonWidth,
      child: month == widget.selected
          ? FilledButton(onPressed: select, child: label)
          : OutlinedButton(onPressed: select, child: label),
    );
  }
}
