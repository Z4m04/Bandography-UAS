import 'package:flutter/material.dart';

import '../models/music_models.dart';
import '../services/favorites_service.dart';
import '../services/musicbrainz_api.dart';
import '../widgets/state_views.dart';

class AlbumDetailPage extends StatefulWidget {
  const AlbumDetailPage({
    super.key,
    required this.album,
    this.artistName,
    this.api,
  });

  final ReleaseGroup album;
  final String? artistName;
  final MusicBrainzApi? api;

  @override
  State<AlbumDetailPage> createState() => _AlbumDetailPageState();
}

class _AlbumDetailPageState extends State<AlbumDetailPage> {
  late final MusicBrainzApi _api = widget.api ?? MusicBrainzApi();
  late Future<AlbumDetail> _future;

  @override
  void initState() {
    super.initState();
    _future = _api.albumDetail(widget.album);
  }

  void _reload() {
    setState(() => _future = _api.albumDetail(widget.album));
  }

  Future<void> _toggleFavorite() async {
    final added = await FavoritesService.instance.toggleAlbum(widget.album);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            added
                ? '${widget.album.title} disimpan ke Koleksi'
                : '${widget.album.title} dihapus dari Koleksi',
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
        title: const Text('Detail Album'),
        actions: [
          ValueListenableBuilder<List<ReleaseGroup>>(
            valueListenable: FavoritesService.instance.favoriteAlbums,
            builder: (_, _, _) {
              final isFav = FavoritesService.instance.isAlbumFavorite(
                widget.album.id,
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
      body: FutureBuilder<AlbumDetail>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingView(text: 'Memuat track list...');
          }
          if (snapshot.hasError) {
            return ErrorView(
              message: snapshot.error.toString(),
              onRetry: _reload,
            );
          }

          final detail = snapshot.data!;
          final dateText =
              (detail.releaseDate?.isNotEmpty == true
                  ? detail.releaseDate
                  : detail.album.firstReleaseDate) ??
              'Tanggal tidak tersedia';
          final totalDuration = detail.totalDuration;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                height: 185,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xff6b5ce7), Color(0xff9b8cff)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Icon(
                  Icons.album_rounded,
                  size: 96,
                  color: Color(0xff15131c),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                detail.album.title,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                ),
              ),
              if (widget.artistName != null && widget.artistName!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  widget.artistName!,
                  style: const TextStyle(
                    fontSize: 15,
                    color: Color(0xff9b8cff),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(
                    avatar: const Icon(
                      Icons.disc_full_outlined,
                      size: 16,
                      color: Color(0xff9b8cff),
                    ),
                    label: Text(detail.album.primaryType ?? 'Rilisan'),
                    backgroundColor: const Color(0xff25212f),
                    side: BorderSide.none,
                  ),
                  Chip(
                    avatar: const Icon(
                      Icons.calendar_today_outlined,
                      size: 16,
                      color: Color(0xff9b8cff),
                    ),
                    label: Text(dateText),
                    backgroundColor: const Color(0xff25212f),
                    side: BorderSide.none,
                  ),
                  if (detail.label != null && detail.label!.isNotEmpty)
                    Chip(
                      avatar: const Icon(
                        Icons.business_outlined,
                        size: 16,
                        color: Color(0xff9b8cff),
                      ),
                      label: Text(detail.label!),
                      backgroundColor: const Color(0xff25212f),
                      side: BorderSide.none,
                    ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Track List',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  if (detail.tracks.isNotEmpty)
                    Text(
                      totalDuration.isEmpty
                          ? '${detail.tracks.length} lagu'
                          : '${detail.tracks.length} lagu • $totalDuration',
                      style: const TextStyle(
                        color: Color(0xFFA69EC4),
                        fontSize: 13,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              if (detail.tracks.isEmpty)
                const Text('Track list belum tersedia pada data API.')
              else
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xff201c2b),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xff2d273e)),
                  ),
                  child: Column(
                    children: [
                      for (var i = 0; i < detail.tracks.length; i++) ...[
                        if (i > 0)
                          const Divider(
                            color: Color(0xff2d273e),
                            height: 1,
                            indent: 16,
                            endIndent: 16,
                          ),
                        ListTile(
                          leading: CircleAvatar(
                            radius: 16,
                            backgroundColor: const Color(0xff342c4d),
                            child: Text(
                              detail.tracks[i].number,
                              style: const TextStyle(
                                color: Color(0xff9b8cff),
                                fontWeight: FontWeight.bold,
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                          title: Text(detail.tracks[i].title),
                          trailing: Text(
                            detail.tracks[i].duration,
                            style: const TextStyle(color: Color(0xFFA69EC4)),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
