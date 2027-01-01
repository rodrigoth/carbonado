import 'package:test/test.dart';
import 'package:carbonado_domain/api/account_service.dart';
import 'package:carbonado_domain/api/category_service.dart';
import 'package:carbonado_domain/api/history_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/api/rebuild_service.dart';
import 'package:carbonado_domain/api/transaction_service.dart';
import 'package:carbonado_domain/dto/staged_transaction.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_platform/logger/log_service_null.dart';

// ---------------------------------------------------------------------------
// Discard changes test suite
// ---------------------------------------------------------------------------

void main() {
  const log = NullLogService();
  late LocalStore store;
  late AccountService accounts;
  late CategoryService categories;
  late TransactionService transactions;
  late HistoryService history;
  late String checking;
  late String groceries;
  late String market;

  void sendAll() => store.blocks.waiting(store.deviceId).forEach(store.blocks.markUploaded);

  setUp(() {
    store = LocalStore.inMemory();
    accounts = AccountService(store, log);
    categories = CategoryService(store, log);
    transactions = TransactionService(store, log);
    history = HistoryService(store, log);
    checking = accounts.create(name: 'Checking', startDate: '2026-10-01', initialBalanceCents: 100000).data!.id;
    groceries = categories.create(name: 'Groceries', type: 'expense').data!.id;
    market = transactions
        .create(accountId: checking, amountCents: -1000, date: '2026-11-05', categoryId: groceries)
        .data!
        .id;
    store.startSession();
  });

  tearDown(() => store.close());

  test('without sync, the default discards only the changes since the session started', () {
    final before = history.list().data!.map((line) => line.text).toList();
    accounts.update(checking, name: 'Wrong');
    transactions.delete(market);
    categories.create(name: 'Mistake', type: 'expense');

    final result = history.discard();

    expect(result.data, 3);
    expect(accounts.list().single.name, 'Checking');
    expect(store.transactions.getAll().single.id, market);
    expect(store.categories.getAll().where((category) => !category.isSystem).single.id, groceries);
    expect(history.list().data!.map((line) => line.text), before);
    expect(RebuildService(store, log).preview().data, isEmpty);
  });

  test('a chosen change is discarded with all the newer ones', () {
    accounts
      ..update(checking, name: 'First')
      ..update(checking, name: 'Second')
      ..update(checking, name: 'Third');
    final second = history.unsent().data!.lines[1].blockIndex;

    expect(history.discard(from: second).data, 2);
    expect(accounts.list().single.name, 'First');
  });

  test('the user can go back before the session started', () {
    final oldest = history.unsent().data!.lines.last.blockIndex;

    history.discard(from: oldest);

    expect(accounts.list(), isEmpty);
    expect(store.transactions.getAll(), isEmpty);
    expect(store.categories.getAll().single.isSystem, isTrue);
  });

  test('a sent change cannot be discarded', () {
    accounts.update(checking, name: 'Sent');
    final sent = history.unsent().data!.lines.first.blockIndex;
    sendAll();
    accounts.update(checking, name: 'Not sent');

    final refused = history.discard(from: sent);

    expect(history.list().data!.where((line) => line.canDiscard).single.text, contains('Not sent'));
    expect(refused.code, OpErrorCode.invalidValue);
    expect(refused.message, HistoryStrings.notDiscardable(sent));
    expect(history.discard().data, 1);
    expect(accounts.list().single.name, 'Sent');
  });

  test('nothing is discarded without a change since the session started', () {
    final result = history.discard();

    expect(result.code, OpErrorCode.notFound);
    expect(result.message, HistoryStrings.nothingToDiscard);
    expect(accounts.list(), hasLength(1));
  });

  test('changes received from another device are kept', () {
    final laptop = LocalStore.inMemory();
    addTearDown(laptop.close);
    accounts.update(checking, name: 'Mistake');
    AccountService(laptop, log).create(name: 'Laptop account', startDate: '2026-10-01');
    store.blocks.receive(laptop.blocks.waiting(laptop.deviceId));

    final received = history.list().data!.where((line) => line.item.contains('Laptop account')).single;
    expect(received.canDiscard, isFalse);
    expect(history.discard().data, 1);
    expect(accounts.list().map((account) => account.name), unorderedEquals(['Checking', 'Laptop account']));
  });

  test('a new change after a discard works as usual', () {
    accounts.update(checking, name: 'Mistake');
    history.discard();

    accounts.update(checking, name: 'Main');

    expect(accounts.list().single.name, 'Main');
    expect(history.unsent().data!.sessionStartIndex, history.unsent().data!.lines.first.blockIndex);
    expect(RebuildService(store, log).preview().data, isEmpty);
  });

  test('the staged rows of a discarded account are deleted', () {
    final created = accounts.create(name: 'Card', startDate: '2026-10-01').data!.id;
    for (final account in [checking, created]) {
      store.stagedTransactions.insert(
        StagedTransaction(
          id: account,
          accountId: account,
          fingerprint: account,
          lineIndex: 1,
          dateMs: DateTime.utc(2026, 11, 5).millisecondsSinceEpoch,
          payee: 'Market',
          amountCents: -1000,
          notes: '',
        ),
      );
    }

    history.discard();

    expect(store.stagedTransactions.list().single.accountId, checking);
  });
}
