import '../models/artwork.dart';
import '../services/artwork_service.dart';
import '../services/auth_service.dart';

class GalleryController {
  GalleryController({
    required AuthService authService,
    required ArtworkService artworkService,
  })  : _authService = authService,
        _artworkService = artworkService;

  final AuthService _authService;
  final ArtworkService _artworkService;

  String? get _uid => _authService.currentUser?.uid;

  Stream<List<Artwork>> artworksStream() {
    final uid = _uid;
    if (uid == null || uid.isEmpty) {
      return Stream<List<Artwork>>.value(const <Artwork>[]);
    }
    return _artworkService.streamArtworks(uid);
  }

  Future<Artwork?> getArtwork(String artworkId) async {
    final uid = _uid;
    if (uid == null || uid.isEmpty) {
      throw StateError('Ban can dang nhap de mo tranh.');
    }
    return _artworkService.getArtwork(uid: uid, artworkId: artworkId);
  }

  Future<void> deleteArtwork(String artworkId) async {
    final uid = _uid;
    if (uid == null || uid.isEmpty) {
      throw StateError('Ban can dang nhap de xoa tranh.');
    }
    await _artworkService.deleteArtwork(uid: uid, artworkId: artworkId);
  }

  Future<void> toggleFavorite(Artwork artwork) async {
    final uid = _uid;
    if (uid == null || uid.isEmpty) {
      throw StateError('Ban can dang nhap de cap nhat tranh.');
    }
    await _artworkService.updateFavorite(
      uid: uid,
      artworkId: artwork.id,
      isFavorite: !artwork.isFavorite,
    );
  }

  List<Artwork> filterArtworks(
    List<Artwork> artworks, {
    required String query,
    required bool favoritesOnly,
  }) {
    final keyword = query.trim().toLowerCase();

    return artworks.where((artwork) {
      final matchesQuery = keyword.isEmpty ||
          artwork.title.toLowerCase().contains(keyword);
      final matchesFavorite = !favoritesOnly || artwork.isFavorite;
      return matchesQuery && matchesFavorite;
    }).toList();
  }
}
