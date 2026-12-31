// ---------------------------------------------------------------------------
// Asset classes of the investments
// ---------------------------------------------------------------------------

enum AssetClass {
  stocks('stocks'),
  bonds('bonds'),
  realEstate('real-estate'),
  crypto('crypto'),
  guaranteedFunds('guaranteed-funds'),
  savings('savings'),
  cash('cash'),
  other('other');

  final String code;

  const AssetClass(this.code);

  static List<String> get codes => [for (final assetClass in values) assetClass.code];

  static AssetClass? fromCode(String code) => values.where((assetClass) => assetClass.code == code).firstOrNull;
}
