import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/firebase_bootstrap_status.dart';
import '../models/artwork.dart';

class ArtworkService {
  ArtworkService({required this.firebaseStatus});

  final FirebaseBootstrapStatus firebaseStatus;

  FirebaseFirestore get _firestore {
    _ensureFirebaseReady();
    return FirebaseFirestore.instance;
  }

  CollectionReference<Map<String, dynamic>> _collection(String uid) {
    return _firestore.collection('users').doc(uid).collection('artworks');
  }

  Stream<List<Artwork>> streamArtworks(String uid) {
    if (!firebaseStatus.isReady || uid.isEmpty) {
      return Stream<List<Artwork>>.value(const <Artwork>[]);
    }

    return _collection(uid)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((document) {
                final data = document.data();
                return Artwork.fromFirestore(document.id, data);
              })
              .toList(),
        );
  }

  Future<Artwork?> getArtwork({
    required String uid,
    required String artworkId,
  }) async {
    final snapshot = await _collection(uid).doc(artworkId).get();
    if (!snapshot.exists) {
      return null;
    }
    return Artwork.fromFirestore(
      snapshot.id,
      snapshot.data() ?? <String, dynamic>{},
    );
  }

  Future<String> saveArtwork({
    required String uid,
    required Artwork artwork,
  }) async {
    final document = artwork.id.isEmpty
        ? _collection(uid).doc()
        : _collection(uid).doc(artwork.id);

    final data = artwork.toFirestoreMap();
    if (artwork.id.isEmpty) {
      data['createdAt'] = FieldValue.serverTimestamp();
    }
    data['updatedAt'] = FieldValue.serverTimestamp();

    await document.set(data, SetOptions(merge: true));
    return document.id;
  }

  Future<void> deleteArtwork({
    required String uid,
    required String artworkId,
  }) {
    return _collection(uid).doc(artworkId).delete();
  }

  Future<void> updateFavorite({
    required String uid,
    required String artworkId,
    required bool isFavorite,
  }) {
    return _collection(uid).doc(artworkId).set(
      {
        'isFavorite': isFavorite,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  void _ensureFirebaseReady() {
    if (!firebaseStatus.isReady) {
      throw StateError(
        firebaseStatus.message ?? 'Firebase chua san sang cho ung dung.',
      );
    }
  }
}
