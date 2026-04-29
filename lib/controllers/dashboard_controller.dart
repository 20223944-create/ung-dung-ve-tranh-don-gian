import '../models/artwork.dart';
import '../models/dashboard_summary.dart';
import '../services/draft_storage_service.dart';
import 'gallery_controller.dart';

class DashboardController {
  DashboardController({
    required GalleryController galleryController,
    required DraftStorageService draftStorageService,
  })  : _galleryController = galleryController,
        _draftStorageService = draftStorageService;

  final GalleryController _galleryController;
  final DraftStorageService _draftStorageService;

  Stream<DashboardSummary> summaryStream() {
    return _galleryController.artworksStream().map(_toSummary);
  }

  Future<bool> hasDraft() {
    return _draftStorageService.hasDraft();
  }

  Future<Artwork?> loadDraft() {
    return _draftStorageService.loadDraft();
  }

  DashboardSummary _toSummary(List<Artwork> artworks) {
    if (artworks.isEmpty) {
      return const DashboardSummary.empty();
    }

    final favoriteArtworks =
        artworks.where((artwork) => artwork.isFavorite).length;
    final totalStrokes = artworks.fold<int>(
      0,
      (sum, artwork) => sum + artwork.strokeCount,
    );
    final lastUpdated = artworks
        .map((artwork) => artwork.updatedAt)
        .whereType<DateTime>()
        .fold<DateTime?>(null, (latest, item) {
      if (latest == null || item.isAfter(latest)) {
        return item;
      }
      return latest;
    });

    return DashboardSummary(
      totalArtworks: artworks.length,
      favoriteArtworks: favoriteArtworks,
      totalStrokes: totalStrokes,
      lastUpdated: lastUpdated,
    );
  }
}
