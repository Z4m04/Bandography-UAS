import 'package:flutter/material.dart';

import '../models/music_models.dart';
import '../pages/album_detail_page.dart';
import '../pages/discography_page.dart';
import '../pages/main_shell_page.dart';

class AlbumDetailArgs {
  const AlbumDetailArgs({required this.album, this.artistName});

  final ReleaseGroup album;
  final String? artistName;
}

class AppRoutes {
  AppRoutes._();

  static const String home = '/';
  static const String explore = '/explore';
  static const String saved = '/saved';
  static const String discography = '/discography';
  static const String album = '/album';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case home:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const MainShellPage(initialIndex: 0),
        );
      case explore:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const MainShellPage(initialIndex: 1),
        );
      case saved:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const MainShellPage(initialIndex: 2),
        );
      case discography:
        if (settings.arguments is Artist) {
          final artist = settings.arguments! as Artist;
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => DiscographyPage(artist: artist),
          );
        }
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const MainShellPage(initialIndex: 0),
        );
      case album:
        if (settings.arguments is AlbumDetailArgs) {
          final args = settings.arguments! as AlbumDetailArgs;
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => AlbumDetailPage(
              album: args.album,
              artistName: args.artistName,
            ),
          );
        }
        if (settings.arguments is ReleaseGroup) {
          final release = settings.arguments! as ReleaseGroup;
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => AlbumDetailPage(album: release),
          );
        }
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const MainShellPage(initialIndex: 0),
        );
      default:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const MainShellPage(initialIndex: 0),
        );
    }
  }
}
