import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/music_models.dart';

class FavoritesService {
  FavoritesService._();

  static final FavoritesService instance = FavoritesService._();
  static const String _artistsKey = 'bandography_fav_artists_v2';
  static const String _albumsKey = 'bandography_fav_albums_v2';

  final ValueNotifier<List<Artist>> favoriteArtists =
      ValueNotifier<List<Artist>>([]);
  final ValueNotifier<List<ReleaseGroup>> favoriteAlbums =
      ValueNotifier<List<ReleaseGroup>>([]);
  final ValueNotifier<int> totalCount = ValueNotifier<int>(0);

  void _syncTotal() {
    totalCount.value =
        favoriteArtists.value.length + favoriteAlbums.value.length;
  }

  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawArtists = prefs.getString(_artistsKey);
      if (rawArtists != null && rawArtists.isNotEmpty) {
        final list = jsonDecode(rawArtists) as List<dynamic>;
        favoriteArtists.value = list
            .whereType<Map<String, dynamic>>()
            .map(Artist.fromJson)
            .where((a) => a.id.isNotEmpty)
            .toList();
      } else {
        favoriteArtists.value = const [];
      }

      final rawAlbums = prefs.getString(_albumsKey);
      if (rawAlbums != null && rawAlbums.isNotEmpty) {
        final list = jsonDecode(rawAlbums) as List<dynamic>;
        favoriteAlbums.value = list
            .whereType<Map<String, dynamic>>()
            .map(ReleaseGroup.fromJson)
            .where((a) => a.id.isNotEmpty)
            .toList();
      } else {
        favoriteAlbums.value = const [];
      }
    } catch (_) {
      favoriteArtists.value = const [];
      favoriteAlbums.value = const [];
    }
    _syncTotal();
  }

  bool isArtistFavorite(String id) =>
      favoriteArtists.value.any((a) => a.id == id);

  bool isAlbumFavorite(String id) =>
      favoriteAlbums.value.any((a) => a.id == id);

  Future<bool> toggleArtist(Artist artist) async {
    final current = List<Artist>.from(favoriteArtists.value);
    final idx = current.indexWhere((a) => a.id == artist.id);
    final bool added;
    if (idx >= 0) {
      current.removeAt(idx);
      added = false;
    } else {
      current.insert(0, artist);
      added = true;
    }
    favoriteArtists.value = List<Artist>.unmodifiable(current);
    _syncTotal();
    await _persistArtists(current);
    return added;
  }

  Future<bool> toggleAlbum(ReleaseGroup album) async {
    final current = List<ReleaseGroup>.from(favoriteAlbums.value);
    final idx = current.indexWhere((a) => a.id == album.id);
    final bool added;
    if (idx >= 0) {
      current.removeAt(idx);
      added = false;
    } else {
      current.insert(0, album);
      added = true;
    }
    favoriteAlbums.value = List<ReleaseGroup>.unmodifiable(current);
    _syncTotal();
    await _persistAlbums(current);
    return added;
  }

  Future<void> clearAll() async {
    favoriteArtists.value = const [];
    favoriteAlbums.value = const [];
    _syncTotal();
    await _persistArtists(const []);
    await _persistAlbums(const []);
  }

  @visibleForTesting
  void resetForTest() {
    favoriteArtists.value = const [];
    favoriteAlbums.value = const [];
    _syncTotal();
  }

  Future<void> _persistArtists(List<Artist> items) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _artistsKey,
        jsonEncode(items.map((a) => a.toJson()).toList()),
      );
    } catch (_) {}
  }

  Future<void> _persistAlbums(List<ReleaseGroup> items) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _albumsKey,
        jsonEncode(items.map((a) => a.toJson()).toList()),
      );
    } catch (_) {}
  }
}
