import 'package:carbonado_domain/entities/investment.dart';

// ---------------------------------------------------------------------------
// Target percentage of each asset class
// ---------------------------------------------------------------------------

class AllocationTarget {
  static const int percentTotal = 100;
  static const String _classSeparator = ',';
  static const String _percentSeparator = ':';

  final List<int> _percents;

  const AllocationTarget(this._percents);

  static AllocationTarget? tryParse(String value) {
    final percents = List.filled(AssetClass.values.length, 0);
    for (final part in value.split(_classSeparator)) {
      final fields = part.split(_percentSeparator);
      final assetClass = AssetClass.values.asNameMap()[fields.first];
      if (assetClass == null) {
        return null;
      }
      percents[assetClass.index] = int.parse(fields.last);
    }
    return AllocationTarget(percents);
  }

  int percentOf(AssetClass assetClass) => _percents[assetClass.index];

  @override
  String toString() => [
    for (final assetClass in AssetClass.values) '${assetClass.name}$_percentSeparator${percentOf(assetClass)}',
  ].join(_classSeparator);
}
