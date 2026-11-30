import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/transaction_model.dart';

class TransactionService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _col(String uid) =>
      _db.collection('users').doc(uid).collection('transactions');

  // Stream: el plus récent awwel
  Stream<List<TransactionModel>> watchTransactions(String uid) {
    return _col(uid).orderBy('date', descending: true).snapshots().map(
          (snap) => snap.docs
              .map((d) => TransactionModel.fromMap(d.id, d.data()))
              .toList(),
        );
  }

  Future<void> addTransaction(String uid, TransactionModel t) async {
    await _col(uid).add(t.toMap());
  }

  Future<void> deleteTransaction(String uid, String id) async {
    await _col(uid).doc(id).delete();
  }
}