import 'package:test/test.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/entities/category.dart';
import 'package:carbonado_domain/entities/category_period.dart';
import 'package:carbonado_domain/entities/transaction.dart';

// ---------------------------------------------------------------------------
// Entities test suite
// ---------------------------------------------------------------------------

void main() {
  group('Account', () {
    test('toJson and fromJson round-trip preserves fields', () {
      const account = Account(
        id: 'acc_1',
        name: 'Checking',
        onBudget: true,
        initialBalanceCents: 150000,
        startDate: 1731700000000,
        closingDay: 23,
        deleted: true,
      );

      final restored = Account.fromJson(account.toJson());
      expect(restored, equals(account));
      expect(restored.name, 'Checking');
      expect(restored.onBudget, isTrue);
      expect(restored.initialBalanceCents, 150000);
      expect(restored.startDate, 1731700000000);
      expect(restored.closingDay, 23);
      expect(restored.deleted, isTrue);
    });

    test('fromJson defaults sync columns when missing', () {
      final restored = Account.fromJson({
        'id': 'acc_1',
        'name': 'Checking',
        'start_date': 1731700000000,
      });
      expect(restored.deleted, isFalse);
    });

    test('copyWith updates specified fields', () {
      const account = Account(
        id: 'acc_1',
        name: 'Savings',
        onBudget: false,
        initialBalanceCents: 500000,
        startDate: 1731700000000,
      );

      final updated = account.copyWith(
        name: 'High Yield Savings',
        onBudget: true,
        deleted: true,
      );
      expect(updated.id, 'acc_1');
      expect(updated.name, 'High Yield Savings');
      expect(updated.onBudget, isTrue);
      expect(updated.initialBalanceCents, 500000);
      expect(updated.deleted, isTrue);
    });
  });

  group('Category', () {
    test('toJson and fromJson round-trip preserves fields', () {
      const category = Category(
        id: 'cat_1',
        name: 'Groceries',
        iconCode: 0xe123,
        colorValue: 0xFF112233,
        isRecurrent: true,
        isSystem: false,
        type: CategoryType.expense,
        deleted: true,
      );

      final restored = Category.fromJson(category.toJson());
      expect(restored, equals(category));
      expect(restored.name, 'Groceries');
      expect(restored.iconCode, 0xe123);
      expect(restored.colorValue, 0xFF112233);
      expect(restored.isRecurrent, isTrue);
      expect(restored.isSystem, isFalse);
      expect(restored.type, CategoryType.expense);
      expect(restored.deleted, isTrue);
    });

    test('fromJson defaults sync columns when missing', () {
      final restored = Category.fromJson({'id': 'cat_1', 'name': 'Groceries'});
      expect(restored.deleted, isFalse);
    });

    test('copyWith updates specified fields', () {
      const category = Category(
        id: Category.systemEnvelopeId,
        name: 'System Envelope',
        isSystem: true,
        type: CategoryType.saving,
      );

      final updated = category.copyWith(
        isRecurrent: true,
        deleted: true,
      );
      expect(updated.id, Category.systemEnvelopeId);
      expect(updated.isSystem, isTrue);
      expect(updated.isRecurrent, isTrue);
      expect(updated.deleted, isTrue);
    });
  });

  group('CategoryPeriod', () {
    test('toJson and fromJson round-trip preserves fields', () {
      const period = CategoryPeriod(
        id: 'per_1',
        categoryId: 'cat_1',
        month: 11,
        year: 2026,
        plannedCents: 45000,
        deleted: true,
      );

      final restored = CategoryPeriod.fromJson(period.toJson());
      expect(restored, equals(period));
      expect(restored.categoryId, 'cat_1');
      expect(restored.month, 11);
      expect(restored.year, 2026);
      expect(restored.plannedCents, 45000);
      expect(restored.deleted, isTrue);
    });

    test('fromJson defaults sync columns when missing', () {
      final restored = CategoryPeriod.fromJson({
        'id': 'per_1',
        'category_id': 'cat_1',
        'month': 11,
        'year': 2026,
        'planned_cents': 45000,
      });
      expect(restored.deleted, isFalse);
    });

    test('copyWith updates specified fields', () {
      const period = CategoryPeriod(
        id: 'per_1',
        categoryId: 'cat_1',
        month: 11,
        year: 2026,
        plannedCents: 45000,
      );

      final updated = period.copyWith(
        plannedCents: 50000,
        deleted: true,
      );
      expect(updated.plannedCents, 50000);
      expect(updated.month, 11);
      expect(updated.deleted, isTrue);
    });
  });

  group('Transaction', () {
    test('toJson and fromJson round-trip preserves fields and defaults empty notes', () {
      const tx = Transaction(
        id: 'tx_1',
        accountId: 'acc_1',
        transferAccountId: 'acc_2',
        transferTransactionId: 'tx_2',
        categoryId: 'cat_1',
        payee: 'Supermarket',
        amountCents: -8500,
        dateOccurred: 1731700000000,
        budgetMonth: 11,
        budgetYear: 2026,
        isReconciled: true,
        deleted: true,
      );

      expect(tx.notes, '');
      expect(tx.isTransfer, isTrue);

      final restored = Transaction.fromJson(tx.toJson());
      expect(restored, equals(tx));
      expect(restored.accountId, 'acc_1');
      expect(restored.transferAccountId, 'acc_2');
      expect(restored.transferTransactionId, 'tx_2');
      expect(restored.categoryId, 'cat_1');
      expect(restored.payee, 'Supermarket');
      expect(restored.amountCents, -8500);
      expect(restored.notes, '');
      expect(restored.budgetMonth, 11);
      expect(restored.budgetYear, 2026);
      expect(restored.isSystem, isFalse);
      expect(restored.isReconciled, isTrue);
      expect(restored.deleted, isTrue);
    });

    test('fromJson defaults reconciled and sync columns when missing', () {
      final restored = Transaction.fromJson({
        'id': 'tx_1',
        'account_id': 'acc_1',
        'amount_cents': -2000,
        'date_occurred': 1731700000000,
        'budget_month': 11,
        'budget_year': 2026,
      });
      expect(restored.isReconciled, isFalse);
      expect(restored.deleted, isFalse);
    });

    test('copyWith updates specified fields', () {
      const tx = Transaction(
        id: 'tx_1',
        accountId: 'acc_1',
        amountCents: -2000,
        dateOccurred: 1731700000000,
        budgetMonth: 11,
        budgetYear: 2026,
      );

      final updated = tx.copyWith(
        amountCents: -2500,
        notes: 'Dinner',
        isReconciled: true,
        deleted: true,
      );
      expect(updated.amountCents, -2500);
      expect(updated.notes, 'Dinner');
      expect(updated.isTransfer, isFalse);
      expect(updated.isReconciled, isTrue);
      expect(updated.deleted, isTrue);
    });
  });
}
