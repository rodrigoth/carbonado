// ---------------------------------------------------------------------------
// Investment entity
// ---------------------------------------------------------------------------

enum RiskLevel { veryLow, low, medium, high, veryHigh }

enum AssetClass {
  crypto(RiskLevel.veryHigh),
  equities(RiskLevel.high),
  realEstate(RiskLevel.medium),
  bonds(RiskLevel.medium),
  fondsEuros(RiskLevel.low),
  cash(RiskLevel.veryLow);

  final RiskLevel risk;

  const AssetClass(this.risk);
}

class Investment {
  static const int nameMaxLength = 60;

  final String id;
  final String accountId;
  final String name;
  final AssetClass assetClass;
  final String? isin;
  final bool deleted;

  const Investment({
    required this.id,
    required this.accountId,
    required this.name,
    required this.assetClass,
    this.isin,
    this.deleted = false,
  });

  @override
  bool operator ==(Object other) => other is Investment && other.id == id;

  @override
  int get hashCode => id.hashCode;

  Map<String, dynamic> toJson() => {
    'id': id,
    'account_id': accountId,
    'name': name,
    'asset_class': assetClass.name,
    'isin': isin,
    'deleted': deleted ? 1 : 0,
  };

  factory Investment.fromJson(Map<String, dynamic> json) => Investment(
    id: json['id'] as String,
    accountId: json['account_id'] as String,
    name: json['name'] as String,
    assetClass: AssetClass.values.byName(json['asset_class'] as String),
    isin: json['isin'] as String?,
    deleted: ((json['deleted'] as num?)?.toInt() ?? 0) == 1,
  );
}
