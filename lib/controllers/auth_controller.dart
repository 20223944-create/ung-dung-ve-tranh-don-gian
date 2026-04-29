import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_profile.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';

class AuthController {
  AuthController({
    required AuthService authService,
    required ProfileService profileService,
  })  : _authService = authService,
        _profileService = profileService;

  final AuthService _authService;
  final ProfileService _profileService;

  Stream<User?> get authStateChanges => _authService.authStateChanges();

  User? get currentUser => _authService.currentUser;

  bool get isFirebaseReady => _authService.firebaseStatus.isReady;

  String? get firebaseUnavailableMessage => _authService.firebaseStatus.message;

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _authService.signIn(
      email: email,
      password: password,
    );
    if (credential.user != null) {
      await _profileService.ensureProfile(credential.user!);
    }
  }

  Future<void> register({
    required String email,
    required String password,
  }) async {
    final credential = await _authService.register(
      email: email,
      password: password,
    );
    if (credential.user != null) {
      await _profileService.ensureProfile(credential.user!);
    }
  }

  Future<void> signOut() {
    return _authService.signOut();
  }

  Future<void> sendPasswordResetEmail(String email) {
    return _authService.sendPasswordResetEmail(email);
  }

  Future<UserProfile?> loadCurrentUserProfile() async {
    final user = currentUser;
    if (user == null) {
      return null;
    }
    return _profileService.ensureProfile(user);
  }

  Future<UserProfile> updateCurrentUserProfile({
    required String displayName,
    required int age,
    required String bio,
    required String favoriteStyle,
  }) async {
    final user = currentUser;
    if (user == null) {
      throw StateError('Ban can dang nhap de cap nhat ho so.');
    }

    return _profileService.updateProfile(
      uid: user.uid,
      email: user.email ?? '',
      displayName: displayName,
      age: age,
      bio: bio,
      favoriteStyle: favoriteStyle,
    );
  }
}
