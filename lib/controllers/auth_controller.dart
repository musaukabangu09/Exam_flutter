import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../services/firebase_service.dart';

enum AuthState {
  initial,
  loading,
  authenticated,
  unauthenticated,
  error,
}

class AuthController extends ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();

  AuthState _state = AuthState.initial;
  UserModel? _user;
  String? _errorMessage;

  AuthState get state => _state;
  UserModel? get user => _user;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _state == AuthState.authenticated;

  AuthController() {
    _initAuth();
  }

  void _initAuth() {
    _firebaseService.authStateChanges.listen((User? user) async {
      if (user != null) {
        _user = await _firebaseService.getUserData(user.uid);
        _state = AuthState.authenticated;
      } else {
        _state = AuthState.unauthenticated;
        _user = null;
      }
      notifyListeners();
    });
  }

  Future<bool> signInWithEmail(String email, String password) async {
    _state = AuthState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _firebaseService.signInWithEmail(email, password);
      if (user != null) {
        _user = await _firebaseService.getUserData(user.uid);
        _state = AuthState.authenticated;
        notifyListeners();
        return true;
      }
      _state = AuthState.unauthenticated;
      _errorMessage = 'Échec de la connexion';
      notifyListeners();
      return false;
    } on FirebaseAuthException catch (e) {
      _state = AuthState.error;
      _errorMessage = _getErrorMessage(e.code);
      notifyListeners();
      return false;
    }
  }

  Future<bool> signUpWithEmail(String email, String password) async {
    _state = AuthState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _firebaseService.signUpWithEmail(email, password);
      if (user != null) {
        _user = await _firebaseService.getUserData(user.uid);
        _state = AuthState.authenticated;
        notifyListeners();
        return true;
      }
      _state = AuthState.unauthenticated;
      _errorMessage = 'Échec de l\'inscription';
      notifyListeners();
      return false;
    } on FirebaseAuthException catch (e) {
      _state = AuthState.error;
      _errorMessage = _getErrorMessage(e.code);
      notifyListeners();
      return false;
    }
  }

  Future<bool> signInWithGoogle() async {
    _state = AuthState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _firebaseService.signInWithGoogle();
      if (user != null) {
        _user = await _firebaseService.getUserData(user.uid);
        _state = AuthState.authenticated;
        notifyListeners();
        return true;
      }
      _state = AuthState.unauthenticated;
      notifyListeners();
      return false;
    } on FirebaseAuthException catch (e) {
      _state = AuthState.error;
      _errorMessage = _getErrorMessage(e.code);
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    _state = AuthState.loading;
    notifyListeners();

    await _firebaseService.signOut();
    _state = AuthState.unauthenticated;
    _user = null;
    notifyListeners();
  }

  String _getErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'Aucun utilisateur trouvé avec cet email';
      case 'wrong-password':
        return 'Mot de passe incorrect';
      case 'email-already-in-use':
        return 'Cet email est déjà utilisé';
      case 'invalid-email':
        return 'Adresse email invalide';
      case 'weak-password':
        return 'Le mot de passe doit contenir au moins 6 caractères';
      case 'network-request-failed':
        return 'Erreur de connexion réseau';
      case 'popup-closed-by-user':
        return 'Connexion annulée';
      default:
        return 'Une erreur est survenue';
    }
  }
}
