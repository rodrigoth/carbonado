// ---------------------------------------------------------------------------
// Account entity
// ---------------------------------------------------------------------------

enum AccountType { pea, peaPme, cto, assuranceVie, livret, scpi, other }

class Account {
  static const int defaultIconCode = 0;
  static const int defaultColorValue = 0xFF1E88E5;
  static const int nameMaxLength = 30;
  static const int noteMaxLength = 30;
  static const int detailMaxLength = 30;

  final String id;
  final String name;
  final int iconCode;
  final int colorValue;
  final String note;
  final bool onBudget;
  final bool showInBudget;
  final int initialBalanceCents;
  final int startDate;
  final int? closingDay;
  final int? reconciledThrough;
  final AccountType? accountType;
  final int? openingDate;
  final int? priorDepositsCents;
  final String? institution;
  final String? owner;
  final bool deleted;

  const Account({
    required this.id,
    required this.name,
    this.iconCode = defaultIconCode,
    this.colorValue = defaultColorValue,
    this.note = '',
    this.onBudget = true,
    this.showInBudget = true,
    this.initialBalanceCents = 0,
    required this.startDate,
    this.closingDay,
    this.reconciledThrough,
    this.accountType,
    this.openingDate,
    this.priorDepositsCents,
    this.institution,
    this.owner,
    this.deleted = false,
  });

  @override
  bool operator ==(Object other) => other is Account && other.id == id;

  @override
  int get hashCode => id.hashCode;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'icon_code': iconCode,
    'color_value': colorValue,
    'note': note,
    'on_budget': onBudget ? 1 : 0,
    'show_in_budget': showInBudget ? 1 : 0,
    'initial_balance_cents': initialBalanceCents,
    'start_date': startDate,
    'closing_day': closingDay,
    'reconciled_through': reconciledThrough,
    'account_type': accountType?.name,
    'opening_date': openingDate,
    'prior_deposits_cents': priorDepositsCents,
    'institution': institution,
    'owner': owner,
    'deleted': deleted ? 1 : 0,
  };

  factory Account.fromJson(Map<String, dynamic> json) => Account(
    id: json['id'] as String,
    name: json['name'] as String,
    iconCode: (json['icon_code'] as num?)?.toInt() ?? defaultIconCode,
    colorValue: (json['color_value'] as num?)?.toInt() ?? defaultColorValue,
    note: json['note'] as String? ?? '',
    onBudget: ((json['on_budget'] as num?)?.toInt() ?? 1) == 1,
    showInBudget: ((json['show_in_budget'] as num?)?.toInt() ?? 1) == 1,
    initialBalanceCents: (json['initial_balance_cents'] as num?)?.toInt() ?? 0,
    startDate: (json['start_date'] as num).toInt(),
    closingDay: (json['closing_day'] as num?)?.toInt(),
    reconciledThrough: (json['reconciled_through'] as num?)?.toInt(),
    accountType: AccountType.values.asNameMap()[json['account_type']],
    openingDate: (json['opening_date'] as num?)?.toInt(),
    priorDepositsCents: (json['prior_deposits_cents'] as num?)?.toInt(),
    institution: json['institution'] as String?,
    owner: json['owner'] as String?,
    deleted: ((json['deleted'] as num?)?.toInt() ?? 0) == 1,
  );

  Account copyWith({
    String? id,
    String? name,
    int? iconCode,
    int? colorValue,
    String? note,
    bool? onBudget,
    bool? showInBudget,
    int? initialBalanceCents,
    int? startDate,
    int? closingDay,
    int? reconciledThrough,
    AccountType? accountType,
    int? openingDate,
    int? priorDepositsCents,
    String? institution,
    String? owner,
    bool? deleted,
  }) => Account(
    id: id ?? this.id,
    name: name ?? this.name,
    iconCode: iconCode ?? this.iconCode,
    colorValue: colorValue ?? this.colorValue,
    note: note ?? this.note,
    onBudget: onBudget ?? this.onBudget,
    showInBudget: showInBudget ?? this.showInBudget,
    initialBalanceCents: initialBalanceCents ?? this.initialBalanceCents,
    startDate: startDate ?? this.startDate,
    closingDay: closingDay ?? this.closingDay,
    reconciledThrough: reconciledThrough ?? this.reconciledThrough,
    accountType: accountType ?? this.accountType,
    openingDate: openingDate ?? this.openingDate,
    priorDepositsCents: priorDepositsCents ?? this.priorDepositsCents,
    institution: institution ?? this.institution,
    owner: owner ?? this.owner,
    deleted: deleted ?? this.deleted,
  );
}
