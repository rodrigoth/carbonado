// ---------------------------------------------------------------------------
// Table names
// ---------------------------------------------------------------------------

class Tables {
  static const String accounts = 'accounts';
  static const String categories = 'categories';
  static const String categoryPeriods = 'category_periods';
  static const String transactions = 'transactions';
  static const String localMeta = 'local_meta';
  static const String blocks = 'blocks';
  static const String importProfiles = 'import_profiles';
  static const String stagedTransactions = 'staged_transactions';
  static const String budgetSettings = 'budget_settings';

  static const List<String> synced = [accounts, importProfiles, categories, categoryPeriods, transactions, budgetSettings];
}

// ---------------------------------------------------------------------------
// Schema version 1
// ---------------------------------------------------------------------------

final List<String> schemaV1 = [
  '''
  CREATE TABLE ${Tables.accounts} (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    on_budget INTEGER NOT NULL,
    initial_balance_cents INTEGER NOT NULL,
    start_date INTEGER NOT NULL,
    closing_day INTEGER,
    deleted INTEGER NOT NULL,
    reconciled_through INTEGER,
    icon_code INTEGER NOT NULL,
    color_value INTEGER NOT NULL,
    note TEXT NOT NULL
  )
  ''',
  '''
  CREATE TABLE ${Tables.categories} (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    icon_code INTEGER NOT NULL,
    color_value INTEGER NOT NULL,
    note TEXT NOT NULL,
    is_recurrent INTEGER NOT NULL,
    is_system INTEGER NOT NULL,
    type INTEGER NOT NULL,
    deleted INTEGER NOT NULL
  )
  ''',
  '''
  CREATE TABLE ${Tables.categoryPeriods} (
    id TEXT PRIMARY KEY,
    category_id TEXT NOT NULL,
    month INTEGER NOT NULL,
    year INTEGER NOT NULL,
    planned_cents INTEGER NOT NULL,
    deleted INTEGER NOT NULL
  )
  ''',
  '''
  CREATE TABLE ${Tables.transactions} (
    id TEXT PRIMARY KEY,
    account_id TEXT NOT NULL,
    transfer_account_id TEXT,
    transfer_transaction_id TEXT,
    category_id TEXT,
    payee TEXT NOT NULL,
    amount_cents INTEGER NOT NULL,
    notes TEXT NOT NULL,
    date_occurred INTEGER NOT NULL,
    budget_month INTEGER NOT NULL,
    budget_year INTEGER NOT NULL,
    is_system INTEGER NOT NULL,
    is_reconciled INTEGER NOT NULL,
    import_fingerprint TEXT,
    deleted INTEGER NOT NULL
  )
  ''',
  'CREATE INDEX idx_transactions_account_date ON ${Tables.transactions} (account_id, date_occurred)',
  'CREATE INDEX idx_transactions_budget_month ON ${Tables.transactions} (budget_year, budget_month)',
  'CREATE INDEX idx_transactions_import_fingerprint ON ${Tables.transactions} (import_fingerprint)',
  'CREATE INDEX idx_category_periods_month ON ${Tables.categoryPeriods} (year, month)',
  '''
  CREATE TABLE ${Tables.localMeta} (
    key TEXT PRIMARY KEY,
    value TEXT NOT NULL
  )
  ''',
  '''
  CREATE TABLE ${Tables.blocks} (
    device_id TEXT NOT NULL,
    idx INTEGER NOT NULL,
    hash TEXT NOT NULL UNIQUE,
    parent TEXT,
    ts INTEGER NOT NULL,
    author TEXT NOT NULL,
    uploaded INTEGER NOT NULL,
    content TEXT NOT NULL,
    PRIMARY KEY (device_id, idx)
  )
  ''',
  'CREATE INDEX idx_blocks_ts ON ${Tables.blocks} (ts)',
  '''
  CREATE TABLE ${Tables.importProfiles} (
    id TEXT PRIMARY KEY,
    delimiter TEXT NOT NULL,
    encoding TEXT NOT NULL,
    skip_lines INTEGER NOT NULL,
    date_column INTEGER NOT NULL,
    date_format TEXT NOT NULL,
    amount_column INTEGER NOT NULL,
    decimal_separator TEXT NOT NULL,
    invert_sign INTEGER NOT NULL,
    payee_columns TEXT NOT NULL,
    notes_columns TEXT NOT NULL,
    deleted INTEGER NOT NULL
  )
  ''',
  '''
  CREATE TABLE ${Tables.stagedTransactions} (
    id TEXT PRIMARY KEY,
    account_id TEXT NOT NULL,
    fingerprint TEXT NOT NULL,
    line_index INTEGER NOT NULL,
    date_occurred INTEGER NOT NULL,
    payee TEXT NOT NULL,
    amount_cents INTEGER NOT NULL,
    notes TEXT NOT NULL
  )
  ''',
  'CREATE INDEX idx_staged_transactions_account ON ${Tables.stagedTransactions} (account_id)',
  'CREATE INDEX idx_staged_transactions_fingerprint ON ${Tables.stagedTransactions} (fingerprint)',
  '''
  CREATE TABLE ${Tables.budgetSettings} (
    id TEXT PRIMARY KEY,
    value TEXT NOT NULL,
    deleted INTEGER NOT NULL
  )
  ''',
];

// ---------------------------------------------------------------------------
// Schema version 2
// ---------------------------------------------------------------------------

final List<String> schemaV2 = ['ALTER TABLE ${Tables.accounts} ADD COLUMN show_in_budget INTEGER NOT NULL DEFAULT 1'];

// ---------------------------------------------------------------------------
// Schema version 3
// ---------------------------------------------------------------------------

final List<String> schemaV3 = ['ALTER TABLE ${Tables.categories} ADD COLUMN archived INTEGER NOT NULL DEFAULT 0'];

// ---------------------------------------------------------------------------
// Schema version 4
// ---------------------------------------------------------------------------

final List<String> schemaV4 = ["ALTER TABLE ${Tables.accounts} ADD COLUMN asset_split TEXT NOT NULL DEFAULT ''"];

// ---------------------------------------------------------------------------
// Schema version 5
// ---------------------------------------------------------------------------

const String _importProfilesV1 = 'import_profiles_v1';
const String _importProfileColumnsV1 =
    'id, delimiter, encoding, skip_lines, date_column, date_format, amount_column, decimal_separator, invert_sign, '
    'payee_columns, notes_columns, deleted';

final List<String> schemaV5 = [
  'ALTER TABLE ${Tables.importProfiles} RENAME TO $_importProfilesV1',
  '''
  CREATE TABLE ${Tables.importProfiles} (
    id TEXT PRIMARY KEY,
    delimiter TEXT NOT NULL,
    encoding TEXT NOT NULL,
    skip_lines INTEGER NOT NULL,
    date_column INTEGER NOT NULL,
    date_format TEXT NOT NULL,
    amount_column INTEGER,
    money_out_column INTEGER,
    money_in_column INTEGER,
    decimal_separator TEXT NOT NULL,
    invert_sign INTEGER NOT NULL,
    payee_columns TEXT NOT NULL,
    notes_columns TEXT NOT NULL,
    deleted INTEGER NOT NULL
  )
  ''',
  'INSERT INTO ${Tables.importProfiles} ($_importProfileColumnsV1) '
      'SELECT $_importProfileColumnsV1 FROM $_importProfilesV1',
  'DROP TABLE $_importProfilesV1',
];

// ---------------------------------------------------------------------------
// Schema version 6
// ---------------------------------------------------------------------------

final List<String> schemaV6 = ['ALTER TABLE ${Tables.accounts} ADD COLUMN archived INTEGER NOT NULL DEFAULT 0'];
