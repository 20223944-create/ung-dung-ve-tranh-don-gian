import 'package:flutter/material.dart';

import '../../controllers/gallery_controller.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/snack_bar_helper.dart';
import '../../models/artwork.dart';

class GalleryView extends StatefulWidget {
  const GalleryView({
    super.key,
    required this.galleryController,
    required this.onOpenArtwork,
  });

  final GalleryController galleryController;
  final Future<void> Function(Artwork artwork) onOpenArtwork;

  @override
  State<GalleryView> createState() => _GalleryViewState();
}

class _GalleryViewState extends State<GalleryView> {
  final _searchController = TextEditingController();
  String _query = '';
  bool _favoritesOnly = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Column(
            children: [
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  labelText: 'Tim theo ten tac pham',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                          icon: const Icon(Icons.close_rounded),
                        ),
                ),
                onChanged: (value) {
                  setState(() => _query = value);
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  FilterChip(
                    selected: _favoritesOnly,
                    label: const Text('Chi xem da gan sao'),
                    avatar: const Icon(Icons.star_outline_rounded, size: 18),
                    onSelected: (selected) {
                      setState(() => _favoritesOnly = selected);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder<List<Artwork>>(
            stream: widget.galleryController.artworksStream(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(snapshot.error.toString()),
                  ),
                );
              }

              final artworks = widget.galleryController.filterArtworks(
                snapshot.data ?? const <Artwork>[],
                query: _query,
                favoritesOnly: _favoritesOnly,
              );

              if (artworks.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Thu vien chua co tac pham phu hop. Hay tao tranh moi hoac bo loc khac.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                itemCount: artworks.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final artwork = artworks[index];

                  return Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(24),
                      onTap: () {
                        widget.onOpenArtwork(artwork);
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        artwork.title.isEmpty
                                            ? 'Tac pham chua dat ten'
                                            : artwork.title,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        'Cap nhat ${DateFormatter.shortDateTime(artwork.updatedAt)}',
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Danh dau sao',
                                  onPressed: () async {
                                    try {
                                      await widget.galleryController
                                          .toggleFavorite(artwork);
                                    } catch (error) {
                                      if (!mounted) {
                                        return;
                                      }
                                      showAppSnackBar(
                                        context,
                                        error.toString(),
                                        isError: true,
                                      );
                                    }
                                  },
                                  icon: Icon(
                                    artwork.isFavorite
                                        ? Icons.star_rounded
                                        : Icons.star_border_rounded,
                                    color: artwork.isFavorite
                                        ? const Color(0xFFEAAA08)
                                        : null,
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Xoa tac pham',
                                  onPressed: () {
                                    _confirmDelete(artwork);
                                  },
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    color: Color(0xFFB42318),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                _MetaChip(
                                  icon: Icons.layers_outlined,
                                  label: '${artwork.layerCount} layer',
                                ),
                                _MetaChip(
                                  icon: Icons.timeline_rounded,
                                  label: '${artwork.strokeCount} net ve',
                                ),
                                _MetaChip(
                                  icon: Icons.calendar_today_outlined,
                                  label: DateFormatter.compactDate(
                                    artwork.createdAt,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Align(
                              alignment: Alignment.centerRight,
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  widget.onOpenArtwork(artwork);
                                },
                                icon: const Icon(Icons.edit_outlined),
                                label: const Text('Mo va chinh sua'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _confirmDelete(Artwork artwork) async {
    final shouldDelete = await showDialog<bool>(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: const Text('Xoa tac pham'),
              content: Text(
                'Ban co chac muon xoa "${artwork.title.isEmpty ? 'Tac pham' : artwork.title}" khoi Firebase?',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Huy'),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Xoa'),
                ),
              ],
            );
          },
        ) ??
        false;

    if (!shouldDelete) {
      return;
    }

    try {
      await widget.galleryController.deleteArtwork(artwork.id);
      if (!mounted) {
        return;
      }
      showAppSnackBar(context, 'Da xoa tac pham khoi Firebase.');
    } catch (error) {
      if (!mounted) {
        return;
      }
      showAppSnackBar(
        context,
        error.toString(),
        isError: true,
      );
    }
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16),
          const SizedBox(width: 6),
          Text(label),
        ],
      ),
    );
  }
}
