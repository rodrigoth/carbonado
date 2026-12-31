import 'package:carbonado_domain/api/op_helpers.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/dto/asset_class.dart';
import 'package:carbonado_domain/dto/asset_split.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/util/money.dart';
import 'package:carbonado_platform/logger/log_service.dart';

// ---------------------------------------------------------------------------
// Asset classes and amounts typed by the user, such as "stocks:9500.00"
// ---------------------------------------------------------------------------

class AssetSplitParser {
  static const String _amountSeparator = ':';

  final LogService _log;

  const AssetSplitParser(this._log);

  static String entryOf(AssetClass assetClass, int cents) =>
      '${assetClass.code}$_amountSeparator${Money.format(cents)}';

  OpResult<AssetSplit> parseClasses(List<String> entries) {
    if (entries.isEmpty) {
      return const OpResult.okData(AssetSplit.unclassified);
    }
    if (entries case [final entry] when !entry.contains(_amountSeparator)) {
      final assetClass = AssetClass.fromCode(entry.trim());
      return assetClass == null ? _unknownClass(entry) : OpResult.okData(AssetSplit.single(assetClass));
    }
    return parseAmounts(entries);
  }

  OpResult<AssetSplit> parseAmounts(List<String> entries) {
    final amounts = <AssetAmount>[];
    for (final entry in entries) {
      final [code, ...rest] = entry.split(_amountSeparator);
      final assetClass = AssetClass.fromCode(code.trim());
      if (assetClass == null) {
        return _unknownClass(code);
      }
      if (amounts.any((amount) => amount.assetClass == assetClass)) {
        return _invalid(AssetStrings.duplicateClass(assetClass), 'Asset split rejected: duplicate class "$code"');
      }
      final text = rest.join(_amountSeparator).trim();
      final cents = Money.parseToCents(text);
      if (cents == null) {
        return _invalid(MoneyStrings.invalidAmount(text), 'Asset split rejected: bad amount in "$entry"');
      }
      if (cents < 0) {
        return _invalid(AssetStrings.amountNegative, 'Asset split rejected: negative amount in "$entry"');
      }
      amounts.add(AssetAmount(assetClass: assetClass, cents: cents));
    }
    final split = AssetSplit(amounts);
    if (split.totalCents == 0) {
      return _invalid(AssetStrings.totalZero, 'Asset split rejected: total is zero');
    }
    return OpResult.okData(split);
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  OpResult<AssetSplit> _unknownClass(String code) =>
      _invalid(AssetStrings.unknownClass(code, AssetClass.codes), 'Asset split rejected: unknown class "$code"');

  OpResult<AssetSplit> _invalid(String message, String detail) =>
      failWithLog(_log, code: OpErrorCode.invalidValue, message: message, detail: detail);
}
