import 'package:flutter/material.dart';

import '../models/music_models.dart';
import '../routes/app_routes.dart';
import '../services/favorites_service.dart';
import '../services/musicbrainz_api.dart';
import '../widgets/state_views.dart';

class ExploreGenrePage extends StatefulWidget {
  const ExploreGenrePage({super.key, this.onOpenDrawer, this.api});

  final VoidCallback? onOpenDrawer;
  final MusicBrainzApi? api;

  @override
  State<ExploreGenrePage> createState() => _ExploreGenrePageState();
}

class _ExploreGenrePageState extends State<ExploreGenrePage> {
  static const _genres = [
    ('Rock', 'rock', false),
    ('Metal', 'metal', false),
    ('Pop', 'pop', false),
    ('Indie', 'indie', false),
    ('Jazz', 'jazz', false),
    ('Punk', 'punk', false),
    ('Alternative', 'alternative', false),
    ('Electronic', 'electronic', false),
    ('Band Indonesia', 'ID', true),
  ];

  late final MusicBrainzApi _api = widget.api ?? MusicBrainzApi();
  int _selectedIdx = 0;
  late Future<List<Artist>> _future;

  @override
  void initState() {
    super.initState();
    _future = _loadGenre(0);
  }

  Future<List<Artist>> _loadGenre(int idx) {
    final (_, query, isCountry) = _genres[idx];
    return isCountry ? _api.searchByCountry(query) : _api.searchByTag(query);
  }

  void _selectGenre(int idx) {
    if (_selectedIdx == idx) return;
    setState(() {
      _selectedIdx = idx;
      _future = _loadGenre(idx);
    });
  }

  Future<void> _reload() async {
    final next = _loadGenre(_selectedIdx);
    setState(() => _future = next);
    await next;
  }

  Future<void> _toggleArtist(Artist artist) async {
    final added = await FavoritesService.instance.toggleArtist(artist);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            added
                ? '${artist.name} disimpan ke Koleksi'
                : '${artist.name} dihapus dari Koleksi',
          ),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final activeLabel = _genres[_selectedIdx].$1;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Row(
              children: [
                if (widget.onOpenDrawer != null) ...[
                  IconButton(
                    onPressed: widget.onOpenDrawer,
                    tooltip: 'Buka menu navigasi',
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xff25212f),
                    ),
                    icon: const Icon(Icons.menu_rounded),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Jelajah Genre',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        'Temukan band berdasarkan aliran musik atau negara.',
                        style: TextStyle(
                          color: Colors.deepPurple.shade100,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 46,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemCount: _genres.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final label = _genres[i].$1;
                final selected = _selectedIdx == i;
                return ChoiceChip(
                  label: Text(label),
                  selected: selected,
                  selectedColor: const Color(0xff9b8cff),
                  backgroundColor: const Color(0xff25212f),
                  labelStyle: TextStyle(
                    color: selected ? Colors.black : Colors.white,
                    fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                  ),
                  side: BorderSide.none,
                  onSelected: (_) => _selectGenre(i),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: FutureBuilder<List<Artist>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return LoadingView(
                    text: 'Memuat band $activeLabel...',
                  );
                }
                if (snapshot.hasError) {
                  return ErrorView(
                    message: snapshot.error.toString(),
                    onRetry: _reload,
                  );
                }

                final artists = snapshot.data ?? const <Artist>[];
                if (artists.isEmpty) {
                  return const Center(
                    child: Text('Belum ada band untuk kategori ini.'),
                  );
                }

                return RefreshIndicator(
                  onRefresh: _reload,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                    itemCount: artists.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xff342c4d), Color(0xff241f35)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: const Color(0xff4a3f6e),
                            ),
                          ),
                          child: Row(
                            children: [
                              const CircleAvatar(
                                backgroundColor: Color(0xff9b8cff),
                                child: Icon(
                                  Icons.graphic_eq_rounded,
                                  color: Colors.black,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Kategori: $activeLabel',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 15,
                                      ),
                                    ),
                                    Text(
                                      'Menampilkan ${artists.length} musisi/band teratas',
                                      style: const TextStyle(
                                        color: Color(0xFFD6CFF0),
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      final artist = artists[index - 1];
                      final subtitle = [
                        artist.type,
                        artist.country,
                        artist.disambiguation,
                      ]
                          .whereType<String>()
                          .where((v) => v.isNotEmpty)
                          .join(' • ');

                      return Card(
                        color: const Color(0xff201c2b),
                        margin: const EdgeInsets.only(bottom: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: const BorderSide(color: Color(0xff2d273e)),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          leading: CircleAvatar(
                            backgroundColor: const Color(0xff342c4d),
                            child: Text(
                              artist.name.substring(0, 1).toUpperCase(),
                              style: const TextStyle(
                                color: Color(0xff9b8cff),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(
                            artist.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: subtitle.isEmpty ? null : Text(subtitle),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ValueListenableBuilder<List<Artist>>(
                                valueListenable:
                                    FavoritesService.instance.favoriteArtists,
                                builder: (_, _, _) {
                                  final isFav = FavoritesService.instance
                                      .isArtistFavorite(artist.id);
                                  return IconButton(
                                    tooltip: isFav
                                        ? 'Hapus dari Koleksi'
                                        : 'Simpan ke Koleksi',
                                    icon: Icon(
                                      isFav
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      color: isFav
                                          ? const Color(0xffff6b8b)
                                          : const Color(0xff9e95bc),
                                    ),
                                    onPressed: () => _toggleArtist(artist),
                                  );
                                },
                              ),
                              const Icon(Icons.chevron_right),
                            ],
                          ),
                          onTap: () => Navigator.pushNamed(
                            context,
                            AppRoutes.discography,
                            arguments: artist,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
