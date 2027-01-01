import 'dart:typed_data';

import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/api/account_service.dart';
import 'package:carbonado_domain/api/category_service.dart';
import 'package:carbonado_domain/api/import_service.dart';
import 'package:carbonado_domain/api/transaction_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/dto/import_mapping.dart';
import 'package:carbonado_domain/dto/import_preview.dart';
import 'package:carbonado_domain/dto/import_profile.dart';
import 'package:carbonado_domain/dto/staged_transaction.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/entities/category.dart';
import 'package:carbonado_domain/entities/transaction.dart';
import 'package:carbonado_ui/controller/page_nav_controller.dart';

class ImportController extends ChangeNotifier {
  static const int linkCandidateLimit = 50;

  ImportController({required this.pageId, required this.pageNavController});

  // ---------------------------------------------------------------------------
  // Dependencies
  // ---------------------------------------------------------------------------

  final String pageId;
  final PageNavController pageNavController;
  final AccountService _accountService = GetIt.instance<AccountService>();
  final CategoryService _categoryService = GetIt.instance<CategoryService>();
  final ImportService _importService = GetIt.instance<ImportService>();
  final TransactionService _transactionService = GetIt.instance<TransactionService>();

  // ---------------------------------------------------------------------------
  // State
  // ---------------------------------------------------------------------------

  List<Account> _accounts = const [];
  List<Category> _categories = const [];
  List<StagedLine> _lines = const [];
  ImportProfile? _profile;
  Uint8List? _lastFile;
  String? _selectedAccountId;
  bool _disposed = false;

  // ---------------------------------------------------------------------------
  // Basic getters
  // ---------------------------------------------------------------------------

  List<Account> get onBudgetAccounts => [
    for (final account in _accounts)
      if (account.onBudget && !account.archived) account,
  ];

  Account? get selectedAccount => _accountById(_selectedAccountId);

  ImportProfile? get profile => _profile;

  Uint8List? get lastFile => _lastFile;

  List<StagedLine> get lines => _lines;

  int get duplicateCount => _lines.where((line) => line.match != null).length;

  bool get suggestionsEnabled => _importService.suggestionsEnabled;

  int get suggestedCount => _lines.where((line) => line.canPostSuggested).length;

  Category? suggestedCategory(StagedLine line) {
    for (final category in _categories) {
      if (category.id == line.suggestion?.categoryId) return category;
    }

    return null;
  }

  Account? suggestedTransfer(StagedLine line) => _accountById(line.suggestion?.transferAccountId);

  List<Category> get categoriesByType => [
    for (final category in _categories)
      if (!category.archived) category,
  ]..sort(Category.compareByTypeThenName);

  List<Account> get transferChoices => [
    for (final account in _accounts)
      if (account.id != _selectedAccountId && !account.archived) account,
  ];

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  void init() {
    reload();
    pageNavController.pageId.addListener(_onPageShow);
  }

  @override
  void dispose() {
    _disposed = true;
    pageNavController.pageId.removeListener(_onPageShow);
    super.dispose();
  }

  void reload() {
    if (_disposed) return;

    _accounts = _accountService.list()..sort((a, b) => _compareNames(a.name, b.name));
    _categories = _categoryService.listUserCategories()..sort((a, b) => _compareNames(a.name, b.name));
    final choices = onBudgetAccounts;
    if (!choices.contains(selectedAccount)) {
      _selectedAccountId = choices.isEmpty ? null : choices.first.id;
    }
    final accountId = _selectedAccountId;
    _profile = accountId == null ? null : _importService.profile(accountId);
    _lines = accountId == null ? const [] : _importService.list(accountId: accountId);
    notifyListeners();
  }

  void _onPageShow() {
    if (pageNavController.pageId.value != pageId) return;

    WidgetsBinding.instance.addPostFrameCallback((_) => reload());
  }

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------

  void selectAccount(Account account) {
    _selectedAccountId = account.id;
    _lastFile = null;
    reload();
  }

  void useFile(Uint8List bytes) {
    _lastFile = bytes;
  }

  ImportMapping detectMapping(Uint8List bytes, {String? delimiter, int? dateColumn, int? amountColumn}) =>
      _importService.detectMapping(bytes, delimiter: delimiter, dateColumn: dateColumn, amountColumn: amountColumn);

  OpResult<ImportPreview> previewWith(ImportProfile profile, Uint8List bytes) =>
      _importService.previewWith(profile, bytes);

  OpResult<List<ImportSampleLine>> sample(
    Uint8List bytes, {
    required String delimiter,
    required ImportEncoding encoding,
    required int firstLine,
  }) => _importService.sample(bytes, delimiter: delimiter, encoding: encoding.name, firstLine: firstLine);

  OpResult<ImportProfile> saveProfile(
    Account account, {
    required String delimiter,
    required ImportEncoding encoding,
    required int skipLines,
    required int dateColumn,
    required String dateFormat,
    required int? amountColumn,
    required int? moneyOutColumn,
    required int? moneyInColumn,
    required String decimalSeparator,
    required bool invertSign,
    required List<int> payeeColumns,
    required List<int> notesColumns,
  }) => _reloadAfter(
    _importService.saveProfile(
      accountId: account.id,
      delimiter: delimiter,
      encoding: encoding.name,
      skipLines: skipLines,
      dateColumn: dateColumn,
      dateFormat: dateFormat,
      amountColumn: amountColumn,
      moneyOutColumn: moneyOutColumn,
      moneyInColumn: moneyInColumn,
      decimalSeparator: decimalSeparator,
      invertSign: invertSign,
      payeeColumns: payeeColumns,
      notesColumns: notesColumns,
    ),
  );

  OpResult<ImportStageResult> stage(Account account, Uint8List bytes) =>
      _reloadAfter(_importService.stage(account.id, bytes));

  String defaultBudgetMonth(StagedLine line) =>
      BudgetMonth.forDate(line.row.dateMs, closingDay: _accountById(line.row.accountId)?.closingDay).toString();

  OpResult<Transaction> post(
    StagedLine line, {
    required Category? category,
    required Account? transfer,
    required String notes,
    required String budgetMonth,
  }) => _reloadAfter(
    _importService.post(
      line.row.id,
      categoryId: category?.id,
      transferAccountId: transfer?.id,
      notes: notes,
      budgetMonth: budgetMonth.isEmpty ? null : budgetMonth,
    ),
  );

  OpResult<int> postSuggested() {
    final result = _importService.postSuggested(accountId: _selectedAccountId);
    reload();

    return result;
  }

  List<Transaction> linkCandidates(StagedLine line) {
    final candidates = [
      for (final transaction in _transactionService.listByAccount(line.row.accountId))
        if (!transaction.isSystem) transaction,
    ];
    int distance(Transaction transaction) => (transaction.dateOccurred - line.row.dateMs).abs();
    int rank(Transaction transaction) => transaction.id == line.match?.id ? 0 : 1;
    candidates.sort((a, b) {
      final byRank = rank(a).compareTo(rank(b));
      return byRank != 0 ? byRank : distance(a).compareTo(distance(b));
    });
    return candidates.take(linkCandidateLimit).toList();
  }

  String linkTitle(Transaction transaction) {
    if (transaction.payee.isNotEmpty) return transaction.payee;

    for (final category in _categories) {
      if (category.id == transaction.categoryId) return category.name;
    }

    return '';
  }

  OpResult<Transaction> link(StagedLine line, Transaction transaction) =>
      _reloadAfter(_importService.link(line.row.id, transactionId: transaction.id));

  OpResult<void> discard(StagedLine line) => _reloadAfter(_importService.discard(line.row.id));

  OpResult<int> discardAll() => _reloadAfter(_importService.discardAll(accountId: _selectedAccountId));

  OpResult<int> discardDuplicates() => _reloadAfter(_importService.discardDuplicates(accountId: _selectedAccountId));

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  Account? _accountById(String? id) {
    for (final account in _accounts) {
      if (account.id == id) return account;
    }

    return null;
  }

  int _compareNames(String a, String b) => a.toLowerCase().compareTo(b.toLowerCase());

  OpResult<T> _reloadAfter<T>(OpResult<T> result) {
    if (result.ok) reload();

    return result;
  }
}
