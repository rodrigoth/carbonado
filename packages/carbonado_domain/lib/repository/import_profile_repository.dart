import 'package:carbonado_domain/database/schema.dart';
import 'package:carbonado_domain/dto/import_profile.dart';
import 'package:carbonado_domain/repository/synced_repository.dart';

// ---------------------------------------------------------------------------
// Import profile repository
// ---------------------------------------------------------------------------

class ImportProfileRepository extends SyncedRepository<ImportProfile> {
  static const String _listSeparator = ',';
  static const int _flagSet = 1;
  static const int _flagUnset = 0;

  ImportProfileRepository({required super.database, required super.blockWriter})
    : super(table: Tables.importProfiles, fromJson: _fromJson, toJson: _toJson);

  ImportProfile? getByAccount(String accountId) => getById(accountId);

  // ---------------------------------------------------------------------------
  // Row mapping
  // ---------------------------------------------------------------------------

  static Map<String, dynamic> _toJson(ImportProfile profile) => {
    SyncedRepository.idColumn: profile.accountId,
    'delimiter': profile.delimiter,
    'encoding': profile.encoding.name,
    'skip_lines': profile.skipLines,
    'date_column': profile.dateColumn,
    'date_format': profile.dateFormat,
    'amount_column': profile.amountColumn,
    'money_out_column': profile.moneyOutColumn,
    'money_in_column': profile.moneyInColumn,
    'decimal_separator': profile.decimalSeparator,
    'invert_sign': profile.invertSign ? _flagSet : _flagUnset,
    'payee_columns': profile.payeeColumns.join(_listSeparator),
    'notes_columns': profile.notesColumns.join(_listSeparator),
    SyncedRepository.deletedColumn: SyncedRepository.deletedFalse,
  };

  static ImportProfile _fromJson(Map<String, dynamic> json) => ImportProfile(
    accountId: json[SyncedRepository.idColumn] as String,
    delimiter: json['delimiter'] as String,
    encoding: ImportEncoding.values.byName(json['encoding'] as String),
    skipLines: json['skip_lines'] as int,
    dateColumn: json['date_column'] as int,
    dateFormat: json['date_format'] as String,
    amountColumn: json['amount_column'] as int?,
    moneyOutColumn: json['money_out_column'] as int?,
    moneyInColumn: json['money_in_column'] as int?,
    decimalSeparator: json['decimal_separator'] as String,
    invertSign: json['invert_sign'] == _flagSet,
    payeeColumns: _columns(json['payee_columns'] as String),
    notesColumns: _columns(json['notes_columns'] as String),
  );

  static List<int> _columns(String value) =>
      value.isEmpty ? const [] : [for (final item in value.split(_listSeparator)) int.parse(item)];
}
