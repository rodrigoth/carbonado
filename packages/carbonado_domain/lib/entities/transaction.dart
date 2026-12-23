// ---------------------------------------------------------------------------
// Transaction entity
// ---------------------------------------------------------------------------

class Transaction {
  static const String _investmentIdField = 'investment_id';

  final String id;
  final String accountId;
  final String? transferAccountId;
  final String? transferTransactionId;
  final String? categoryId;
  final String payee;
  final int amountCents;
  final String notes;
  final int dateOccurred;
  final int budgetMonth;
  final int budgetYear;
  final bool isSystem;
  final bool isReconciled;
  final String? importFingerprint;
  final String? investmentId;
  final bool deleted;

  const Transaction({
    required this.id,
    required this.accountId,
    this.transferAccountId,
    this.transferTransactionId,
    this.categoryId,
    this.payee = '',
    required this.amountCents,
    this.notes = '',
    required this.dateOccurred,
    required this.budgetMonth,
    required this.budgetYear,
    this.isSystem = false,
    this.isReconciled = false,
    this.importFingerprint,
    this.investmentId,
    this.deleted = false,
  });

  bool get isTransfer => transferAccountId != null;

  @override
  bool operator ==(Object other) => other is Transaction && other.id == id;

  @override
  int get hashCode => id.hashCode;

  Map<String, dynamic> toJson() => {
    'id': id,
    'account_id': accountId,
    'transfer_account_id': transferAccountId,
    'transfer_transaction_id': transferTransactionId,
    'category_id': categoryId,
    'payee': payee,
    'amount_cents': amountCents,
    'notes': notes,
    'date_occurred': dateOccurred,
    'budget_month': budgetMonth,
    'budget_year': budgetYear,
    'is_system': isSystem ? 1 : 0,
    'is_reconciled': isReconciled ? 1 : 0,
    'import_fingerprint': importFingerprint,
    _investmentIdField: investmentId,
    'deleted': deleted ? 1 : 0,
  };

  factory Transaction.fromJson(Map<String, dynamic> json) => Transaction(
    id: json['id'] as String,
    accountId: json['account_id'] as String,
    transferAccountId: json['transfer_account_id'] as String?,
    transferTransactionId: json['transfer_transaction_id'] as String?,
    categoryId: json['category_id'] as String?,
    payee: json['payee'] as String? ?? '',
    amountCents: (json['amount_cents'] as num).toInt(),
    notes: json['notes'] as String? ?? '',
    dateOccurred: (json['date_occurred'] as num).toInt(),
    budgetMonth: (json['budget_month'] as num).toInt(),
    budgetYear: (json['budget_year'] as num).toInt(),
    isSystem: ((json['is_system'] as num?)?.toInt() ?? 0) == 1,
    isReconciled: ((json['is_reconciled'] as num?)?.toInt() ?? 0) == 1,
    importFingerprint: json['import_fingerprint'] as String?,
    investmentId: json[_investmentIdField] as String?,
    deleted: ((json['deleted'] as num?)?.toInt() ?? 0) == 1,
  );

  Transaction linkedTo(String? investmentId) => Transaction.fromJson({...toJson(), _investmentIdField: investmentId});

  Transaction copyWith({
    String? id,
    String? accountId,
    String? transferAccountId,
    String? transferTransactionId,
    String? categoryId,
    String? payee,
    int? amountCents,
    String? notes,
    int? dateOccurred,
    int? budgetMonth,
    int? budgetYear,
    bool? isSystem,
    bool? isReconciled,
    String? importFingerprint,
    String? investmentId,
    bool? deleted,
  }) => Transaction(
    id: id ?? this.id,
    accountId: accountId ?? this.accountId,
    transferAccountId: transferAccountId ?? this.transferAccountId,
    transferTransactionId: transferTransactionId ?? this.transferTransactionId,
    categoryId: categoryId ?? this.categoryId,
    payee: payee ?? this.payee,
    amountCents: amountCents ?? this.amountCents,
    notes: notes ?? this.notes,
    dateOccurred: dateOccurred ?? this.dateOccurred,
    budgetMonth: budgetMonth ?? this.budgetMonth,
    budgetYear: budgetYear ?? this.budgetYear,
    isSystem: isSystem ?? this.isSystem,
    isReconciled: isReconciled ?? this.isReconciled,
    importFingerprint: importFingerprint ?? this.importFingerprint,
    investmentId: investmentId ?? this.investmentId,
    deleted: deleted ?? this.deleted,
  );
}
