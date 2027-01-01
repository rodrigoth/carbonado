import 'dart:convert';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:carbonado_domain/api/account_service.dart';
import 'package:carbonado_domain/api/category_service.dart';
import 'package:carbonado_domain/api/import_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/api/settings_service.dart';
import 'package:carbonado_domain/api/transaction_service.dart';
import 'package:carbonado_domain/dto/import_profile.dart';
import 'package:carbonado_domain/dto/staged_transaction.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_platform/logger/log_service_null.dart';

// ---------------------------------------------------------------------------
// Import service test suite
// ---------------------------------------------------------------------------

void main() {
  const log = NullLogService();
  const header = 'Date;Payee;Amount;Memo\n';
  late LocalStore store;
  late ImportService service;
  late TransactionService transactions;
  late String checking;
  late String savings;
  late String groceries;

  setUp(() {
    store = LocalStore.inMemory();
    service = ImportService(store, log);
    transactions = TransactionService(store, log);
    final accounts = AccountService(store, log);
    checking = accounts.create(name: 'Checking', startDate: '2026-10-01').data!.id;
    savings = accounts.create(name: 'Savings', startDate: '2026-10-01').data!.id;
    groceries = CategoryService(store, log).create(name: 'Groceries', type: 'expense').data!.id;
  });

  tearDown(() => store.close());

  Uint8List file(String lines) => Uint8List.fromList(utf8.encode('$header$lines'));

  OpResult<ImportProfile> saveProfile({String? accountId, bool invertSign = false}) => service.saveProfile(
    accountId: accountId ?? checking,
    delimiter: ';',
    dateColumn: 1,
    dateFormat: 'dd/MM/yyyy',
    amountColumn: 3,
    payeeColumns: const [2],
    notesColumns: const [4],
    invertSign: invertSign,
  );

  String stageOne(String line) {
    saveProfile();
    service.stage(checking, file('$line\n'));
    return service.list().single.row.id;
  }

  void createExisting({required int amountCents, required String date, String payee = 'Existing'}) => transactions
      .create(accountId: checking, amountCents: amountCents, date: date, categoryId: groceries, payee: payee);

  // ---------------------------------------------------------------------------
  // Profiles
  // ---------------------------------------------------------------------------

  group('profile', () {
    test('save stores the mapping and replaces the previous one', () {
      saveProfile();
      final saved = service.saveProfile(
        accountId: checking,
        delimiter: ',',
        dateColumn: 2,
        dateFormat: ' yyyy-MM-dd ',
        amountColumn: 4,
        encoding: 'latin1',
        skipLines: 0,
        decimalSeparator: '.',
        invertSign: true,
        payeeColumns: const [1, 3],
      );
      final profile = service.profile(checking)!;

      expect(saved.ok, isTrue);
      expect(profile.delimiter, ',');
      expect(profile.dateColumn, 2);
      expect(profile.dateFormat, 'yyyy-MM-dd');
      expect(profile.amountColumn, 4);
      expect(profile.encoding, ImportEncoding.latin1);
      expect(profile.skipLines, 0);
      expect(profile.decimalSeparator, '.');
      expect(profile.invertSign, isTrue);
      expect(profile.payeeColumns, [1, 3]);
      expect(profile.notesColumns, isEmpty);
    });

    test('save stores the money columns and needs at least one amount column', () {
      OpResult<ImportProfile> save({int? moneyOutColumn, int? moneyInColumn}) => service.saveProfile(
        accountId: checking,
        delimiter: ';',
        dateColumn: 1,
        dateFormat: 'dd/MM/yyyy',
        moneyOutColumn: moneyOutColumn,
        moneyInColumn: moneyInColumn,
      );

      expect(save().message, ImportStrings.amountColumnRequired);
      expect(service.profile(checking), isNull);
      expect(save(moneyOutColumn: 3, moneyInColumn: 4).ok, isTrue);
      expect(service.profile(checking)!.amountColumn, isNull);
      expect(service.profile(checking)!.moneyOutColumn, 3);
      expect(service.profile(checking)!.moneyInColumn, 4);
    });

    test('each account has its own mapping', () {
      saveProfile();

      expect(service.profile(checking), isNotNull);
      expect(service.profile(savings), isNull);
    });

    test('rejects invalid values', () {
      OpResult<ImportProfile> save({
        String accountId = 'missing',
        String delimiter = ';',
        int dateColumn = 1,
        String dateFormat = 'dd/MM/yyyy',
        String encoding = 'utf8',
        int skipLines = 1,
        String decimalSeparator = ',',
      }) => service.saveProfile(
        accountId: accountId,
        delimiter: delimiter,
        dateColumn: dateColumn,
        dateFormat: dateFormat,
        amountColumn: 3,
        encoding: encoding,
        skipLines: skipLines,
        decimalSeparator: decimalSeparator,
      );

      expect(save().message, AccountStrings.notFound);
      expect(save(accountId: checking, delimiter: ';;').message, ImportStrings.delimiterInvalid);
      expect(save(accountId: checking, delimiter: '').message, ImportStrings.delimiterInvalid);
      expect(save(accountId: checking, encoding: 'ascii').code, OpErrorCode.invalidValue);
      expect(save(accountId: checking, decimalSeparator: ' ').code, OpErrorCode.invalidValue);
      expect(save(accountId: checking, skipLines: -1).message, ImportStrings.skipLinesInvalid);
      expect(save(accountId: checking, dateColumn: 0).message, ImportStrings.columnInvalid);
      expect(save(accountId: checking, dateFormat: 'MM/yyyy').message, ImportStrings.dateFormatInvalid('MM/yyyy'));
      expect(service.profile(checking), isNull);
    });
  });

  // ---------------------------------------------------------------------------
  // File format
  // ---------------------------------------------------------------------------

  group('detectFormat', () {
    test('guesses the delimiter that appears most', () {
      expect(service.detectFormat(Uint8List.fromList(utf8.encode('a;b;c\n1;2,5;3\n'))).delimiter, ';');
      expect(service.detectFormat(Uint8List.fromList(utf8.encode('a,b,c\n1,"2;5",3\n'))).delimiter, ',');
      expect(service.detectFormat(Uint8List.fromList(utf8.encode('a|b|c\n'))).delimiter, '|');
    });

    test('falls back to Latin-1 when the file is not UTF-8', () {
      expect(service.detectFormat(Uint8List.fromList(utf8.encode('Café;1'))).encoding, ImportEncoding.utf8);
      expect(service.detectFormat(Uint8List.fromList(latin1.encode('Café;1'))).encoding, ImportEncoding.latin1);
    });
  });

  group('sample', () {
    test('returns the first non blank lines split by the delimiter', () {
      final lines = [for (var index = 0; index < 12; index++) 'a$index;b$index'].join('\n\n');
      final sample = service.sample(Uint8List.fromList(utf8.encode(lines)), delimiter: ';').data!;

      expect(sample, hasLength(ImportService.sampleLineCount));
      expect(sample.first.cells, ['a0', 'b0']);
      expect(sample[1].index, 2);
      expect(service.sample(Uint8List.fromList(utf8.encode(lines)), delimiter: ';', firstLine: 4).data!.first.cells, [
        'a2',
        'b2',
      ]);
    });

    test('rejects a bad delimiter, an unknown encoding and unreadable bytes', () {
      final latin = Uint8List.fromList(latin1.encode('Café;1'));

      expect(service.sample(latin, delimiter: '').message, ImportStrings.delimiterInvalid);
      expect(service.sample(latin, delimiter: ';', encoding: 'ascii').code, OpErrorCode.invalidValue);
      expect(service.sample(latin, delimiter: ';').message, ImportStrings.fileUnreadable);
      expect(service.sample(latin, delimiter: ';', encoding: 'latin1').data!.single.cells, ['Café', '1']);
    });
  });

  // ---------------------------------------------------------------------------
  // Staging
  // ---------------------------------------------------------------------------

  group('preview', () {
    test('reads the file without staging it', () {
      saveProfile();
      final preview = service.preview(checking, file('05/11/2026;Market;-12,50;food\nbad;X;1\n')).data!;

      expect(preview.rows.single.amountCents, -1250);
      expect(preview.errors.single.lineNumber, 3);
      expect(service.list(), isEmpty);
    });

    test('needs a mapping and an active account', () {
      expect(service.preview(checking, file('')).message, ImportStrings.profileNotFound);
      expect(service.preview('missing', file('')).message, AccountStrings.notFound);
    });

    test('rejects a file that does not decode with the mapping encoding', () {
      saveProfile();

      expect(
        service.preview(checking, Uint8List.fromList(latin1.encode('Café;1'))).message,
        ImportStrings.fileUnreadable,
      );
    });
  });

  group('stage', () {
    test('adds every readable row and reports the skipped lines', () {
      saveProfile();
      final result = service
          .stage(checking, file('05/11/2026;Market;-12,50;food\n06/11/2026;Salary;2000,00;\nbad;X;1;\n'))
          .data!;
      final lines = service.list(accountId: checking);

      expect(result.stagedCount, 2);
      expect(result.alreadyStagedCount, 0);
      expect(result.alreadyImportedCount, 0);
      expect(result.errors.single.lineNumber, 4);
      expect([for (final line in lines) line.row.payee], ['Market', 'Salary']);
      expect(lines.first.row.notes, 'food');
      expect(lines.first.row.accountId, checking);
      expect(lines.first.match, isNull);
    });

    group('when no line can be read', () {
      OpResult<Object?> stageAll(String lines) {
        saveProfile();
        return service.stage(checking, file(lines));
      }

      test('names the date and the format that do not match', () {
        final result = stageAll('2026-10-28 11:50:59;Market;-12,50;\n2026-10-29 09:00:00;Bakery;-3,00;\n');

        expect(result.ok, isFalse);
        expect(result.code, OpErrorCode.invalidValue);
        expect(result.message, ImportStrings.noLineDate('2026-10-28 11:50:59', 'dd/MM/yyyy'));
        expect(service.list(), isEmpty);
      });

      test('names the amount and the decimal separator', () {
        final result = stageAll('05/11/2026;Market;abc;\n');

        expect(result.message, ImportStrings.noLineAmount('abc', ','));
        expect(service.list(), isEmpty);
      });

      test('names the missing column', () {
        final result = stageAll('05/11/2026;Market\n');

        expect(result.message, ImportStrings.noLineColumn('3'));
        expect(service.list(), isEmpty);
      });

      test('gives the generic message for a zero amount', () {
        final result = stageAll('05/11/2026;Market;0,00;\n');

        expect(result.message, ImportStrings.noLineReadableGeneric);
      });

      test('a file with only a header stages nothing and still succeeds', () {
        final result = stageAll('');

        expect(result.ok, isTrue);
        expect(service.list(), isEmpty);
      });
    });

    test('the same file twice does not duplicate rows', () {
      saveProfile();
      service.stage(checking, file('05/11/2026;Market;-12,50;\n'));
      final second = service.stage(checking, file('05/11/2026;Market;-12,50;\n07/11/2026;Bakery;-3,00;\n')).data!;

      expect(second.stagedCount, 1);
      expect(second.alreadyStagedCount, 1);
      expect(service.list(), hasLength(2));
    });

    test('staging again after a mapping change updates the staged rows', () {
      saveProfile();
      service.stage(checking, file('05/11/2026;Market;12,50;\n'));
      saveProfile(invertSign: true);
      service.stage(checking, file('05/11/2026;Market;12,50;\n'));

      expect(service.list().single.row.amountCents, -1250);
    });

    test('a row already posted is staged again and shown as a duplicate', () {
      final id = stageOne('05/11/2026;Market;-12,50;');
      final posted = service.post(id, categoryId: groceries).data!;
      final again = service.stage(checking, file('05/11/2026;Market;-12,50;\n')).data!;

      expect(again.stagedCount, 1);
      expect(again.alreadyImportedCount, 1);
      expect(service.list().single.match!.id, posted.id);
    });

    test('rows of each account stay apart', () {
      saveProfile();
      saveProfile(accountId: savings);
      service
        ..stage(checking, file('05/11/2026;Market;-12,50;\n'))
        ..stage(savings, file('05/11/2026;Market;-12,50;\n'));

      expect(service.list(accountId: checking), hasLength(1));
      expect(service.list(accountId: savings), hasLength(1));
      expect(service.list(), hasLength(2));
    });

    test('stagedCount counts the rows of every account', () {
      saveProfile();
      saveProfile(accountId: savings);
      expect(service.stagedCount(), 0);

      service
        ..stage(checking, file('05/11/2026;Market;-12,50;\n06/11/2026;Bakery;-3,00;\n'))
        ..stage(savings, file('05/11/2026;Market;-12,50;\n'));

      expect(service.stagedCount(), 3);
    });
  });

  test('an archived account cannot import, and staged rows prevent archiving', () {
    final accounts = AccountService(store, log);
    final id = stageOne('05/11/2026;Market;-12,50;');
    expect(accounts.archive(checking).code, OpErrorCode.objectInUse);

    service.discard(id);
    expect(accounts.archive(checking).ok, isTrue);
    expect(saveProfile().code, OpErrorCode.notAllowed);
    expect(service.stage(checking, file('05/11/2026;Market;-12,50;\n')).code, OpErrorCode.notAllowed);
  });

  // ---------------------------------------------------------------------------
  // Possible duplicates
  // ---------------------------------------------------------------------------

  group('possible duplicates', () {
    test('a transaction with the same amount within three days is a match', () {
      createExisting(amountCents: -1250, date: '2026-11-08', payee: 'Typed by hand');
      stageOne('05/11/2026;Market;-12,50;');

      expect(service.list().single.match!.payee, 'Typed by hand');
    });

    test('the closest date wins', () {
      createExisting(amountCents: -1250, date: '2026-11-02', payee: 'Far');
      createExisting(amountCents: -1250, date: '2026-11-06', payee: 'Near');
      stageOne('05/11/2026;Market;-12,50;');

      expect(service.list().single.match!.payee, 'Near');
    });

    test('a different amount, a date outside the window or another account is not a match', () {
      createExisting(amountCents: -1251, date: '2026-11-05');
      createExisting(amountCents: -1250, date: '2026-11-09');
      transactions.create(accountId: savings, amountCents: -1250, date: '2026-11-05', categoryId: groceries);
      stageOne('05/11/2026;Market;-12,50;');

      expect(service.list().single.match, isNull);
    });

    test('a transaction imported from another line is a match', () {
      saveProfile();
      service.stage(checking, file('05/11/2026;Market;-12,50;\n'));
      service.post(service.list().single.row.id, categoryId: groceries);
      service.stage(checking, file('06/11/2026;Other market;-12,50;\n'));

      expect(service.list().single.match!.payee, 'Market');
    });
  });

  // ---------------------------------------------------------------------------
  // Posting
  // ---------------------------------------------------------------------------

  group('post', () {
    test('creates the transaction and removes the staged row', () {
      final id = stageOne('05/11/2026;Market;-12,50;weekly');
      final posted = service.post(id, categoryId: groceries).data!;

      expect(posted.accountId, checking);
      expect(posted.amountCents, -1250);
      expect(posted.payee, 'Market');
      expect(posted.notes, 'weekly');
      expect(posted.categoryId, groceries);
      expect(posted.dateOccurred, DateTime.utc(2026, 11, 5).millisecondsSinceEpoch);
      expect(posted.importFingerprint, isNotNull);
      expect(service.list(), isEmpty);
    });

    test('accepts an id prefix', () {
      final id = stageOne('05/11/2026;Market;-12,50;');

      expect(service.post(id.substring(0, 6), categoryId: groceries).ok, isTrue);
    });

    test('an outgoing transfer keeps the fingerprint on this account side', () {
      final id = stageOne('05/11/2026;To savings;-100,00;');
      final posted = service.post(id, transferAccountId: savings).data!;
      final pair = store.transactions.getById(posted.transferTransactionId!)!;

      expect(posted.accountId, checking);
      expect(posted.amountCents, -10000);
      expect(posted.importFingerprint, isNotNull);
      expect(pair.accountId, savings);
      expect(pair.amountCents, 10000);
      expect(pair.importFingerprint, isNull);
    });

    test('an incoming transfer comes from the other account', () {
      final id = stageOne('05/11/2026;From savings;50,00;');
      final posted = service.post(id, transferAccountId: savings).data!;
      final pair = store.transactions.getById(posted.transferTransactionId!)!;

      expect(posted.accountId, checking);
      expect(posted.amountCents, 5000);
      expect(posted.importFingerprint, isNotNull);
      expect(pair.amountCents, -5000);
      expect(pair.importFingerprint, isNull);
    });

    test('rejects an unknown category and keeps the row', () {
      final id = stageOne('05/11/2026;Market;-12,50;');

      expect(service.post(id, categoryId: 'missing').message, CategoryStrings.notFound);
      expect(service.list(), hasLength(1));
      expect(store.transactions.getAll(), isEmpty);
    });

    test('a failed transaction keeps the row', () {
      final id = stageOne('05/11/2026;Market;-12,50;');

      expect(service.post(id).ok, isFalse);
      expect(service.list(), hasLength(1));
    });

    test('an unknown or ambiguous id fails', () {
      StagedTransaction staged(String id) => StagedTransaction(
        id: id,
        accountId: checking,
        fingerprint: id,
        lineIndex: 0,
        dateMs: DateTime.utc(2026, 11, 5).millisecondsSinceEpoch,
        payee: 'Market',
        amountCents: -100,
        notes: '',
      );
      store.stagedTransactions.insert(staged('abc1'));
      store.stagedTransactions.insert(staged('abc2'));

      expect(service.post('zzzz', categoryId: groceries).message, ImportStrings.stagedNotFound('zzzz'));
      expect(service.post(' ', categoryId: groceries).code, OpErrorCode.notFound);
      expect(service.post('abc', categoryId: groceries).message, ImportStrings.stagedAmbiguous('abc'));
      expect(service.post('abc1', categoryId: groceries).ok, isTrue);
    });
  });

  // ---------------------------------------------------------------------------
  // Link and discard
  // ---------------------------------------------------------------------------

  group('link', () {
    test('marks the match as imported and removes the row', () {
      createExisting(amountCents: -1250, date: '2026-11-06');
      final id = stageOne('05/11/2026;Market;-12,50;');
      final linked = service.link(id).data!;

      expect(linked.importFingerprint, isNotNull);
      expect(service.list(), isEmpty);
      expect(store.transactions.getAll(), hasLength(1));
    });

    test('the linked line is shown as a duplicate when staged again', () {
      createExisting(amountCents: -1250, date: '2026-11-06');
      final id = stageOne('05/11/2026;Market;-12,50;');
      final linked = service.link(id).data!;
      final again = service.stage(checking, file('05/11/2026;Market;-12,50;\n')).data!;

      expect(again.alreadyImportedCount, 1);
      expect(service.list().single.match!.id, linked.id);
    });

    test('takes the row date and fills the empty description and notes', () {
      createExisting(amountCents: -1250, date: '2026-11-06', payee: '');
      final linked = service.link(stageOne('05/11/2026;Market;-12,50;Card')).data!;

      expect(linked.dateOccurred, DateTime.utc(2026, 11, 5).millisecondsSinceEpoch);
      expect([linked.payee, linked.notes], ['Market', 'Card']);
    });

    test('keeps the description of the transaction', () {
      createExisting(amountCents: -1250, date: '2026-11-06');
      final linked = service.link(stageOne('05/11/2026;Market;-12,50;')).data!;

      expect(linked.payee, 'Existing');
    });

    test('only marks a reconciled transaction as imported', () {
      createExisting(amountCents: -1250, date: '2026-11-06', payee: '');
      final existing = store.transactions.getAll().single;
      store.transactions.save(existing.copyWith(isReconciled: true));
      final linked = service.link(stageOne('05/11/2026;Market;-12,50;Card')).data!;

      expect(linked.importFingerprint, isNotNull);
      expect(linked.dateOccurred, existing.dateOccurred);
      expect([linked.payee, linked.notes], ['', '']);
    });

    test('fails without a match', () {
      final id = stageOne('05/11/2026;Market;-12,50;');

      expect(service.link(id).message, ImportStrings.noMatch);
      expect(service.list(), hasLength(1));
    });
  });

  group('discard', () {
    test('removes the row so the next import stages it again', () {
      final id = stageOne('05/11/2026;Market;-12,50;');

      expect(service.discard(id).ok, isTrue);
      expect(service.list(), isEmpty);
      expect(service.stage(checking, file('05/11/2026;Market;-12,50;\n')).data!.stagedCount, 1);
    });

    test('discard all removes the rows of one account or of every account', () {
      saveProfile();
      saveProfile(accountId: savings);
      service
        ..stage(checking, file('05/11/2026;A;-1;\n06/11/2026;B;-2;\n'))
        ..stage(savings, file('05/11/2026;C;-3;\n'));

      expect(service.discardAll(accountId: checking).data, 2);
      expect([for (final line in service.list()) line.row.payee], ['C']);
      expect(service.discardAll().data, 1);
      expect(service.list(), isEmpty);
    });

    test('discard duplicates removes only the matched rows of one account or of every account', () {
      createExisting(amountCents: -1250, date: '2026-11-06');
      transactions.create(accountId: savings, amountCents: -300, date: '2026-11-05', categoryId: groceries);
      saveProfile();
      saveProfile(accountId: savings);
      service
        ..stage(checking, file('05/11/2026;Market;-12,50;\n05/11/2026;Bakery;-1,00;\n'))
        ..stage(savings, file('05/11/2026;Shop;-3,00;\n'));

      expect(service.discardDuplicates(accountId: checking).data, 1);
      expect([for (final line in service.list()) line.row.payee], unorderedEquals(['Bakery', 'Shop']));
      expect(service.discardDuplicates().data, 1);
      expect([for (final line in service.list()) line.row.payee], ['Bakery']);
      expect(service.discardDuplicates().data, 0);
    });
  });

  // ---------------------------------------------------------------------------
  // Suggestions
  // ---------------------------------------------------------------------------

  group('suggestions', () {
    void enable() => SettingsService(store, log).setImportSuggestions(true);

    void stageMarket() {
      saveProfile();
      service.stage(checking, file('05/12/2026;CARTE 05/12 Market 7788;-20,00;\n06/12/2026;Unknown;-1,00;\n'));
    }

    test('are not made when the setting is off', () {
      createExisting(amountCents: -1250, date: '2026-11-05', payee: 'CARTE 05/11 Market 1234');
      stageMarket();

      expect(service.list().map((line) => line.suggestion), everyElement(isNull));
      expect(service.postSuggested().data, 0);
      expect(service.list(), hasLength(2));
    });

    test('use the past transactions with a similar description', () {
      enable();
      createExisting(amountCents: -1250, date: '2026-11-05', payee: 'CARTE 05/11 Market 1234');
      stageMarket();
      final lines = service.list(accountId: checking);

      expect(lines.first.suggestion?.categoryId, groceries);
      expect(lines.last.suggestion, isNull);
    });

    test('use the notes when the mapping has no payee column', () {
      enable();
      service
        ..saveProfile(
          accountId: checking,
          delimiter: ';',
          dateColumn: 1,
          dateFormat: 'dd/MM/yyyy',
          amountColumn: 3,
          notesColumns: const [2],
        )
        ..stage(checking, file('05/11/2026;CARTE 05/11 Market 1234;-12,50;\n'));
      service
        ..post(service.list().single.row.id, categoryId: groceries)
        ..stage(checking, file('05/12/2026;CARTE 05/12 Market 7788;-20,00;\n'));
      final line = service.list().single;

      expect(line.row.payee, isEmpty);
      expect(line.suggestion?.categoryId, groceries);
    });

    test('ignore the deleted transactions and the archived categories', () {
      enable();
      createExisting(amountCents: -1250, date: '2026-11-05', payee: 'CARTE 05/11 Market 1234');
      stageMarket();
      CategoryService(store, log).archive(groceries);
      expect(service.list().first.suggestion, isNull);

      CategoryService(store, log).restore(groceries);
      expect(service.list().first.suggestion, isNotNull);

      transactions.delete(transactions.list().single.id);
      expect(service.list().first.suggestion, isNull);
    });

    test('post the suggested rows with the original description and keep the others', () {
      enable();
      createExisting(amountCents: -1250, date: '2026-11-05', payee: 'CARTE 05/11 Market 1234');
      stageMarket();
      expect(service.postSuggested(accountId: checking).data, 1);
      final posted = transactions.list().last;

      expect(posted.payee, 'CARTE 05/12 Market 7788');
      expect(posted.categoryId, groceries);
      expect(posted.importFingerprint, isNotNull);
      expect([for (final line in service.list()) line.row.payee], ['Unknown']);
    });

    test('post suggested leaves out the possible duplicates', () {
      enable();
      createExisting(amountCents: -2000, date: '2026-12-04', payee: 'CARTE 04/12 Market 1234');
      stageMarket();

      expect(service.list().first.suggestion, isNotNull);
      expect(service.postSuggested().data, 0);
      expect(service.list(), hasLength(2));
    });

    test('post suggested only posts the rows of the account', () {
      enable();
      createExisting(amountCents: -1250, date: '2026-11-05', payee: 'CARTE 05/11 Market 1234');
      stageMarket();

      expect(service.postSuggested(accountId: savings).data, 0);
      expect(service.postSuggested(accountId: checking).data, 1);
    });

    test('post a transfer to the suggested account', () {
      enable();
      transactions.createTransfer(
        fromAccountId: checking,
        toAccountId: savings,
        amountCents: 5000,
        date: '2026-11-05',
        payee: 'VIREMENT 05/11 LIVRET',
      );
      saveProfile();
      service.stage(checking, file('05/12/2026;VIREMENT 05/12 LIVRET;-70,00;\n'));

      expect(service.list().single.suggestion?.transferAccountId, savings);
      expect(service.postSuggested().data, 1);
      expect(transactions.listByAccount(savings).last.amountCents, 7000);
    });

    test('never suggest a transfer to an archived account', () {
      enable();
      final old = AccountService(store, log);
      transactions
        ..createTransfer(
          fromAccountId: checking,
          toAccountId: savings,
          amountCents: 5000,
          date: '2026-11-05',
          payee: 'VIREMENT LIVRET',
        )
        ..create(accountId: savings, amountCents: -5000, date: '2026-11-06', categoryId: groceries, payee: 'Shop');
      expect(old.archive(savings).ok, isTrue);
      saveProfile();
      service.stage(checking, file('05/12/2026;VIREMENT LIVRET;-70,00;\n'));

      expect(service.list().single.suggestion, isNull);
    });

    test('post a transfer once when both sides are staged', () {
      enable();
      transactions.createTransfer(
        fromAccountId: checking,
        toAccountId: savings,
        amountCents: 5000,
        date: '2026-11-05',
        payee: 'VIREMENT LIVRET',
      );
      saveProfile();
      saveProfile(accountId: savings);
      service
        ..stage(checking, file('05/12/2026;VIREMENT LIVRET;-70,00;\n'))
        ..stage(savings, file('05/12/2026;VIREMENT LIVRET;70,00;\n'));

      expect(service.postSuggested().data, 1);
      expect(transactions.listByAccount(savings), hasLength(2));
      expect(service.list().single.match, isNotNull);
    });

    test('post two identical purchases of one file', () {
      enable();
      createExisting(amountCents: -1250, date: '2026-11-05', payee: 'Market');
      saveProfile();
      service.stage(checking, file('05/12/2026;Market;-20,00;\n05/12/2026;Market;-20,00;\n'));

      expect(service.postSuggested().data, 2);
    });

    test('post a transfer outside the budget with its category', () {
      enable();
      final broker = AccountService(
        store,
        log,
      ).create(name: 'Broker', startDate: '2026-10-01', onBudget: false).data!.id;
      transactions.createTransfer(
        fromAccountId: checking,
        toAccountId: broker,
        amountCents: 5000,
        date: '2026-11-05',
        categoryId: groceries,
        payee: 'VIREMENT PEA',
      );
      saveProfile();
      service.stage(checking, file('05/12/2026;VIREMENT PEA;-70,00;\n'));

      expect(service.postSuggested().data, 1);
      final posted = transactions.listByAccount(checking).last;
      expect(posted.categoryId, groceries);
      expect(posted.transferAccountId, broker);
    });

    test('never suggest a transfer to the account of the row', () {
      enable();
      transactions.createTransfer(
        fromAccountId: savings,
        toAccountId: checking,
        amountCents: 5000,
        date: '2026-11-05',
        payee: 'VIREMENT LIVRET',
      );
      saveProfile();
      service.stage(checking, file('05/12/2026;VIREMENT LIVRET;-70,00;\n'));

      expect(service.list().single.suggestion, isNull);
    });

    test('an account outside the budget gets no category', () {
      enable();
      createExisting(amountCents: -1250, date: '2026-11-05', payee: 'Market');
      final investment = AccountService(
        store,
        log,
      ).create(name: 'Broker', startDate: '2026-10-01', onBudget: false).data!.id;
      saveProfile(accountId: investment);
      service.stage(investment, file('05/12/2026;Market;-20,00;\n'));

      expect(service.list().single.suggestion, isNull);
    });
  });
}
