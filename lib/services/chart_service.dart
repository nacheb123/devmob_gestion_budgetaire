import 'package:intl/intl.dart';

import '../models/transaction_model.dart';

class ChartService {
  // Total dépenses par catégorie (categoryId -> montant)
  static Map<String, double> expenseByCategory(List<TransactionModel> txs) {
    final map = <String, double>{};
    for (final t in txs) {
      if (t.isIncome) continue;
      map[t.categoryId] = (map[t.categoryId] ?? 0) + t.amount;
    }
    return map;
  }

  // Total revenus par catégorie
  static Map<String, double> incomeByCategory(List<TransactionModel> txs) {
    final map = <String, double>{};
    for (final t in txs) {
      if (!t.isIncome) continue;
      map[t.categoryId] = (map[t.categoryId] ?? 0) + t.amount;
    }
    return map;
  }

  // Revenus et dépenses par mois ("yyyy-MM" -> [revenus, dépenses])
  static Map<String, List<double>> monthlyTotals(List<TransactionModel> txs) {
    final map = <String, List<double>>{};
    for (final t in txs) {
      final key = DateFormat('yyyy-MM').format(t.date);
      final values = map.putIfAbsent(key, () => [0.0, 0.0]);
      if (t.isIncome) {
        values[0] += t.amount;
      } else {
        values[1] += t.amount;
      }
    }
    return map;
  }

  // Les n derniers mois (ordre croissant) qui ont des transactions
  static List<String> lastMonths(Map<String, List<double>> totals, int n) {
    final keys = totals.keys.toList()..sort();
    return keys.length <= n ? keys : keys.sublist(keys.length - n);
  }
}