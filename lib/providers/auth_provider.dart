import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  User? _user;
  bool _isLoading = false;
  String? _error;

  AuthProvider() {
    // Yesma3 el connexion/déconnexion w ybaddel _user
    _authService.authStateChanges.listen((user) {
      _user = user;
      notifyListeners();
    });
  }

  User? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    return _run(() => _authService.register(
          name: name,
          email: email,
          password: password,
        ));
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    return _run(() => _authService.login(email: email, password: password));
  }

  Future<void> logout() async {
    await _authService.logout();
  }

  // Fonction commune: tekhdem l'action, tsajjel loading w erreur
  Future<bool> _run(Future<void> Function() action) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await action();
      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _message(e.code);
    } catch (_) {
      _error = 'Une erreur est survenue. Réessayez.';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  // Messages d'erreur en français
  String _message(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'Cet email est déjà utilisé.';
      case 'invalid-email':
        return 'Email invalide.';
      case 'weak-password':
        return 'Mot de passe trop faible (6 caractères minimum).';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email ou mot de passe incorrect.';
      case 'network-request-failed':
        return 'Problème de connexion internet.';
      default:
        return 'Erreur: $code';
    }
  }
}