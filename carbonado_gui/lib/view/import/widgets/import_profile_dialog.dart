import 'dart:math';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/api/import_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/dto/import_profile.dart';
import 'package:carbonado_domain/util/money.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/form_dialog.dart';
import 'package:carbonado_ui/view/common/form_fields.dart';
import 'package:carbonado_ui/view/common/page_header_bar.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_gui/view/import/import_controller.dart';

class ImportProfileDialog extends StatefulWidget {
  final ImportController controller;
  final Account account;
  final Uint8List? bytes;
  final String submitLabel;

  const ImportProfileDialog({
    super.key,
    required this.controller,
    required this.account,
    required this.bytes,
    required this.submitLabel,
  });

  @override
  State<ImportProfileDialog> createState() => _ImportProfileDialogState();
}

class _ImportProfileDialogState extends State<ImportProfileDialog> {
  static const String _defaultDateFormat = 'dd/MM/yyyy';
  static const int _defaultSkipLines = 1;
  static const int _defaultDateColumn = 1;
  static const String _columnSeparator = ',';
  static final RegExp _numberPattern = RegExp(r'^\d{0,3}$');
  static final RegExp _columnsPattern = RegExp(r'^[\d,]*$');

  late final ImportProfile? _profile = widget.controller.profile;
  late final ImportFileFormat? _detected = _detectFormat();
  late final TextEditingController _delimiterController = TextEditingController(
    text: _profile?.delimiter ?? _detected?.delimiter ?? ImportService.delimiterCandidates.first,
  );
  late final TextEditingController _skipController = TextEditingController(
    text: '${_profile?.skipLines ?? _defaultSkipLines}',
  );
  late final TextEditingController _dateColumnController = TextEditingController(
    text: '${_profile?.dateColumn ?? _defaultDateColumn}',
  );
  late final TextEditingController _dateFormatController = TextEditingController(
    text: _profile?.dateFormat ?? _defaultDateFormat,
  );
  late final TextEditingController _amountController = TextEditingController(
    text: _profile?.amountColumn.toString() ?? '',
  );
  late final TextEditingController _payeeController = TextEditingController(
    text: (_profile?.payeeColumns ?? const []).join(_columnSeparator),
  );
  late final TextEditingController _notesController = TextEditingController(
    text: (_profile?.notesColumns ?? const []).join(_columnSeparator),
  );
  late ImportEncoding _encoding = _profile?.encoding ?? _detected?.encoding ?? ImportEncoding.utf8;
  late String _decimalSeparator = _profile?.decimalSeparator ?? Money.decimalSeparator;
  late bool _invertSign = _profile?.invertSign ?? false;
  List<List<String>> _sample = const [];
  String? _sampleError;

  @override
  void initState() {
    super.initState();
    _refreshSample();
  }

  @override
  void dispose() {
    _delimiterController.dispose();
    _skipController.dispose();
    _dateColumnController.dispose();
    _dateFormatController.dispose();
    _amountController.dispose();
    _payeeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return FormDialog(
      title: loc.import_profileTitle(widget.account.name),
      submitLabel: widget.submitLabel,
      onSubmit: _submit,
      width: ViewSettings.profileDialogWidth,
      children: [
        SectionTitle(loc.import_sectionFile),
        ListenableBuilder(
          listenable: Listenable.merge([_dateColumnController, _amountController, _payeeController, _notesController]),
          builder: (context, _) => _buildSample(loc),
        ),
        _FieldRow([
          FormTextField(
            label: loc.field_delimiter,
            controller: _delimiterController,
            onChanged: (_) => setState(_refreshSample),
          ),
          FormDropdownField<ImportEncoding>(
            label: loc.field_encoding,
            value: _encoding,
            items: ImportEncoding.values,
            labelOf: (encoding) => _encodingLabel(loc, encoding),
            onChanged: (encoding) => setState(() {
              _encoding = encoding;
              _refreshSample();
            }),
          ),
          FormTextField(label: loc.field_skipLines, controller: _skipController, allowedPattern: _numberPattern),
        ]),
        SectionTitle(loc.import_sectionColumns),
        _FieldRow([
          FormTextField(label: loc.field_dateColumn, controller: _dateColumnController, allowedPattern: _numberPattern),
          FormTextField(label: loc.field_dateFormat, controller: _dateFormatController, hint: loc.field_dateFormatHint),
        ]),
        _FieldRow([
          FormTextField(
            label: loc.field_amountColumn,
            controller: _amountController,
            hint: loc.field_amountColumnHint,
            allowedPattern: _numberPattern,
          ),
          FormDropdownField<String>(
            label: loc.field_decimalSeparator,
            value: _decimalSeparator,
            items: ImportProfile.decimalSeparators,
            labelOf: (separator) => separator,
            onChanged: (separator) => setState(() => _decimalSeparator = separator),
          ),
        ]),
        FormToggleField(
          label: loc.field_invertSign,
          value: _invertSign,
          onChanged: (value) => setState(() => _invertSign = value),
        ),
        _FieldRow([
          FormTextField(
            label: loc.field_payeeColumns,
            controller: _payeeController,
            hint: loc.field_columnsHint,
            allowedPattern: _columnsPattern,
          ),
          FormTextField(
            label: loc.field_notesColumns,
            controller: _notesController,
            hint: loc.field_columnsHint,
            allowedPattern: _columnsPattern,
          ),
        ]),
      ],
    );
  }

  ImportFileFormat? _detectFormat() {
    final bytes = widget.bytes;

    return _profile != null || bytes == null ? null : widget.controller.detectFormat(bytes);
  }

  Widget _buildSample(AppLocalizations loc) {
    final error = _sampleError;
    if (error != null) return FormError(error);
    if (_sample.isEmpty) return Text(loc.import_noSample);

    return _SampleTable(lines: _sample, roles: _roles(loc));
  }

  Map<int, String> _roles(AppLocalizations loc) {
    final roles = <int, String>{};
    for (final column in _columns(_notesController)) {
      roles[column] = loc.column_notes;
    }
    for (final column in _columns(_payeeController)) {
      roles[column] = loc.column_payee;
    }
    final amount = _optionalInt(_amountController);
    if (amount != null) roles[amount] = loc.column_amount;
    final date = _optionalInt(_dateColumnController);
    if (date != null) roles[date] = loc.column_date;

    return roles;
  }

  void _refreshSample() {
    final bytes = widget.bytes;
    if (bytes == null) return;

    final result = widget.controller.sample(bytes, delimiter: _delimiterController.text, encoding: _encoding);
    _sample = result.data ?? const [];
    _sampleError = result.message;
  }

  String _encodingLabel(AppLocalizations loc, ImportEncoding encoding) => switch (encoding) {
    ImportEncoding.utf8 => loc.import_encodingUtf8,
    ImportEncoding.latin1 => loc.import_encodingLatin1,
  };

  OpResult<Object?> _submit() {
    final loc = AppLocalizations.of(context)!;
    final dateColumn = _optionalInt(_dateColumnController);
    if (dateColumn == null) return invalidForm(loc.import_dateColumnRequired);
    final amountColumn = _optionalInt(_amountController);
    if (amountColumn == null) return invalidForm(loc.import_amountColumnRequired);

    return widget.controller.saveProfile(
      widget.account,
      delimiter: _delimiterController.text,
      encoding: _encoding,
      skipLines: _optionalInt(_skipController) ?? 0,
      dateColumn: dateColumn,
      dateFormat: _dateFormatController.text,
      amountColumn: amountColumn,
      decimalSeparator: _decimalSeparator,
      invertSign: _invertSign,
      payeeColumns: _columns(_payeeController),
      notesColumns: _columns(_notesController),
    );
  }

  int? _optionalInt(TextEditingController controller) => int.tryParse(controller.text.trim());

  List<int> _columns(TextEditingController controller) => [
    for (final item in controller.text.split(_columnSeparator))
      if (item.isNotEmpty) int.parse(item),
  ];
}

// ---------------------------------------------------------------------------
// Fields side by side
// ---------------------------------------------------------------------------

class _FieldRow extends StatelessWidget {
  final List<Widget> fields;

  const _FieldRow(this.fields);

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: ViewSettings.fieldGap,
      children: [for (final field in fields) Expanded(child: field)],
    );
  }
}

// ---------------------------------------------------------------------------
// First lines of the file with column numbers and roles
// ---------------------------------------------------------------------------

class _SampleTable extends StatelessWidget {
  final List<List<String>> lines;
  final Map<int, String> roles;

  const _SampleTable({required this.lines, required this.roles});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final columnCount = lines.fold(0, (count, cells) => max(count, cells.length));

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: cs.outlineVariant),
        borderRadius: BorderRadius.circular(ViewSettings.fieldRadius),
      ),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Table(
          defaultColumnWidth: const IntrinsicColumnWidth(),
          border: TableBorder(horizontalInside: BorderSide(color: cs.outlineVariant)),
          children: [
            TableRow(
              decoration: BoxDecoration(color: cs.surfaceContainerHigh),
              children: [
                for (var column = 1; column <= columnCount; column++) _HeaderCell(number: column, role: roles[column]),
              ],
            ),
            for (final cells in lines)
              TableRow(
                children: [
                  for (var index = 0; index < columnCount; index++)
                    _SampleCell(index < cells.length ? cells[index].trim() : ''),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  final int number;
  final String? role;

  const _HeaderCell({required this.number, required this.role});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.all(ViewSettings.sampleCellPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$number',
            style: TextStyle(
              fontSize: ViewSettings.tableHeaderFontSize,
              fontWeight: FontWeight.w600,
              color: cs.onSurfaceVariant,
            ),
          ),
          Text(
            role ?? '',
            style: TextStyle(fontSize: ViewSettings.pillFontSize, fontWeight: FontWeight.w600, color: cs.primary),
          ),
        ],
      ),
    );
  }
}

class _SampleCell extends StatelessWidget {
  final String text;

  const _SampleCell(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(ViewSettings.sampleCellPadding),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: ViewSettings.sampleCellMaxWidth),
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: ViewSettings.tableHeaderFontSize),
        ),
      ),
    );
  }
}
