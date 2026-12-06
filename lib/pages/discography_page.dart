import 'package:flutter/material.dart';

import '../models/music_models.dart';
import '../routes/app_routes.dart';
import '../services/favorites_service.dart';
import '../services/musicbrainz_api.dart';
import '../widgets/state_views.dart';

class DiscographyPage extends StatefulWidget {
  const DiscographyPage({
    super.key,
    required this.artist,
    this.api,
  });

  final Artist artist;
  final MusicBrainzApi? api;

  @override
  State<DiscographyPage> createState() => _DiscographyPageState();
}

class _DiscographyPageState extends State<DiscographyPage> {
  static const _filters = ['Semua', 'Album', 'EP', 'Single'];

  late final MusicBrainzApi _api = widget.api ?? MusicBrainzApi();
  late Future<List<ReleaseGroup>> _future;
  String _selectedType = 'Semua';

  @override
  void initState() {
    super.initState();
    _future = _api.discography(widget.artist.id);
  }

  Future<void> _reload() async {
    final next = _api.discography(widget.artist.id);
    setState(() => _future = next);
    await next;
  }

  Future<void> _toggleFavorite() async {
    final added = await FavoritesService.instance.toggleArtist(widget.artist);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            added
                ? '${widget.artist.name} disimpan ke Koleksi'
                : '${widget.artist.name} dihapus dari Koleksi',
          ),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.artist.name),
        actions: [
          ValueListenableBuilder<List<Artist>>(
            valueListenable: FavoritesService.instance.favoriteArtists,
            builder: (_, _, _) {
              final isFav = FavoritesService.instance.isArtistFavorite(
                widget.artist.id,
              );
              return IconButton(
                tooltip: isFav ? 'Hapus dari Koleksi' : 'Simpan ke Koleksi',
                icon: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? const Color(0xffff6b8b) : null,
                ),
                onPressed: _toggleFavorite,
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<List<ReleaseGroup>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingView(text: 'Memuat diskografi...');
          }
          if (snapshot.hasError) {
            return ErrorView(
              message: snapshot.error.toString(),
              onRetry: _reload,
            );
          }

          final allReleases = snapshot.data ?? const <ReleaseGroup>[];
          if (allReleases.isEmpty) {
            return const Center(child: Text('Diskografi belum tersedia.'));
          }

          final filtered = _selectedType == 'Semua'
              ? allReleases
              : allReleases
                    .where(
                      (r) =>
                          (r.primaryType ?? '').toLowerCase() ==
                          _selectedType.toLowerCase(),
                    )
                    .toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: _filters.map((type) {
                            final selected = _selectedType == type;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(type),
                                selected: selected,
                                selectedColor: const Color(0xff9b8cff),
                                backgroundColor: const Color(0xff25212f),
                                labelStyle: TextStyle(
                                  color: selected ? Colors.black : Colors.white,
                                  fontWeight: selected
                                      ? FontWeight.bold
                                      : FontWeight.w500,
                                ),
                                side: BorderSide.none,
                                onSelected: (_) =>
                                    setState(() => _selectedType = type),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xff25212f),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${filtered.length} rilisan',
                        style: const TextStyle(
                          color: Color(0xff9b8cff),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Text(
                          'Tidak ada rilisan bertipe $_selectedType.',
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _reload,
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final album = filtered[index];
                            return Card(
                              color: const Color(0xff201c2b),
                              margin: const EdgeInsets.only(bottom: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                                side: const BorderSide(
                                  color: Color(0xff2d273e),
                                ),
                              ),
                              child: ListTile(
                                leading: Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: const Color(0xff9b8cff),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.album_rounded,
                                    color: Colors.black,
                                  ),
                                ),
                                title: Text(
                                  album.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text(
                                  '${album.primaryType ?? 'Rilisan'} • ${album.firstReleaseDate?.isNotEmpty == true ? album.firstReleaseDate : 'Tanggal tidak tersedia'}',
                                ),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () => Navigator.pushNamed(
                                  context,
                                  AppRoutes.album,
                                  arguments: AlbumDetailArgs(
                                    album: album,
                                    artistName: widget.artist.name,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
