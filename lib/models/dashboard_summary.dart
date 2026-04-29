class DashboardSummary {
  const DashboardSummary({
    required this.totalArtworks,
    required this.favoriteArtworks,
    required this.totalStrokes,
    required this.lastUpdated,
  });

  const DashboardSummary.empty()
      : totalArtworks = 0,
        favoriteArtworks = 0,
        totalStrokes = 0,
        lastUpdated = null;

  final int totalArtworks;
  final int favoriteArtworks;
  final int totalStrokes;
  final DateTime? lastUpdated;
}
