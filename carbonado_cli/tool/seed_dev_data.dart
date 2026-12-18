import 'dart:io';
import 'dart:math';

import 'package:carbonado_domain/api/account_service.dart';
import 'package:carbonado_domain/api/category_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/api/plan_service.dart';
import 'package:carbonado_domain/api/transaction_service.dart';
import 'package:carbonado_domain/api/vault_service.dart';
import 'package:carbonado_domain/api/webdav_account_service.dart';
import 'package:carbonado_domain/auth/login_service.dart';
import 'package:carbonado_domain/database/app_database.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_platform/logger/log_service_null.dart';

// ---------------------------------------------------------------------------
// Seed settings
// ---------------------------------------------------------------------------

const _usage = 'Usage: dart run tool/seed_dev_data.dart <data-folder>';
const _noPassword = 'No password is set in this folder. Start the app once and create a password.';
const _passwordPrompt = 'Password: ';
const _checking = 'Demo Checking';
const _visa = 'Demo Visa';
const _savings = 'Demo Savings';
const _startDate = '2025-11-01';
const _firstMonth = BudgetMonth(year: 2025, month: 11);
const _visaClosingDay = 23;
const _randomSeed = 42;
const _centsPerUnit = 100;

final DateTime _today = DateTime.now();

class _CategorySeed {
  final String name;
  final String type;
  final bool isRecurrent;
  final int iconCode;
  final int colorValue;
  final String note;
  final int plannedCents;

  const _CategorySeed(
    this.name,
    this.type,
    this.iconCode,
    this.colorValue, {
    this.isRecurrent = false,
    this.note = '',
    this.plannedCents = 0,
  });
}

const _categories = [
  _CategorySeed('Salary', 'income', 0xe6f4, 0xFF43A047, isRecurrent: true, note: 'ACME Corp', plannedCents: 420000),
  _CategorySeed('Freelance', 'income', 0xe67f, 0xFF00897B, note: 'Side projects'),
  _CategorySeed('Gifts received', 'income', 0xe13e, 0xFFD81B60),
  _CategorySeed('Rent', 'expense', 0xf107, 0xFF3949AB, isRecurrent: true, note: 'Apartment', plannedCents: 135000),
  _CategorySeed(
    'Groceries',
    'expense',
    0xf37f,
    0xFFFB8C00,
    isRecurrent: true,
    note: 'Market and bakery',
    plannedCents: 60000,
  ),
  _CategorySeed('Restaurants', 'expense', 0xf316, 0xFFE53935, note: 'Dining out', plannedCents: 15000),
  _CategorySeed('Car', 'expense', 0xefc6, 0xFF546E7A, note: 'Fuel and parking', plannedCents: 18000),
  _CategorySeed(
    'Utilities',
    'expense',
    0xeedd,
    0xFFFFB300,
    isRecurrent: true,
    note: 'Power and water',
    plannedCents: 13000,
  ),
  _CategorySeed('Internet', 'expense', 0xe6e7, 0xFF00ACC1, isRecurrent: true, note: 'Fiber 500', plannedCents: 4990),
  _CategorySeed('Health', 'expense', 0xf17e, 0xFF8E24AA, note: 'Pharmacy and doctor', plannedCents: 8000),
  _CategorySeed('Entertainment', 'expense', 0xf1f5, 0xFFD81B60, plannedCents: 5000),
  _CategorySeed('Travel', 'expense', 0xf085, 0xFF1E88E5, note: 'Holidays'),
  _CategorySeed('Old gym', 'expense', 0xf266, 0xFF6D4C41, note: 'Cancelled'),
  _CategorySeed('Car loan', 'debt', 0xee32, 0xFF546E7A, isRecurrent: true, note: 'Car financing', plannedCents: 25000),
  _CategorySeed('Emergency fund', 'saving', 0xf336, 0xFF43A047, isRecurrent: true, plannedCents: 40000),
  _CategorySeed(
    'Vacation fund',
    'saving',
    0xf085,
    0xFF6D4C41,
    isRecurrent: true,
    note: 'Summer trip',
    plannedCents: 15000,
  ),
];

// ---------------------------------------------------------------------------
// Entry point
// ---------------------------------------------------------------------------

Future<void> main(List<String> args) async {
  if (args.length != 1) {
    stderr.writeln(_usage);
    exit(64);
  }
  const log = NullLogService();
  final vault = VaultService(log, path: '${args.first}${Platform.pathSeparator}${VaultService.folderName}');
  final login = LoginService(
    vault,
    WebDavAccountService(vault, log, path: '${args.first}${Platform.pathSeparator}${WebDavAccountService.fileName}'),
    log,
    databasePath: '${args.first}${Platform.pathSeparator}${AppDatabase.fileName}',
  );
  if (!login.hasPassword) {
    stderr.writeln(_noPassword);
    exit(1);
  }
  final unlocked = await login.loginWithPassword(_readPassword());
  final store = login.store;
  if (store == null) {
    stderr.writeln(unlocked.message);
    exit(1);
  }
  final accounts = AccountService(store, log);
  final categories = CategoryService(store, log);
  final transactions = TransactionService(store, log);
  final plans = PlanService(store, log);

  if (accounts.list().any((account) => account.name == _checking)) {
    stdout.writeln('Demo data already exists in ${args.first}.');
    login.logout();
    return;
  }

  final checking = _ok(accounts.create(name: _checking, startDate: _startDate, initialBalanceCents: 320000)).id;
  final visa = _ok(accounts.create(name: _visa, startDate: _startDate, closingDay: _visaClosingDay)).id;
  final savings = _ok(
    accounts.create(name: _savings, startDate: _startDate, onBudget: false, initialBalanceCents: 500000),
  ).id;

  final current = BudgetMonth(year: _today.year, month: _today.month);
  final ids = <String, String>{};
  for (final seed in _categories) {
    final id = _ok(
      categories.create(
        name: seed.name,
        type: seed.type,
        isRecurrent: seed.isRecurrent,
        iconCode: seed.iconCode,
        colorValue: seed.colorValue,
        note: seed.note,
      ),
    ).id;
    ids[seed.name] = id;
    for (var month = _firstMonth; seed.plannedCents > 0 && month.sortKey <= current.sortKey; month = month.next()) {
      _ok(plans.setPlanned(categoryId: id, month: month.toString(), amountCents: seed.plannedCents));
    }
  }

  final random = Random(_randomSeed);
  var count = 0;

  void add(String accountId, String category, int cents, BudgetMonth month, int day, String payee) {
    final date = _date(month, day);
    if (date == null) return;
    _ok(
      transactions.create(
        accountId: accountId,
        amountCents: cents,
        date: date,
        categoryId: ids[category],
        payee: payee,
      ),
    );
    count++;
  }

  void addMany(String category, int times, int minUnits, int maxUnits, BudgetMonth month, String payee) {
    for (var index = 0; index < times; index++) {
      final cents = (minUnits + random.nextInt(maxUnits - minUnits)) * _centsPerUnit + random.nextInt(_centsPerUnit);
      add(visa, category, -cents, month, 1 + random.nextInt(28), payee);
    }
  }

  void transfer(String from, String to, int cents, BudgetMonth month, int day, String? category, String payee) {
    final date = _date(month, day);
    if (date == null) return;
    _ok(
      transactions.createTransfer(
        fromAccountId: from,
        toAccountId: to,
        amountCents: cents,
        date: date,
        categoryId: category == null ? null : ids[category],
        payee: payee,
      ),
    );
    count += 2;
  }

  for (var month = _firstMonth; month.sortKey <= current.sortKey; month = month.next()) {
    add(checking, 'Salary', 420000, month, 1, 'ACME Corp');
    add(checking, 'Rent', -135000, month, 3, 'Landlord');
    add(checking, 'Utilities', -(9000 + random.nextInt(5000)), month, 10, 'City Power');
    add(checking, 'Internet', -4990, month, 12, 'FiberNet');
    add(checking, 'Car loan', -25000, month, 15, 'Auto Bank');
    if (random.nextInt(4) == 0) {
      add(checking, 'Freelance', (300 + random.nextInt(600)) * _centsPerUnit, month, 20, 'Client');
    }
    addMany('Groceries', 6 + random.nextInt(4), 25, 110, month, 'Market');
    addMany('Restaurants', 2 + random.nextInt(3), 20, 70, month, 'Bistro');
    addMany('Car', 2 + random.nextInt(2), 40, 80, month, 'Gas station');
    addMany('Health', random.nextInt(3), 15, 120, month, 'Pharmacy');
    addMany('Entertainment', 1 + random.nextInt(2), 10, 40, month, 'Cinema');
    transfer(checking, savings, 40000, month, 5, 'Emergency fund', 'Monthly saving');
    transfer(checking, savings, 15000, month, 5, 'Vacation fund', 'Monthly saving');
    transfer(checking, visa, 90000, month, 25, null, 'Visa payment');
  }
  add(visa, 'Travel', -45000, const BudgetMonth(year: 2026, month: 2), 14, 'Ski weekend');
  add(visa, 'Travel', -180000, const BudgetMonth(year: 2026, month: 7), 8, 'Airline');
  add(checking, 'Gifts received', 20000, const BudgetMonth(year: 2025, month: 12), 24, 'Family');

  login.logout();
  stdout.writeln('Created 3 accounts, ${_categories.length} categories and $count transactions in ${args.first}.');
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

T _ok<T>(OpResult<T> result) {
  final data = result.data;
  if (!result.ok || data == null) {
    throw StateError('Seed failed: ${result.message}');
  }
  return data;
}

String? _date(BudgetMonth month, int day) {
  final date = DateTime(month.year, month.month, day);
  if (!date.isBefore(_today)) return null;
  return '$month-${day.toString().padLeft(2, '0')}';
}

String _readPassword() {
  stdout.write(_passwordPrompt);
  stdin.echoMode = false;
  final password = stdin.readLineSync() ?? '';
  stdin.echoMode = true;
  stdout.writeln();
  return password;
}
