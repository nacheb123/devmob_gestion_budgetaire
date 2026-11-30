import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/budget_goal.dart';

class BudgetService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _col(String uid) =>
      _db.collection('users').doc(uid).collection('budgetGoals');

  Stream<List<BudgetGoal>> watchGoals(String uid) {
    return _col(uid).snapshots().map(
          (snap) =>
              snap.docs.map((d) => BudgetGoal.fromMap(d.id, d.data())).toList(),
        );
  }

  // Id = categoryId_mois => objectif wa7ed lkol catégorie fi kol mois
  Future<void> setGoal(String uid, BudgetGoal goal) async {
    final id = '${goal.categoryId}_${goal.month}';
    await _col(uid).doc(id).set(goal.toMap());
  }

  Future<void> deleteGoal(String uid, String id) async {
    await _col(uid).doc(id).delete();
  }
}