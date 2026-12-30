import 'dart:math';
import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/api/import_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/dto/import_mapping.dart';
import 'package:carbonado_domain/dto/import_preview.dart';
import 'package:carbonado_domain/dto/import_profile.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/util/date_pattern.dart';
import 'package:carbonado_domain/util/money.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/flex_table.dart';
import 'package:carbonado_ui/view/common/form_dialog.dart';
import 'package:carbonado_ui/view/common/form_fields.dart';
import 'package:carbonado_ui/view/common/page_header_bar.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_ui/widgets/dropdown_widget.dart';
import 'package:carbonado_gui/view/import/import_controller.dart';

enum _ColumnRole { date, amount, payee, notes, ignored }

class ImportProfileDialog extends StatefulWidget {
  final ImportController controller;
  final Account account;
  final Uint8List bytes;

  const ImportProfileDialog({super.key, required this.controller, required this.account, required this.bytes});

  @override
  State<ImportProfileDialog> createState() => _ImportProfileDialogState();
}

class _ImportProfileDialogState extends State<ImportProfileDialog> {
  static const int _previewRowCount = 3;
  static const ValueKey<String> _fileOptionsKey = ValueKey('fileOptions');

  late String _delimiter;
  late ImportEncoding _encoding;
  late int _skipLines;
  late String _decimalSeparator;
  late bool _invertSign;
  int? _dateColumn;
  int? _amountColumn;
  int? _payeeColumn;
  int? _notesColumn;
  String? _dateFormat;
  String? _ambiguousDate;
  String? _dateExample;
  List<String> _dateFormats = const [];
  List<String> _dateChoices = const [];
  List<ImportSampleLine> _sample = const [];
  String? _sampleError;
  ImportPreview? _preview;
  bool _hasMinusSigns = false;

  @override
  void initState() {
    super.initState();
    final profile = widget.controller.profile;
    if (profile == null) {
      _detect();
    } else {
      _load(profile);
    }
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final sampleError = _sampleError;
    final ambiguousDate = _ambiguousDate;
    final rows = _preview?.rows ?? const <ImportRow>[];
    final skippedCount = _preview?.errors.length ?? 0;

    return FormDialog(
      title: loc.import_profileTitle(widget.account.name),
      submitLabel: rows.isEmpty ? loc.import_saveAndImport : loc.import_importCount(rows.length),
      onSubmit: _submit,
      width: ViewSettings.profileDialogWidth,
      children: [
        Text(loc.import_profileIntro),
        if (sampleError != null)
          FormError(sampleError)
        else if (_sample.isEmpty)
          Text(loc.import_noSample)
        else
          _SampleTable(
            lines: _sample,
            skipLines: _skipLines,
            roleOf: _roleOf,
            onRoleChanged: (column, role) => _update(() => _assignRole(column, role)),
          ),
        if (ambiguousDate != null)
          _ChoiceField<String>(
            label: loc.import_dateQuestion(ambiguousDate),
            value: _dateFormat,
            items: _dateFormats,
            labelOf: (format) => _dateReading(ambiguousDate, format),
            onChanged: (format) => _update(() => _dateFormat = format),
          ),
        if (rows.isNotEmpty) ...[
          if (!_hasMinusSigns)
            _ChoiceField<bool>(
              label: loc.import_noSignQuestion,
              value: _invertSign,
              items: const [true, false],
              labelOf: (isOut) => isOut ? loc.import_moneyOut : loc.import_moneyIn,
              onChanged: (isOut) => _update(() => _invertSign = isOut),
            ),
          SectionTitle(loc.import_sectionCheck),
          if (rows.length > _previewRowCount) Text(loc.import_previewExample(_previewRowCount, rows.length)),
          _PreviewTable(rows: rows.take(_previewRowCount).toList(), dateOf: _longDate),
        ],
        if (skippedCount > 0) FormError(loc.import_linesSkipped(skippedCount)),
        ExpansionTile(
          key: _fileOptionsKey,
          title: Text(loc.import_fileOptions),
          tilePadding: EdgeInsets.zero,
          shape: const Border(),
          childrenPadding: const EdgeInsets.only(bottom: ViewSettings.fieldGap),
          expandedAlignment: Alignment.centerLeft,
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: _buildFileOptions(loc, _dateExample),
        ),
      ],
    );
  }

  List<Widget> _buildFileOptions(AppLocalizations loc, String? dateExample) => [
    Wrap(
      spacing: ViewSettings.fieldGap,
      runSpacing: ViewSettings.fieldGap,
      children: [
        _OptionField<String>(
          label: loc.field_delimiter,
          value: _delimiter,
          items: {...ImportService.delimiterCandidates, _delimiter}.toList(),
          labelOf: (delimiter) => _delimiterLabel(loc, delimiter),
          onChanged: (delimiter) => _update(() => _detect(delimiter: delimiter)),
        ),
        _OptionField<ImportEncoding>(
          label: loc.field_encoding,
          value: _encoding,
          items: ImportEncoding.values,
          labelOf: (encoding) => _encodingLabel(loc, encoding),
          onChanged: (encoding) => _update(() => _encoding = encoding),
        ),
        _OptionField<String>(
          label: loc.field_numberFormat,
          value: _decimalSeparator,
          items: ImportProfile.decimalSeparators,
          labelOf: _numberExample,
          onChanged: (separator) => _update(() => _decimalSeparator = separator),
        ),
        if (dateExample != null)
          _OptionField<String>(
            label: loc.import_dateMeaning(dateExample),
            value: _dateFormat ?? _dateChoices.first,
            items: {..._dateChoices, ?_dateFormat}.toList(),
            labelOf: (format) => _dateReading(dateExample, format),
            onChanged: (format) => _update(() => _dateFormat = format),
          ),
      ],
    ),
    const SizedBox(height: ViewSettings.fieldGap),
    if (_hasMinusSigns) ...[
      Row(
        spacing: ViewSettings.fieldGap,
        children: [
          Text(
            loc.import_swapSigns,
            style: TextStyle(
              fontSize: ViewSettings.labelFontSize,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          _ChoiceButtons<bool>(
            value: _invertSign,
            items: const [false, true],
            labelOf: (isSwapped) => isSwapped ? loc.common_yes : loc.common_no,
            onChanged: (value) => _update(() => _invertSign = value),
          ),
        ],
      ),
      const SizedBox(height: ViewSettings.fieldGap),
    ],
    OutlinedButton.icon(
      onPressed: () => _update(_detect),
      icon: const Icon(Icons.auto_fix_high, size: ViewSettings.headerIconSize),
      label: Text(loc.import_detectAgain),
    ),
  ];

  // ---------------------------------------------------------------------------
  // Mapping
  // ---------------------------------------------------------------------------

  void _update(VoidCallback change) => setState(() {
    change();
    _refresh();
  });

  void _load(ImportProfile profile) {
    _delimiter = profile.delimiter;
    _encoding = profile.encoding;
    _skipLines = profile.skipLines;
    _decimalSeparator = profile.decimalSeparator;
    _invertSign = profile.invertSign;
    _dateColumn = profile.dateColumn;
    _amountColumn = profile.amountColumn;
    _payeeColumn = profile.payeeColumns.firstOrNull;
    _notesColumn = profile.notesColumns.firstOrNull;
    _useDates(_detected());
    _dateFormat = profile.dateFormat;
  }

  void _detect({String? delimiter}) {
    final mapping = widget.controller.detectMapping(widget.bytes, delimiter: delimiter);
    _delimiter = mapping.delimiter;
    _encoding = mapping.encoding;
    _skipLines = mapping.skipLines;
    _dateColumn = mapping.dateColumn;
    _amountColumn = mapping.amountColumn;
    _payeeColumn = mapping.payeeColumn;
    _notesColumn = mapping.notesColumn;
    _useDates(mapping);
    _useAmounts(mapping);
  }

  ImportMapping _detected() => widget.controller.detectMapping(
    widget.bytes,
    delimiter: _delimiter,
    dateColumn: _dateColumn,
    amountColumn: _amountColumn,
  );

  void _useDates(ImportMapping mapping) {
    _dateFormats = mapping.dateFormats;
    _dateFormat = mapping.dateFormats.firstOrNull;
    _ambiguousDate = mapping.ambiguousDate;
    _dateChoices = mapping.dateChoices;
    _dateExample = mapping.dateExample;
  }

  void _useAmounts(ImportMapping mapping) {
    _decimalSeparator = mapping.decimalSeparator ?? Money.decimalSeparator;
    _invertSign = mapping.invertSign;
  }

  _ColumnRole _roleOf(int column) {
    if (column == _dateColumn) return _ColumnRole.date;
    if (column == _amountColumn) return _ColumnRole.amount;
    if (column == _payeeColumn) return _ColumnRole.payee;
    if (column == _notesColumn) return _ColumnRole.notes;

    return _ColumnRole.ignored;
  }

  void _assignRole(int column, _ColumnRole role) {
    if (role == _roleOf(column)) return;

    if (column == _dateColumn) {
      _dateColumn = null;
      _dateFormats = const [];
      _dateFormat = null;
      _ambiguousDate = null;
      _dateChoices = const [];
      _dateExample = null;
    }
    if (column == _amountColumn) _amountColumn = null;
    if (column == _payeeColumn) _payeeColumn = null;
    if (column == _notesColumn) _notesColumn = null;

    switch (role) {
      case _ColumnRole.date:
        _dateColumn = column;
        final mapping = _detected();
        _useDates(mapping);
        _skipLines = mapping.skipLines;
      case _ColumnRole.amount:
        _amountColumn = column;
        final mapping = _detected();
        _useAmounts(mapping);
        _skipLines = mapping.skipLines;
      case _ColumnRole.payee:
        _payeeColumn = column;
      case _ColumnRole.notes:
        _notesColumn = column;
      case _ColumnRole.ignored:
        break;
    }
  }

  void _refresh() {
    final sample = widget.controller.sample(
      widget.bytes,
      delimiter: _delimiter,
      encoding: _encoding,
      firstLine: max(0, _skipLines - 1),
    );
    _sample = sample.data ?? const [];
    _sampleError = sample.message;
    final draft = _draft;
    _preview = draft == null ? null : widget.controller.previewWith(draft, widget.bytes).data;
    _hasMinusSigns = _preview?.rows.any((row) => (row.amountCents < 0) != _invertSign) ?? false;
  }

  ImportProfile? get _draft {
    final dateColumn = _dateColumn;
    final dateFormat = _dateFormat;
    final amountColumn = _amountColumn;
    if (dateColumn == null || dateFormat == null || amountColumn == null) return null;

    return ImportProfile(
      accountId: widget.account.id,
      delimiter: _delimiter,
      encoding: _encoding,
      skipLines: _skipLines,
      dateColumn: dateColumn,
      dateFormat: dateFormat,
      amountColumn: amountColumn,
      decimalSeparator: _decimalSeparator,
      invertSign: _invertSign,
      payeeColumns: [?_payeeColumn],
      notesColumns: [?_notesColumn],
    );
  }

  OpResult<Object?> _submit() {
    final loc = AppLocalizations.of(context)!;
    if (_dateColumn == null) return invalidForm(loc.import_dateColumnRequired);
    if (_amountColumn == null) return invalidForm(loc.import_amountColumnRequired);

    final draft = _draft;
    if (draft == null || (_preview?.rows ?? const []).isEmpty) return invalidForm(loc.import_noReadableLine);

    return widget.controller.saveProfile(
      widget.account,
      delimiter: draft.delimiter,
      encoding: draft.encoding,
      skipLines: draft.skipLines,
      dateColumn: draft.dateColumn,
      dateFormat: draft.dateFormat,
      amountColumn: draft.amountColumn,
      decimalSeparator: draft.decimalSeparator,
      invertSign: draft.invertSign,
      payeeColumns: draft.payeeColumns,
      notesColumns: draft.notesColumns,
    );
  }

  // ---------------------------------------------------------------------------
  // Labels
  // ---------------------------------------------------------------------------

  String _longDate(int ms) => DateFormat.yMMMMd().format(DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true));

  String _dateReading(String date, String format) {
    final dateMs = DatePattern.tryParse(format)!.parseToMs(date);

    return dateMs == null ? format : _longDate(dateMs);
  }

  String _numberExample(String separator) => separator == ImportProfile.commaSeparator ? '1.234,56' : '1,234.56';

  String _delimiterLabel(AppLocalizations loc, String delimiter) => switch (delimiter) {
    ';' => loc.import_delimiterSemicolon,
    ',' => loc.import_delimiterComma,
    '\t' => loc.import_delimiterTab,
    '|' => loc.import_delimiterBar,
    _ => delimiter,
  };

  String _encodingLabel(AppLocalizations loc, ImportEncoding encoding) => switch (encoding) {
    ImportEncoding.utf8 => loc.import_encodingUtf8,
    ImportEncoding.latin1 => loc.import_encodingLatin1,
  };
}

// ---------------------------------------------------------------------------
// Question answered with one click
// ---------------------------------------------------------------------------

class _ChoiceField<T extends Object> extends StatelessWidget {
  final String label;
  final T? value;
  final List<T> items;
  final String Function(T item) labelOf;
  final ValueChanged<T> onChanged;

  const _ChoiceField({
    required this.label,
    required this.value,
    required this.items,
    required this.labelOf,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return LabeledField(
      label: label,
      child: _ChoiceButtons<T>(value: value, items: items, labelOf: labelOf, onChanged: onChanged),
    );
  }
}

class _ChoiceButtons<T extends Object> extends StatelessWidget {
  final T? value;
  final List<T> items;
  final String Function(T item) labelOf;
  final ValueChanged<T> onChanged;

  const _ChoiceButtons({required this.value, required this.items, required this.labelOf, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<T>(
      segments: [for (final item in items) ButtonSegment(value: item, label: Text(labelOf(item)))],
      selected: {
        for (final item in items)
          if (item == value) item,
      },
      emptySelectionAllowed: true,
      onSelectionChanged: (selected) {
        if (selected.isNotEmpty) onChanged(selected.first);
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Compact dropdown of a file option
// ---------------------------------------------------------------------------

class _OptionField<T> extends StatelessWidget {
  final String label;
  final T value;
  final List<T> items;
  final String Function(T item) labelOf;
  final ValueChanged<T> onChanged;

  const _OptionField({
    required this.label,
    required this.value,
    required this.items,
    required this.labelOf,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: ViewSettings.selectorWidth,
      child: FormDropdownField<T>(label: label, value: value, items: items, labelOf: labelOf, onChanged: onChanged),
    );
  }
}

// ---------------------------------------------------------------------------
// Transactions as they will be imported
// ---------------------------------------------------------------------------

class _PreviewTable extends StatelessWidget {
  final List<ImportRow> rows;
  final String Function(int ms) dateOf;

  const _PreviewTable({required this.rows, required this.dateOf});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Table(
      columnWidths: const {0: IntrinsicColumnWidth(), 2: IntrinsicColumnWidth()},
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      border: TableBorder(horizontalInside: BorderSide(color: cs.outlineVariant)),
      children: [
        for (final row in rows)
          TableRow(
            children: [
              Text(dateOf(row.dateMs)),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: ViewSettings.tableCellGap,
                  vertical: ViewSettings.sampleCellPadding,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TableText(row.payee),
                    if (row.notes.isNotEmpty)
                      TableText(
                        row.notes,
                        style: TextStyle(fontSize: ViewSettings.tableHeaderFontSize, color: cs.onSurfaceVariant),
                      ),
                  ],
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: MoneyText(row.amountCents, bold: true, colorPositive: true, colorNegative: true),
              ),
            ],
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// First lines of the file with the meaning of each column
// ---------------------------------------------------------------------------

class _SampleTable extends StatefulWidget {
  final List<ImportSampleLine> lines;
  final int skipLines;
  final _ColumnRole Function(int column) roleOf;
  final void Function(int column, _ColumnRole role) onRoleChanged;
  const _SampleTable({required this.lines, required this.skipLines, required this.roleOf, required this.onRoleChanged});

  @override
  State<_SampleTable> createState() => _SampleTableState();
}

class _SampleTableState extends State<_SampleTable> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final columnCount = widget.lines.fold(0, (count, line) => max(count, line.cells.length));

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: cs.outlineVariant),
        borderRadius: BorderRadius.circular(ViewSettings.fieldRadius),
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) => Scrollbar(
          controller: _scrollController,
          thumbVisibility: true,
          child: SingleChildScrollView(
            controller: _scrollController,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(bottom: ViewSettings.scrollbarGutter),
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: constraints.maxWidth),
              child: Table(
                defaultColumnWidth: const IntrinsicColumnWidth(),
                columnWidths: {columnCount - 1: const IntrinsicColumnWidth(flex: 1)},
                border: TableBorder(horizontalInside: BorderSide(color: cs.outlineVariant)),
                children: [
                  TableRow(
                    decoration: BoxDecoration(color: cs.surfaceContainerHigh),
                    children: [
                      for (var column = 1; column <= columnCount; column++)
                        _RoleCell(role: widget.roleOf(column), onChanged: (role) => widget.onRoleChanged(column, role)),
                    ],
                  ),
                  for (final line in widget.lines)
                    TableRow(
                      children: [
                        for (var index = 0; index < columnCount; index++)
                          _SampleCell(
                            text: index < line.cells.length ? line.cells[index].trim() : '',
                            role: widget.roleOf(index + 1),
                            isTitle: line.index < widget.skipLines,
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleCell extends StatelessWidget {
  final _ColumnRole role;
  final ValueChanged<_ColumnRole> onChanged;

  const _RoleCell({required this.role, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.all(ViewSettings.sampleCellPadding),
      child: Align(
        alignment: role == _ColumnRole.amount ? Alignment.centerRight : Alignment.centerLeft,
        child: SizedBox(
          width: ViewSettings.sampleRoleWidth,
          child: DropdownWidget<_ColumnRole>(
            value: role,
            items: _ColumnRole.values,
            labelOf: (role) => _label(loc, role),
            onChanged: onChanged,
            borderRadius: ViewSettings.fieldRadius,
          ),
        ),
      ),
    );
  }

  String _label(AppLocalizations loc, _ColumnRole role) => switch (role) {
    _ColumnRole.date => loc.column_date,
    _ColumnRole.amount => loc.column_amount,
    _ColumnRole.payee => loc.column_payee,
    _ColumnRole.notes => loc.column_notes,
    _ColumnRole.ignored => loc.import_columnIgnored,
  };
}

class _SampleCell extends StatelessWidget {
  final String text;
  final _ColumnRole role;
  final bool isTitle;
  const _SampleCell({required this.text, required this.role, required this.isTitle});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final used = role != _ColumnRole.ignored;
    final highlighted = used && !isTitle;
    return Container(
      color: highlighted ? cs.primaryContainer.withValues(alpha: ViewSettings.sampleRoleAlpha) : null,
      padding: const EdgeInsets.symmetric(
        horizontal: ViewSettings.sampleTextInset,
        vertical: ViewSettings.sampleCellPadding,
      ),
      constraints: const BoxConstraints(maxWidth: ViewSettings.sampleCellMaxWidth),
      child: Text(
        text,
        textAlign: role == _ColumnRole.amount ? TextAlign.end : TextAlign.start,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: ViewSettings.tableHeaderFontSize,
          fontWeight: isTitle ? FontWeight.w600 : null,
          color: highlighted ? cs.onSurface : cs.onSurfaceVariant,
        ),
      ),
    );
  }
}
