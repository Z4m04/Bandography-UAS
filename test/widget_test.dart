import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bandography_uas/models/music_models.dart';
import 'package:bandography_uas/pages/discography_page.dart';
import 'package:bandography_uas/pages/main_shell_page.dart';
import 'package:bandography_uas/routes/app_routes.dart';
import 'package:bandography_uas/services/favorites_service.dart';
import 'package:bandography_uas/services/musicbrainz_api.dart';

class FakeMusicBrainzApi extends MusicBrainzApi {
  @override
  Future<List<Artist>> searchArtists(String query) async => const [
    Artist(
      id: 'a466c2a2-6517-42fb-a160-1087c3bafd9f',
      name: 'Slipknot',
      country: 'US',
      type: 'Group',
      disambiguation: 'Iowa heavy metal band',
    ),
  ];

  @override
  Future<List<Artist>> searchByTag(String tag) async => const [
    Artist(
      id: 'b10bbbfc-cf9e-42e0-be17-e2c3e1d2600d',
      name: 'The Beatles',
      country: 'GB',
      type: 'Group',
    ),
    Artist(
      id: 'a74b1b7f-71a5-4011-9441-d0b5e4122711',
      name: 'Radiohead',
      country: 'GB',
      type: 'Group',
    ),
  ];

  @override
  Future<List<Artist>> searchByCountry(String countryCode) async => const [
    Artist(
      id: 'id-dewa-19',
      name: 'Dewa 19',
      country: 'ID',
      type: 'Group',
    ),
  ];

  @override
  Future<List<ReleaseGroup>> discography(String artistId) async => const [
    ReleaseGroup(
      id: 'rg-1',
      title: 'Iowa',
      firstReleaseDate: '2001-08-28',
      primaryType: 'Album',
    ),
    ReleaseGroup(
      id: 'rg-2',
      title: 'Duality',
      firstReleaseDate: '2004-05-04',
      primaryType: 'Single',
    ),
  ];

  @override
  Future<AlbumDetail> albumDetail(ReleaseGroup album) async => AlbumDetail(
    album: album,
    releaseDate: '2001-08-28',
    label: 'Roadrunner Records',
    tracks: const [
      Track(number: '1', title: '(515)', lengthMs: 59000),
      Track(number: '2', title: 'People = Shit', lengthMs: 215000),
    ],
  );
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    FavoritesService.instance.resetForTest();
    await FavoritesService.instance.init();
  });

  test('FavoritesService menyimpan band & album secara persisten', () async {
    const artist = Artist(id: 'art-1', name: 'Slipknot', country: 'US');
    const album = ReleaseGroup(
      id: 'alb-1',
      title: 'Iowa',
      firstReleaseDate: '2001-08-28',
      primaryType: 'Album',
    );

    expect(FavoritesService.instance.totalCount.value, 0);

    await FavoritesService.instance.toggleArtist(artist);
    await FavoritesService.instance.toggleAlbum(album);
    expect(FavoritesService.instance.isArtistFavorite('art-1'), isTrue);
    expect(FavoritesService.instance.isAlbumFavorite('alb-1'), isTrue);
    expect(FavoritesService.instance.totalCount.value, 2);

    // Simulasi restart aplikasi dengan init() ulang.
    FavoritesService.instance.resetForTest();
    await FavoritesService.instance.init();
    expect(FavoritesService.instance.isArtistFavorite('art-1'), isTrue);
    expect(FavoritesService.instance.isAlbumFavorite('alb-1'), isTrue);
    expect(FavoritesService.instance.totalCount.value, 2);

    await FavoritesService.instance.clearAll();
    expect(FavoritesService.instance.totalCount.value, 0);
  });

  test('AppRoutes.onGenerateRoute memetakan semua named routes', () {
    for (final name in [
      AppRoutes.home,
      AppRoutes.explore,
      AppRoutes.saved,
    ]) {
      final route = AppRoutes.onGenerateRoute(RouteSettings(name: name));
      expect(route, isA<MaterialPageRoute<void>>());
    }

    final discoRoute = AppRoutes.onGenerateRoute(
      const RouteSettings(
        name: AppRoutes.discography,
        arguments: Artist(id: 'art-1', name: 'Slipknot'),
      ),
    );
    expect(discoRoute, isA<MaterialPageRoute<void>>());

    final albumRoute = AppRoutes.onGenerateRoute(
      const RouteSettings(
        name: AppRoutes.album,
        arguments: AlbumDetailArgs(
          album: ReleaseGroup(id: 'alb-1', title: 'Iowa'),
          artistName: 'Slipknot',
        ),
      ),
    );
    expect(albumRoute, isA<MaterialPageRoute<void>>());
  });

  testWidgets('NavigationBar, Drawer, Jelajah Genre, dan Koleksi berjalan lancar', (
    WidgetTester tester,
  ) async {
    final fakeApi = FakeMusicBrainzApi();

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(useMaterial3: true, brightness: Brightness.dark),
        home: MainShellPage(api: fakeApi),
      ),
    );
    await tester.pumpAndSettle();

    // Beranda tampil dengan 3 tab NavigationBar.
    expect(find.text('Bandography'), findsOneWidget);
    expect(find.text('Cari'), findsOneWidget);
    expect(find.text('Jelajah'), findsOneWidget);
    expect(find.text('Koleksi'), findsOneWidget);

    // Buka Navigation Drawer.
    await tester.tap(find.byTooltip('Buka menu navigasi').first);
    await tester.pumpAndSettle();
    expect(find.text('Bandography v2.0'), findsOneWidget);
    expect(find.text('Band Populer'), findsOneWidget);

    // Pindah ke tab Jelajah Genre melalui Drawer.
    await tester.tap(find.text('Jelajah Genre'));
    await tester.pumpAndSettle();
    expect(find.text('Kategori: Rock'), findsOneWidget);
    expect(find.text('The Beatles'), findsOneWidget);

    // Simpan salah satu band ke Koleksi Favorit.
    await tester.tap(find.byIcon(Icons.favorite_border).first);
    await tester.pumpAndSettle();

    // Buka tab Koleksi dan pastikan band tersimpan tampil.
    await tester.tap(find.text('Koleksi').last);
    await tester.pumpAndSettle();
    expect(find.text('Koleksi Favorit'), findsOneWidget);
    expect(find.text('1 band • 0 album tersimpan'), findsOneWidget);
    expect(find.text('The Beatles'), findsAtLeastNWidgets(1));
  });

  testWidgets('DiscographyPage menyaring rilisan berdasarkan tipe', (
    WidgetTester tester,
  ) async {
    final fakeApi = FakeMusicBrainzApi();
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(useMaterial3: true, brightness: Brightness.dark),
        home: DiscographyPage(
          artist: const Artist(id: 'art-1', name: 'Slipknot'),
          api: fakeApi,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Iowa'), findsOneWidget);
    expect(find.text('Duality'), findsOneWidget);
    expect(find.text('2 rilisan'), findsOneWidget);

    await tester.tap(find.text('Single'));
    await tester.pumpAndSettle();
    expect(find.text('Iowa'), findsNothing);
    expect(find.text('Duality'), findsOneWidget);
    expect(find.text('1 rilisan'), findsOneWidget);
  });
}
