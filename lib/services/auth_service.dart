import 'package:firebase_auth/firebase_auth.dart';

import '../core/firebase_bootstrap_status.dart';

class AuthService {
  AuthService({required this.firebaseStatus});

  final FirebaseBootstrapStatus firebaseStatus;

  FirebaseAuth get _auth {
    _ensureFirebaseReady();
    return FirebaseAuth.instance;
  }

  Stream<User?> authStateChanges() {
    if (!firebaseStatus.isReady) {
      return Stream<User?>.value(null);
    }
    return FirebaseAuth.instance.authStateChanges();
  }

  User? get currentUser {
    if (!firebaseStatus.isReady) {
      return null;
    }
    return FirebaseAuth.instance.currentUser;
  }

  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<UserCredential> register({
    required String email,
    required String password,
  }) {
    return _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> signOut() {
    return _auth.signOut();
  }

  Future<void> sendPasswordResetEmail(String email) {
    return _auth.sendPasswordResetEmail(email: email.trim());
  }

  void _ensureFirebaseReady() {
    if (!firebaseStatus.isReady) {
      throw StateError(
        firebaseStatus.message ?? 'Firebase chua san sang cho ung dung.',
      );
    }
  }
}
