import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // L'utilisateur actuellement connecté (null si personne)
  User? get currentUser => _auth.currentUser;

  // Stream: yetbaddel kif l'utilisateur ya3mel login wala logout
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Inscription
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final user = credential.user!;
    await user.updateDisplayName(name);

    // Sajjel el profil fi Firestore: users/{uid}
    final appUser = AppUser(uid: user.uid, email: email, name: name);
    await _db.collection('users').doc(user.uid).set(appUser.toMap());
  }

  // Connexion
  Future<void> login({
    required String email,
    required String password,
  }) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  // Déconnexion
  Future<void> logout() async {
    await _auth.signOut();
  }
}