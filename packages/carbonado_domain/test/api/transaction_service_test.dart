import 'package:test/test.dart';
import 'package:carbonado_domain/api/account_service.dart';
import 'package:carbonado_domain/api/category_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/api/transaction_service.dart';
import 'package:carbonado_domain/entities/transaction.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_platform/logger/log_service_null.dart';

// ---------------------------------------------------------------------------
// Transaction service test suite
// ---------------------------------------------------------------------------

void main() {
  const log = NullLogService();
  late LocalStore store;
  late TransactionService service;
  late String checking;
  late String card;
  late String savings;
  late String groceries;
  late String saving;

  setUp(() {
    store = LocalStore.inMemory();
    service = TransactionService(store, log);
    final accounts = AccountService(store, log);
    final categories = CategoryService(store, log);
    checking = accounts.create(name: 'Checking', startDate: '2026-10-01').data!.id;
    card = accounts.create(name: 'Card', startDate: '2026-10-01', closingDay: 23).data!.id;
    savings = accounts.create(name: 'Savings', startDate: '2026-10-01', onBudget: false).data!.id;
    groceries = categories.create(name: 'Groceries', type: 'expense').data!.id;
    saving = categories.create(name: 'Saving', type: 'saving').data!.id;
  });

  tearDown(() => store.close());

  Transaction reconcile(String id) =>
      store.transactions.save(store.transactions.getById(id)!.copyWith(isReconciled: true));

  group('create', () {
    test('stores the date as UTC midnight and derives the budget month', () {
      final tx = service
          .create(accountId: checking, amountCents: -4500, date: '2026-10-30', categoryId: groceries)
          .data!;

      expect(tx.dateOccurred, DateTime.utc(2026, 10, 30).millisecondsSinceEpoch);
      expect([tx.budgetYear, tx.budgetMonth], [2026, 10]);
    });

    test('credit card date after the closing day goes to the next month', () {
      final tx = service.create(accountId: card, amountCents: -4500, date: '2026-10-24', categoryId: groceries).data!;

      expect([tx.budgetYear, tx.budgetMonth], [2026, 11]);
    });

    test('explicit budget month overrides the derived one', () {
      final tx = service
          .create(
            accountId: checking,
            amountCents: 300000,
            date: '2026-10-25',
            categoryId: saving,
            budgetMonth: '2026-11',
          )
          .data!;

      expect([tx.budgetYear, tx.budgetMonth], [2026, 11]);
    });

    test('on-budget account requires a category', () {
      expect(service.create(accountId: checking, amountCents: -100, date: '2026-10-05').code, OpErrorCode.invalidValue);
    });

    test('off-budget account rejects a category', () {
      final result = service.create(accountId: savings, amountCents: 100, date: '2026-10-05', categoryId: groceries);
      expect(result.code, OpErrorCode.invalidValue);
      expect(service.create(accountId: savings, amountCents: 100, date: '2026-10-05').ok, isTrue);
    });

    test('rejects an archived category until it is restored', () {
      final categories = CategoryService(store, log)..archive(saving);
      OpErrorCode? create() =>
          service.create(accountId: checking, amountCents: -100, date: '2026-10-05', categoryId: saving).code;
      OpErrorCode? transfer() => service
          .createTransfer(
            fromAccountId: checking,
            toAccountId: savings,
            amountCents: 100,
            date: '2026-10-05',
            categoryId: saving,
          )
          .code;

      expect([create(), transfer()], [OpErrorCode.notAllowed, OpErrorCode.notAllowed]);
      categories.restore(saving);
      expect([create(), transfer()], [null, null]);
    });

    test('rejects zero amount, bad date, bad month, unknown account and category', () {
      expect(
        service.create(accountId: checking, amountCents: 0, date: '2026-10-05', categoryId: groceries).code,
        OpErrorCode.invalidValue,
      );
      expect(
        service.create(accountId: checking, amountCents: -1, date: '2026-10-99', categoryId: groceries).code,
        OpErrorCode.invalidValue,
      );
      expect(
        service
            .create(
              accountId: checking,
              amountCents: -1,
              date: '2026-10-05',
              categoryId: groceries,
              budgetMonth: '2026-13',
            )
            .code,
        OpErrorCode.invalidValue,
      );
      expect(
        service.create(accountId: 'missing', amountCents: -1, date: '2026-10-05', categoryId: groceries).code,
        OpErrorCode.notFound,
      );
      expect(
        service.create(accountId: checking, amountCents: -1, date: '2026-10-05', categoryId: 'missing').code,
        OpErrorCode.notFound,
      );
    });
  });

  group('transfer', () {
    test('creates two linked rows with opposite amounts', () {
      final rows = service
          .createTransfer(fromAccountId: checking, toAccountId: card, amountCents: 20000, date: '2026-10-10')
          .data!;
      final from = rows[0];
      final to = rows[1];

      expect(from.amountCents, -20000);
      expect(to.amountCents, 20000);
      expect(from.transferTransactionId, to.id);
      expect(to.transferTransactionId, from.id);
      expect(from.transferAccountId, card);
      expect(to.transferAccountId, checking);
      expect(from.categoryId, isNull);
      expect(to.categoryId, isNull);
    });

    test('on-budget to off-budget takes an optional category on the on-budget side only', () {
      final uncategorised = service
          .createTransfer(fromAccountId: checking, toAccountId: savings, amountCents: 5000, date: '2026-10-10')
          .data!;
      expect(uncategorised.map((row) => row.categoryId), [null, null]);

      final rows = service
          .createTransfer(
            fromAccountId: checking,
            toAccountId: savings,
            amountCents: 5000,
            date: '2026-10-10',
            categoryId: saving,
          )
          .data!;
      expect(rows[0].categoryId, saving);
      expect(rows[1].categoryId, isNull);
    });

    test('on-budget to on-budget rejects a category', () {
      final result = service.createTransfer(
        fromAccountId: checking,
        toAccountId: card,
        amountCents: 5000,
        date: '2026-10-10',
        categoryId: groceries,
      );
      expect(result.code, OpErrorCode.invalidValue);
    });

    test('each side gets its own budget month', () {
      final rows = service
          .createTransfer(fromAccountId: checking, toAccountId: card, amountCents: 5000, date: '2026-10-25')
          .data!;

      expect(rows[0].budgetMonth, 10);
      expect(rows[1].budgetMonth, 11);
    });

    test('rejects same account and non-positive amount', () {
      expect(
        service
            .createTransfer(fromAccountId: checking, toAccountId: checking, amountCents: 5000, date: '2026-10-10')
            .code,
        OpErrorCode.invalidValue,
      );
      expect(
        service.createTransfer(fromAccountId: checking, toAccountId: card, amountCents: -5000, date: '2026-10-10').code,
        OpErrorCode.invalidValue,
      );
    });

    test('update mirrors the amount to the pair and keeps its date', () {
      final rows = service
          .createTransfer(fromAccountId: checking, toAccountId: card, amountCents: 5000, date: '2026-10-10')
          .data!;

      service.update(rows[0].id, amountCents: -7000, date: '2026-10-26');
      final to = store.transactions.getById(rows[1].id)!;

      expect(to.amountCents, 7000);
      expect(to.dateOccurred, DateTime.utc(2026, 10, 10).millisecondsSinceEpoch);
      expect(to.budgetMonth, 11);
    });

    test('delete removes both rows', () {
      final rows = service
          .createTransfer(fromAccountId: checking, toAccountId: card, amountCents: 5000, date: '2026-10-10')
          .data!;

      expect(service.delete(rows[1].id).ok, isTrue);
      expect(store.transactions.getById(rows[0].id)!.deleted, isTrue);
      expect(store.transactions.getById(rows[1].id)!.deleted, isTrue);
    });
  });

  group('update', () {
    late Transaction tx;

    setUp(() {
      tx = service
          .create(accountId: checking, amountCents: -4500, date: '2026-10-10', categoryId: groceries, payee: 'Shop')
          .data!;
    });

    test('changes fields and recomputes the budget month from a new date', () {
      final updated = service.update(tx.id, amountCents: -5400, date: '2026-11-02', payee: 'Market').data!;

      expect(updated.amountCents, -5400);
      expect(updated.payee, 'Market');
      expect(updated.budgetMonth, 11);
    });

    test('keeps the budget month when the date does not change', () {
      service.update(tx.id, budgetMonth: '2026-12');
      final updated = service.update(tx.id, notes: 'note').data!;

      expect(updated.budgetMonth, 12);
      expect(updated.notes, 'note');
    });

    test('keeps an archived category and rejects moving to one', () {
      final categories = CategoryService(store, log)..archive(groceries);

      expect(service.update(tx.id, payee: 'Market').data!.categoryId, groceries);
      expect(service.update(tx.id, categoryId: groceries).ok, isTrue);
      categories.archive(saving);
      expect(service.update(tx.id, categoryId: saving).code, OpErrorCode.notAllowed);
    });

    test('keeps the archived category of a transfer edited from either side', () {
      final pair = service
          .createTransfer(
            fromAccountId: checking,
            toAccountId: savings,
            amountCents: 100,
            date: '2026-10-05',
            categoryId: saving,
          )
          .data!;
      CategoryService(store, log).archive(saving);

      for (final side in pair) {
        expect(service.update(side.id, categoryId: saving, notes: 'note').ok, isTrue);
      }

      expect(store.transactions.getById(pair.first.id)!.categoryId, saving);
      expect(store.transactions.getById(pair.last.id)!.categoryId, isNull);
    });

    test('rejects a category on an off-budget transaction', () {
      final offBudget = service.create(accountId: savings, amountCents: 100, date: '2026-10-05').data!;
      expect(service.update(offBudget.id, categoryId: groceries).code, OpErrorCode.invalidValue);
    });
  });

  group('archived account', () {
    late AccountService accounts;

    setUp(() => accounts = AccountService(store, log));

    OpResult<List<Transaction>> transfer(String from, String to) =>
        service.createTransfer(fromAccountId: from, toAccountId: to, amountCents: 100, date: '2026-10-05');

    test('rejects new transactions and transfers until it is restored', () {
      accounts.archive(card);
      OpErrorCode? create() =>
          service.create(accountId: card, amountCents: -100, date: '2026-10-05', categoryId: groceries).code;

      expect(create(), OpErrorCode.notAllowed);
      expect(transfer(card, checking).code, OpErrorCode.notAllowed);
      expect(transfer(checking, card).code, OpErrorCode.notAllowed);

      accounts.restore(card);
      expect(create(), isNull);
    });

    test('keeps its balance but allows other changes', () {
      final spent = service
          .create(accountId: card, amountCents: -100, date: '2026-10-05', categoryId: groceries)
          .data!
          .id;
      final incoming = transfer(checking, card).data!.first.id;
      accounts.archive(card);

      for (final id in [spent, incoming]) {
        expect(service.update(id, amountCents: -200).message, AccountStrings.archivedBalanceLocked);
        expect(service.delete(id).message, AccountStrings.archivedBalanceLocked);
      }
      expect(service.update(spent, amountCents: -100, notes: 'Shop', categoryId: saving).data!.notes, 'Shop');
      expect(accounts.balanceCents(store.accounts.getById(card)!), 0);
    });
  });

  group('reconciliation lock', () {
    late Transaction tx;

    setUp(() {
      tx = service.create(accountId: checking, amountCents: -4500, date: '2026-10-10', categoryId: groceries).data!;
      reconcile(tx.id);
    });

    test('refuses amount and date changes', () {
      expect(service.update(tx.id, amountCents: -1).code, OpErrorCode.notAllowed);
      expect(service.update(tx.id, date: '2026-10-11').code, OpErrorCode.notAllowed);
    });

    test('allows payee, notes, and category changes', () {
      final updated = service.update(tx.id, payee: 'Shop', notes: 'checked', categoryId: saving).data!;

      expect(updated.payee, 'Shop');
      expect(updated.categoryId, saving);
      expect(updated.isReconciled, isTrue);
    });

    test('allows passing the same amount and date', () {
      expect(service.update(tx.id, amountCents: -4500, date: '2026-10-10', notes: 'same').ok, isTrue);
    });

    test('refuses delete', () {
      expect(service.delete(tx.id).code, OpErrorCode.notAllowed);
    });

    test('a reconciled transfer side locks the other side', () {
      final rows = service
          .createTransfer(fromAccountId: checking, toAccountId: card, amountCents: 5000, date: '2026-10-10')
          .data!;
      reconcile(rows[1].id);

      expect(service.update(rows[0].id, amountCents: -6000).code, OpErrorCode.notAllowed);
      expect(service.delete(rows[0].id).code, OpErrorCode.notAllowed);
    });
  });

  test('listByAccount returns active rows ordered by date', () {
    service.create(accountId: checking, amountCents: -2, date: '2026-10-20', categoryId: groceries);
    final early = service.create(accountId: checking, amountCents: -1, date: '2026-10-05', categoryId: groceries).data!;
    final removed = service
        .create(accountId: checking, amountCents: -3, date: '2026-10-25', categoryId: groceries)
        .data!;
    service.delete(removed.id);

    final list = service.listByAccount(checking);
    expect(list.map((t) => t.amountCents), [-1, -2]);
    expect(list.first.id, early.id);
  });
}
