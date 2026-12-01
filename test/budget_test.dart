import 'package:flutter_test/flutter_test.dart';

import 'package:devmob_gestion_budgetaire/models/transaction_model.dart';
import 'package:devmob_gestion_budgetaire/providers/budget_provider.dart';
import 'package:devmob_gestion_budgetaire/services/chart_service.dart';

TransactionModel tx(
  String type,
  double amount,
  String categoryId,
  DateTime date,
) {
  return TransactionModel(
    id: '',
    amount: amount,
    date: date,
    categoryId: categoryId,
    type: type,
  );
}

void main() {
  final txs = [
    tx('income', 1000, 'salaire', DateTime(2026, 12, 1)),
    tx('expense', 100, 'resto', DateTime(2026, 12, 5)),
    tx('expense', 60, 'resto', DateTime(2026, 12, 10)),
    tx('expense', 200, 'loyer', DateTime(2026, 12, 3)),
    tx('expense', 80, 'resto', DateTime(2026, 11, 20)),
  ];

  group('Calcul de solde', () {
    test('solde = revenus - dépenses', () {
      final income = txs
          .where((t) => t.isIncome)
          .fold(0.0, (s, t) => s + t.amount);
      final expense = txs
          .where((t) => !t.isIncome)
          .fold(0.0, (s, t) => s + t.amount);
      expect(income - expense, 560);
    });
  });

  group('Totaux par catégorie', () {
    test('dépenses par catégorie', () {
      final result = ChartService.expenseByCategory(txs);
      expect(result['resto'], 240);
      expect(result['loyer'], 200);
    });

    test('revenus par catégorie', () {
      final result = ChartService.incomeByCategory(txs);
      expect(result['salaire'], 1000);
      expect(result.containsKey('resto'), false);
    });

    test('total dépensé dans une catégorie pour un mois', () {
      expect(BudgetProvider.spentInCategory(txs, 'resto', '2026-12'), 160);
      expect(BudgetProvider.spentInCategory(txs, 'resto', '2026-11'), 80);
    });
  });

  group('Respect des plafonds', () {
    test('plafond non dépassé', () {
      expect(BudgetProvider.isLimitExceeded(160, 200), false);
    });

    test('plafond atteint', () {
      expect(BudgetProvider.isLimitExceeded(150, 150), true);
    });

    test('plafond dépassé', () {
      expect(BudgetProvider.isLimitExceeded(160, 150), true);
    });
  });

  group('Évolution mensuelle', () {
    test('totaux par mois', () {
      final m = ChartService.monthlyTotals(txs);
      expect(m['2026-12'], [1000, 360]);
      expect(m['2026-11'], [0, 80]);
    });
  });
}