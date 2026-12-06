import 'package:flutter/material.dart';

import '../models/music_models.dart';
import '../routes/app_routes.dart';
import '../services/favorites_service.dart';

class SavedBandsPage extends StatefulWidget {
  const SavedBandsPage({
    super.key,
    this.onOpenDrawer,
    this.onSearchPressed,
  });

  final VoidCallback? onOpenDrawer;
  final VoidCallback? onSearchPressed;

  @override
  State<SavedBandsPage> createState() => _SavedBandsPageState();
}

class _SavedBandsPageState extends State<SavedBandsPage> {
  int _segment = 0;

  Future<void> _confirmClearAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Semua Koleksi?'),
        content: const Text(
          'Seluruh band dan album favorit yang tersimpan akan dihapus dari perangkat.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await FavoritesService.instance.clearAll();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Semua koleksi favorit berhasil dihapus.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _removeArtist(Artist artist) async {
    await FavoritesService.instance.toggleArtist(artist);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${artist.name} dihapus dari Koleksi'),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _removeAlbum(ReleaseGroup album) async {
    await FavoritesService.instance.toggleAlbum(album);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${album.title} dihapus dari Koleksi'),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Widget _buildEmptyState({required bool isBandTab}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xff201c2b),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xff2d273e)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 34,
                backgroundColor: const Color(0xff342c4d),
                child: Icon(
                  isBandTab ? Icons.music_note_rounded : Icons.album_rounded,
                  size: 34,
                  color: const Color(0xff9b8cff),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                isBandTab
                    ? 'Belum Ada Band Favorit'
                    : 'Belum Ada Album Favorit',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                isBandTab
                    ? 'Tekan ikon hati pada hasil pencarian band atau halaman diskografi untuk menyimpannya di sini.'
                    : 'Buka detail album lalu tekan ikon hati di kanan atas untuk menyimpannya di sini.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFFD6CFF0),
                  height: 1.4,
                ),
              ),
              if (widget.onSearchPressed != null) ...[
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: widget.onSearchPressed,
                  icon: const Icon(Icons.search),
                  label: const Text('Cari Band Sekarang'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ValueListenableBuilder<List<Artist>>(
        valueListenable: FavoritesService.instance.favoriteArtists,
        builder: (context, artists, _) {
          return ValueListenableBuilder<List<ReleaseGroup>>(
            valueListenable: FavoritesService.instance.favoriteAlbums,
            builder: (context, albums, _) {
              final hasAny = artists.isNotEmpty || albums.isNotEmpty;
              return Column(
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
                                'Koleksi Favorit',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              Text(
                                '${artists.length} band • ${albums.length} album tersimpan',
                                style: TextStyle(
                                  color: Colors.deepPurple.shade100,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (hasAny)
                          IconButton(
                            onPressed: _confirmClearAll,
                            tooltip: 'Hapus semua koleksi',
                            icon: const Icon(
                              Icons.delete_sweep_outlined,
                              color: Color(0xffff6b8b),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<int>(
                        segments: [
                          ButtonSegment<int>(
                            value: 0,
                            icon: const Icon(Icons.groups_rounded),
                            label: Text('Band (${artists.length})'),
                          ),
                          ButtonSegment<int>(
                            value: 1,
                            icon: const Icon(Icons.album_rounded),
                            label: Text('Album (${albums.length})'),
                          ),
                        ],
                        selected: {_segment},
                        onSelectionChanged: (sel) =>
                            setState(() => _segment = sel.first),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: _segment == 0
                        ? (artists.isEmpty
                              ? _buildEmptyState(isBandTab: true)
                              : ListView.builder(
                                  padding: const EdgeInsets.fromLTRB(
                                    20,
                                    4,
                                    20,
                                    20,
                                  ),
                                  itemCount: artists.length,
                                  itemBuilder: (_, i) {
                                    final artist = artists[i];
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
                                        side: const BorderSide(
                                          color: Color(0xff2d273e),
                                        ),
                                      ),
                                      child: ListTile(
                                        leading: CircleAvatar(
                                          backgroundColor: const Color(
                                            0xff342c4d,
                                          ),
                                          child: Text(
                                            artist.name
                                                .substring(0, 1)
                                                .toUpperCase(),
                                            style: const TextStyle(
                                              color: Color(0xff9b8cff),
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        title: Text(
                                          artist.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        subtitle: subtitle.isEmpty
                                            ? null
                                            : Text(subtitle),
                                        trailing: IconButton(
                                          tooltip: 'Hapus dari Koleksi',
                                          icon: const Icon(
                                            Icons.favorite,
                                            color: Color(0xffff6b8b),
                                          ),
                                          onPressed: () =>
                                              _removeArtist(artist),
                                        ),
                                        onTap: () => Navigator.pushNamed(
                                          context,
                                          AppRoutes.discography,
                                          arguments: artist,
                                        ),
                                      ),
                                    );
                                  },
                                ))
                        : (albums.isEmpty
                              ? _buildEmptyState(isBandTab: false)
                              : ListView.builder(
                                  padding: const EdgeInsets.fromLTRB(
                                    20,
                                    4,
                                    20,
                                    20,
                                  ),
                                  itemCount: albums.length,
                                  itemBuilder: (_, i) {
                                    final album = albums[i];
                                    return Card(
                                      color: const Color(0xff201c2b),
                                      margin: const EdgeInsets.only(bottom: 10),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                        side: const BorderSide(
                                          color: Color(0xff2d273e),
                                        ),
                                      ),
                                      child: ListTile(
                                        leading: Container(
                                          width: 44,
                                          height: 44,
                                          decoration: BoxDecoration(
                                            color: const Color(0xff9b8cff),
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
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
                                          '${album.primaryType ?? 'Rilisan'} • ${album.firstReleaseDate ?? 'Tanggal tidak tersedia'}',
                                        ),
                                        trailing: IconButton(
                                          tooltip: 'Hapus dari Koleksi',
                                          icon: const Icon(
                                            Icons.favorite,
                                            color: Color(0xffff6b8b),
                                          ),
                                          onPressed: () => _removeAlbum(album),
                                        ),
                                        onTap: () => Navigator.pushNamed(
                                          context,
                                          AppRoutes.album,
                                          arguments: AlbumDetailArgs(
                                            album: album,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                )),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
