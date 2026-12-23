import 'package:carbonado_domain/api/op_helpers.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/core/change_source.dart';
import 'package:carbonado_domain/database/schema.dart';
import 'package:carbonado_domain/dto/change_entry.dart';
import 'package:carbonado_domain/dto/history_line.dart';
import 'package:carbonado_domain/dto/investment/allocation_target.dart';
import 'package:carbonado_domain/entities/category.dart';
import 'package:carbonado_domain/entities/investment.dart';
import 'package:carbonado_domain/repository/budget_setting_repository.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/util/day_date.dart';
import 'package:carbonado_domain/util/money.dart';
import 'package:carbonado_platform/logger/log_service.dart';

// ---------------------------------------------------------------------------
// History service
// ---------------------------------------------------------------------------

class HistoryService {
  static const int defaultLimit = 50;
  static const int limitMin = 1;
  static const String _centsSuffix = '_cents';
  static const Set<String> _dateColumns = {'date_occurred', 'start_date', 'reconciled_through', 'opening_date'};
  static const Set<String> _idColumns = {_accountColumn, _transferAccountColumn, _categoryColumn, _investmentColumn};
  static const Set<String> _flagColumns = {
    'on_budget',
    'show_in_budget',
    'is_recurrent',
    'is_reconciled',
    'is_system',
    'invert_sign',
    'deleted',
  };
  static const Set<String> _hidden = {
    _deletedColumn,
    'is_system',
    'budget_month',
    'budget_year',
    'transfer_transaction_id',
    'import_fingerprint',
    'month',
    'year',
  };
  static const Set<String> _hiddenOnCreate = {'name', 'payee', 'date_occurred', 'icon_code', 'color_value', 'is_reconciled'};
  static const Set<String> _withoutValues = {'icon_code', 'color_value'};
  static const String _accountColumn = 'account_id';
  static const String _transferAccountColumn = 'transfer_account_id';
  static const String _categoryColumn = 'category_id';
  static const String _investmentColumn = 'investment_id';
  static const String _assetClassColumn = 'asset_class';
  static const String _accountTypeColumn = 'account_type';
  static const String _deletedColumn = 'deleted';
  static const String _categoryTypeColumn = 'type';
  static const String _flagTrue = '1';
  static const String _detailSeparator = ' · ';
  static const String _listSeparator = ', ';
  static const String _wordSeparator = '_';
  static const String _labelSpace = ' ';
  static const String _monthSeparator = '-';
  static const int _shortIdLength = 8;
  static const int _timeWidth = 2;

  final LocalStore _store;
  final LogService _log;

  HistoryService(this._store, this._log);

  static List<String> get sources => [for (final source in ChangeSource.values) source.name];

  static List<String> get tables => Tables.synced;

  OpResult<List<HistoryLine>> list({String? source, String? table, int limit = defaultLimit}) {
    final changeSource = source == null ? null : ChangeSource.values.asNameMap()[source.trim()];
    if (source != null && changeSource == null) {
      return _invalid(HistoryStrings.unknownSource(source, sources), 'History rejected: unknown source "$source"');
    }
    if (table != null && !tables.contains(table.trim())) {
      return _invalid(HistoryStrings.unknownTable(table, tables), 'History rejected: unknown table "$table"');
    }
    if (limit < limitMin) {
      return _invalid(HistoryStrings.limitInvalid(limitMin), 'History rejected: limit $limit');
    }
    return OpResult.okData(_lines(_store.history.query(source: changeSource, table: table?.trim(), limit: limit)));
  }

  OpResult<List<HistoryLine>> item(String id) {
    return resolveIdPrefix(
      _log,
      id: id,
      startingWith: _store.history.rowIdsStartingWith,
      idOf: (rowId) => rowId,
      notFoundMessage: HistoryStrings.itemNotFound(id),
      ambiguousMessage: HistoryStrings.itemAmbiguous(id),
      subject: 'History item',
      action: (rowId) => OpResult.okData(_lines(_store.history.query(rowId: rowId))),
    );
  }

  // ---------------------------------------------------------------------------
  // Readable lines
  // ---------------------------------------------------------------------------

  List<HistoryLine> _lines(List<ChangeEntry> entries) {
    final result = <HistoryLine>[];
    var index = 0;
    while (index < entries.length) {
      final first = entries[index];
      final save = entries.skip(index).takeWhile((other) => _sameSave(first, other)).toList();
      result.add(_line(save));
      index += save.length;
    }
    return result;
  }

  static String displayValue(String column, String? value, {Map<String, String> names = const {}}) {
    if (value == null) {
      return '';
    }
    if (_idColumns.contains(column)) {
      return names[value] ?? value;
    }
    if (_flagColumns.contains(column)) {
      return value == _flagTrue ? HistoryStrings.yes : HistoryStrings.no;
    }
    if (column == _categoryTypeColumn) {
      final type = CategoryType.values[int.parse(value)].name;
      return HistoryStrings.categoryTypes[type] ?? type;
    }
    if (column == BudgetSettingRepository.valueColumn) {
      return _targetText(value) ?? value;
    }
    if (column == _assetClassColumn) {
      return HistoryStrings.assetClasses[value] ?? value;
    }
    if (column == _accountTypeColumn) {
      return HistoryStrings.accountTypes[value] ?? value;
    }
    if (column.endsWith(_centsSuffix)) {
      return Money.formatCurrency(int.parse(value));
    }
    if (_dateColumns.contains(column)) {
      return DayDate.format(int.parse(value));
    }
    return value;
  }

  static String? _targetText(String value) {
    final target = AllocationTarget.tryParse(value);
    return target == null
        ? null
        : [
            for (final assetClass in AssetClass.values)
              if (target.percentOf(assetClass) > 0)
                HistoryStrings.targetPercent(
                  HistoryStrings.assetClasses[assetClass.name]!,
                  target.percentOf(assetClass),
                ),
          ].join(_listSeparator);
  }

  static String shortId(String id) => id.length <= _shortIdLength ? id : id.substring(0, _shortIdLength);

  static int dayOf(int ms) {
    final time = DateTime.fromMillisecondsSinceEpoch(ms);
    return DateTime.utc(time.year, time.month, time.day).millisecondsSinceEpoch;
  }

  static String formatClock(int ms) {
    final time = DateTime.fromMillisecondsSinceEpoch(ms);
    String pad(int value) => value.toString().padLeft(_timeWidth, '0');
    return '${pad(time.hour)}:${pad(time.minute)}';
  }

  static String formatTime(int ms) {
    final time = DateTime.fromMillisecondsSinceEpoch(ms);
    String pad(int value) => value.toString().padLeft(_timeWidth, '0');
    return '${DayDate.format(DateTime.utc(time.year, time.month, time.day).millisecondsSinceEpoch)} '
        '${pad(time.hour)}:${pad(time.minute)}:${pad(time.second)}';
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  HistoryLine _line(List<ChangeEntry> fields) {
    final first = fields.first;
    final item = _itemName(first.table, first.rowId);
    final deleted = fields.where((field) => field.column == _deletedColumn).firstOrNull;
    final sentence = first.isInsert
        ? HistoryStrings.added(item)
        : deleted == null
        ? HistoryStrings.changed(item)
        : deleted.newValue == _flagTrue
        ? HistoryStrings.deleted(item)
        : HistoryStrings.restored(item);
    final details = [
      for (final field in fields)
        if (!_hidden.contains(field.column)) ?(first.isInsert ? _createdDetail(field) : _changedDetail(field)),
    ];
    return HistoryLine(
      changedMs: first.changedMs,
      source: first.source,
      rowId: first.rowId,
      item: item,
      text: details.isEmpty ? sentence : HistoryStrings.withDetails(sentence, details.join(_detailSeparator)),
    );
  }

  String? _createdDetail(ChangeEntry field) {
    final value = _value(field.column, field.newValue);
    if (_hiddenOnCreate.contains(field.column) || value.isEmpty) {
      return null;
    }
    return HistoryStrings.field(_label(field.column), value);
  }

  String _changedDetail(ChangeEntry field) {
    if (_withoutValues.contains(field.column)) {
      return _label(field.column);
    }
    String shown(String? value) {
      final text = _value(field.column, value);
      return text.isEmpty ? HistoryStrings.empty : text;
    }

    return HistoryStrings.fieldChange(_label(field.column), shown(field.oldValue), shown(field.newValue));
  }

  String _value(String column, String? value) {
    final name = value == null
        ? null
        : switch (column) {
            _categoryColumn => _store.categories.getById(value)?.name,
            _accountColumn || _transferAccountColumn => _store.accounts.getById(value)?.name,
            _investmentColumn => _store.investments.getById(value)?.name,
            _ => null,
          };
    return name ?? displayValue(column, value);
  }

  String _itemName(String table, String rowId) => switch (table) {
    Tables.accounts => _named(_store.accounts.getById(rowId)?.name, HistoryStrings.account),
    Tables.categories => _named(_store.categories.getById(rowId)?.name, HistoryStrings.category),
    Tables.importProfiles => _named(_store.accounts.getById(rowId)?.name, HistoryStrings.importProfile),
    Tables.categoryPeriods => _planName(rowId),
    Tables.budgetSettings => HistoryStrings.setting(HistoryStrings.settingNames[rowId] ?? rowId),
    Tables.investments => _named(_store.investments.getById(rowId)?.name, HistoryStrings.investment),
    Tables.investmentAmounts => _investmentAmountName(rowId),
    _ => _transactionName(rowId),
  };

  String _planName(String rowId) {
    final period = _store.categoryPeriods.getById(rowId);
    if (period == null) {
      return HistoryStrings.unknownItem;
    }
    final line =
        _store.categories.getById(period.categoryId)?.name ??
        _store.accounts.getById(period.categoryId)?.name ??
        HistoryStrings.unknownItem;
    return HistoryStrings.plan(line, _monthName(period.year, period.month));
  }

  String _investmentAmountName(String rowId) {
    final amount = _store.investmentAmounts.getById(rowId);
    if (amount == null) {
      return HistoryStrings.unknownItem;
    }
    final investment = _store.investments.getById(amount.investmentId)?.name ?? HistoryStrings.unknownItem;
    return HistoryStrings.investmentAmount(investment, _monthName(amount.year, amount.month));
  }

  static String _monthName(int year, int month) => '$year$_monthSeparator${month.toString().padLeft(_timeWidth, '0')}';

  String _transactionName(String rowId) {
    final transaction = _store.transactions.getById(rowId);
    if (transaction == null) {
      return HistoryStrings.unknownItem;
    }
    final date = DayDate.format(transaction.dateOccurred);
    return transaction.payee.isEmpty
        ? HistoryStrings.transactionOn(date)
        : HistoryStrings.transactionOf(transaction.payee, date);
  }

  static String _named(String? name, String Function(String name) phrase) =>
      name == null ? HistoryStrings.unknownItem : phrase(name);

  static bool _sameSave(ChangeEntry first, ChangeEntry other) =>
      other.deviceId == first.deviceId &&
      other.blockIndex == first.blockIndex &&
      other.table == first.table &&
      other.rowId == first.rowId;

  static String _label(String column) =>
      HistoryStrings.fieldLabels[column] ?? column.replaceAll(_wordSeparator, _labelSpace);

  OpResult<T> _invalid<T>(String message, String detail) =>
      failWithLog(_log, code: OpErrorCode.invalidValue, message: message, detail: detail);
}
