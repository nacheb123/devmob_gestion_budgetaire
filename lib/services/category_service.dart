import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/category.dart';

class CategoryService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _col(String uid) =>
      _db.collection('users').doc(uid).collection('categories');

  // Stream: ytbaddel automatiquement kif ytbaddel el data fi Firestore
  Stream<List<Category>> watchCategories(String uid) {
    return _col(uid).snapshots().map(
          (snap) =>
              snap.docs.map((d) => Category.fromMap(d.id, d.data())).toList(),
        );
  }

  Future<void> addCategory(String uid, Category category) async {
    await _col(uid).add(category.toMap());
  }

  Future<void> deleteCategory(String uid, String categoryId) async {
    await _col(uid).doc(categoryId).delete();
  }
}