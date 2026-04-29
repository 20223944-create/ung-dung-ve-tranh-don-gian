import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/firebase_bootstrap_status.dart';
import '../models/user_profile.dart';

class ProfileService {
  ProfileService({required this.firebaseStatus});

  final FirebaseBootstrapStatus firebaseStatus;

  FirebaseFirestore get _firestore {
    _ensureFirebaseReady();
    return FirebaseFirestore.instance;
  }

  CollectionReference<Map<String, dynamic>> get _usersCollection {
    return _firestore.collection('users');
  }

  Future<UserProfile> ensureProfile(User user) async {
    final document = _usersCollection.doc(user.uid);
    final snapshot = await document.get();

    if (!snapshot.exists) {
      final profile = UserProfile(
        uid: user.uid,
        email: user.email ?? '',
        displayName: _deriveDisplayName(user.email),
        age: 0,
        bio: 'Nghe si moi dang xay dung portfolio.',
        favoriteStyle: '',
        updatedAt: DateTime.now(),
      );

      await document.set({
        ...profile.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return profile;
    }

    return UserProfile.fromMap(snapshot.data() ?? <String, dynamic>{});
  }

  Future<UserProfile?> getProfile(String uid) async {
    final snapshot = await _usersCollection.doc(uid).get();
    if (!snapshot.exists) {
      return null;
    }
    return UserProfile.fromMap(snapshot.data() ?? <String, dynamic>{});
  }

  Future<UserProfile> updateProfile({
    required String uid,
    required String email,
    required String displayName,
    required int age,
    required String bio,
    required String favoriteStyle,
  }) async {
    final profile = UserProfile(
      uid: uid,
      email: email,
      displayName: displayName.trim(),
      age: age,
      bio: bio.trim(),
      favoriteStyle: favoriteStyle.trim(),
      updatedAt: DateTime.now(),
    );

    await _usersCollection.doc(uid).set(
      {
        ...profile.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );

    return profile;
  }

  void _ensureFirebaseReady() {
    if (!firebaseStatus.isReady) {
      throw StateError(
        firebaseStatus.message ?? 'Firebase chua san sang cho ung dung.',
      );
    }
  }

  String _deriveDisplayName(String? email) {
    final value = email?.trim() ?? '';
    if (value.isEmpty || !value.contains('@')) {
      return 'Hoa si';
    }
    return value.split('@').first;
  }
}
