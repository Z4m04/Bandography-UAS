import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/music_models.dart';

class MusicBrainzApi {
  MusicBrainzApi({this.client});

  static const _base = 'https://musicbrainz.org/ws/2';
  static const _variousArtistsId = '89ad4ac3-39f7-470e-963a-56509c546377';
  static DateTime? _lastRequest;

  final http.Client? client;

  Future<Map<String, dynamic>> _get(
    String path, [
    Map<String, String>? query,
    int attempt = 0,
  ]) async {
    if (client == null) {
      final last = _lastRequest;
      if (last != null) {
        final wait =
            const Duration(seconds: 1) - DateTime.now().difference(last);
        if (!wait.isNegative) {
          await Future.delayed(wait);
        }
      }
    }

    final uri = Uri.parse('$_base/$path').replace(
      queryParameters: {...?query, 'fmt': 'json'},
    );
    final activeClient = client ?? http.Client();
    final headers = <String, String>{
      'Accept': 'application/json',
      if (!kIsWeb) 'User-Agent': 'Bandography/2.0 (Flutter UAS project)',
    };

    try {
      _lastRequest = DateTime.now();
      final response = await activeClient
          .get(uri, headers: headers)
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 503 && attempt < 2) {
        await Future.delayed(Duration(seconds: attempt + 2));
        return await _get(path, query, attempt + 1);
      }
      if (response.statusCode != 200) {
        throw Exception('Server mengembalikan status ${response.statusCode}.');
      }
      return jsonDecode(response.body) as Map<String, dynamic>;
    } on TimeoutException {
      throw Exception(
        'Permintaan ke MusicBrainz melebihi batas waktu. Coba lagi.',
      );
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception(
        'Tidak dapat terhubung ke MusicBrainz. Periksa koneksi internet.',
      );
    } finally {
      if (client == null) {
        activeClient.close();
      }
    }
  }

  Future<List<Artist>> searchArtists(String query) async {
    final json = await _get('artist', {'query': query, 'limit': '20'});
    return ((json['artists'] as List<dynamic>?) ?? [])
        .map((e) => Artist.fromJson(e as Map<String, dynamic>))
        .where((a) => a.id.isNotEmpty && a.name.isNotEmpty)
        .toList();
  }

  Future<List<Artist>> searchByTag(String tag) async {
    final json = await _get('artist', {'query': 'tag:$tag', 'limit': '20'});
    return ((json['artists'] as List<dynamic>?) ?? [])
        .map((e) => Artist.fromJson(e as Map<String, dynamic>))
        .where((a) => a.id.isNotEmpty && a.id != _variousArtistsId)
        .toList();
  }

  Future<List<Artist>> searchByCountry(String countryCode) async {
    final json = await _get(
      'artist',
      {'query': 'country:$countryCode', 'limit': '20'},
    );
    return ((json['artists'] as List<dynamic>?) ?? [])
        .map((e) => Artist.fromJson(e as Map<String, dynamic>))
        .where((a) => a.id.isNotEmpty && a.id != _variousArtistsId)
        .toList();
  }

  Future<List<ReleaseGroup>> discography(String artistId) async {
    final json = await _get('release-group', {
      'artist': artistId,
      'limit': '100',
      'type': 'album|ep|single',
    });
    final list = ((json['release-groups'] as List<dynamic>?) ?? [])
        .map((e) => ReleaseGroup.fromJson(e as Map<String, dynamic>))
        .toList();
    list.sort(
      (a, b) => (a.firstReleaseDate ?? '9999').compareTo(
        b.firstReleaseDate ?? '9999',
      ),
    );
    return list;
  }

  Future<AlbumDetail> albumDetail(ReleaseGroup album) async {
    final group = await _get('release-group/${album.id}', {'inc': 'releases'});
    final releases = (group['releases'] as List<dynamic>?) ?? [];
    if (releases.isEmpty) {
      return AlbumDetail(album: album, tracks: const []);
    }
    final release = releases.first as Map<String, dynamic>;
    final json = await _get(
      'release/${release['id']}',
      {'inc': 'recordings+labels'},
    );
    final tracks = ((json['media'] as List<dynamic>?) ?? [])
        .expand((m) => ((m as Map<String, dynamic>)['tracks'] as List<dynamic>?) ?? [])
        .map((t) => Track.fromJson(t as Map<String, dynamic>))
        .toList();
    final labels = (json['label-info'] as List<dynamic>?) ?? [];
    final label = labels.isEmpty
        ? null
        : (labels.first as Map<String, dynamic>)['label']?['name']?.toString();
    return AlbumDetail(
      album: album,
      tracks: tracks,
      releaseDate: json['date']?.toString(),
      label: label,
    );
  }
}
