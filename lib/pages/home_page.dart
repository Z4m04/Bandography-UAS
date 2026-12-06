import 'dart:async';

import 'package:flutter/material.dart';

import '../models/music_models.dart';
import '../routes/app_routes.dart';
import '../services/favorites_service.dart';
import '../services/musicbrainz_api.dart';
import '../widgets/state_views.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, this.onOpenDrawer, this.api});

  final VoidCallback? onOpenDrawer;
  final MusicBrainzApi? api;

  @override
  State<HomePage> createState() => HomePageState();
}

class HomePageState extends State<HomePage> {
  final TextEditingController _query = TextEditingController();
  late final MusicBrainzApi _api = widget.api ?? MusicBrainzApi();
  Future<List<Artist>>? _results;
  Timer? _searchDelay;
  String _textValue = '';

  void searchFor(String term) {
    _searchDelay?.cancel();
    _query.text = term;
    _textValue = term;
    _search();
  }

  void _search() {
    final text = _query.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _results = _api.searchArtists(text);
    });
  }

  void _searchWhenTyping(String value) {
    setState(() => _textValue = value);
    _searchDelay?.cancel();
    if (value.trim().length < 2) return;
    _searchDelay = Timer(const Duration(milliseconds: 700), _search);
  }

  void _clearSearch() {
    _searchDelay?.cancel();
    _query.clear();
    setState(() {
      _textValue = '';
      _results = null;
    });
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
  void dispose() {
    _searchDelay?.cancel();
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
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
                      'Bandography',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      'Temukan diskografi band favoritmu.',
                      style: TextStyle(color: Colors.deepPurple.shade100),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _query,
            textInputAction: TextInputAction.search,
            onChanged: _searchWhenTyping,
            onSubmitted: (_) => _search(),
            decoration: InputDecoration(
              hintText: 'Cari band atau musisi...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_textValue.isNotEmpty)
                    IconButton(
                      onPressed: _clearSearch,
                      tooltip: 'Hapus kata kunci',
                      icon: const Icon(Icons.close),
                    ),
                  IconButton(
                    onPressed: _search,
                    tooltip: 'Cari band',
                    icon: const Icon(Icons.arrow_forward),
                  ),
                ],
              ),
              filled: true,
              fillColor: const Color(0xff25212f),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _results == null
                ? _Welcome(onPickBand: searchFor)
                : FutureBuilder<List<Artist>>(
                    future: _results,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const LoadingView();
                      }
                      if (snapshot.hasError) {
                        return ErrorView(
                          message: snapshot.error.toString(),
                          onRetry: _search,
                        );
                      }
                      final artists = snapshot.data ?? const <Artist>[];
                      if (artists.isEmpty) {
                        return const Center(
                          child: Text('Band tidak ditemukan.'),
                        );
                      }
                      return ListView.separated(
                        padding: const EdgeInsets.only(bottom: 20),
                        itemCount: artists.length,
                        separatorBuilder: (_, _) => const Divider(
                          color: Color(0xFF2B253A),
                          height: 1,
                        ),
                        itemBuilder: (context, index) {
                          final artist = artists[index];
                          final subtitle = [
                            artist.type,
                            artist.country,
                            artist.disambiguation,
                          ]
                              .whereType<String>()
                              .where((v) => v.isNotEmpty)
                              .join(' • ');

                          return ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 6,
                              horizontal: 4,
                            ),
                            leading: CircleAvatar(
                              backgroundColor: const Color(0xff2c2540),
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
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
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
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    ),
  );
}

class _Welcome extends StatelessWidget {
  const _Welcome({required this.onPickBand});

  final ValueChanged<String> onPickBand;

  static const _suggestions = [
    'Slipknot',
    'Radiohead',
    'Linkin Park',
    'Dewa 19',
  ];

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.album_rounded, size: 76, color: Color(0xff9b8cff)),
          const SizedBox(height: 16),
          const Text(
            'Cari band untuk melihat\ndiskografi dan track list.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 18),
          const Text(
            'Atau coba pencarian cepat:',
            style: TextStyle(fontSize: 12.5, color: Color(0xFFA69EC4)),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: _suggestions
                .map(
                  (band) => ActionChip(
                    avatar: const Icon(
                      Icons.music_note,
                      size: 16,
                      color: Color(0xff9b8cff),
                    ),
                    label: Text(band),
                    backgroundColor: const Color(0xff25212f),
                    side: const BorderSide(color: Color(0xff352e47)),
                    onPressed: () => onPickBand(band),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    ),
  );
}
