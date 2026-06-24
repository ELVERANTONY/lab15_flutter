import 'package:firebase_auth/firebase_auth.dart';
import 'api_service.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  FirebaseAuth? get _auth {
    if (ApiService.devMode) return null;
    try {
      return FirebaseAuth.instance;
    } catch (_) {
      ApiService.devMode = true;
      return null;
    }
  }

  bool get isLoggedIn => _auth?.currentUser != null || ApiService.devMode;
  String get userEmail => ApiService.devMode ? 'dev@local.dev' : _auth?.currentUser?.email ?? '';
  String get userName =>
      ApiService.devMode
          ? 'Desarrollador'
          : _auth?.currentUser?.displayName ??
            _auth?.currentUser?.email?.split('@').first ??
            'Usuario';

  Future<void> signIn(String email, String password) async {
    if (ApiService.devMode) return;
    await _auth!.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> register(String email, String password) async {
    if (ApiService.devMode) return;
    await _auth!.createUserWithEmailAndPassword(email: email, password: password);
  }

  Future<void> signOut() async {
    if (ApiService.devMode) return;
    await _auth!.signOut();
  }

  Future<void> updateDisplayName(String name) async {
    final auth = _auth;
    if (ApiService.devMode || auth == null) return;
    await auth.currentUser?.updateDisplayName(name);
    await auth.currentUser?.reload();
  }
}
