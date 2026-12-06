import 'package:flutter/material.dart';

import '../services/favorites_service.dart';
import '../services/musicbrainz_api.dart';
import '../widgets/band_drawer.dart';
import 'explore_genre_page.dart';
import 'home_page.dart';
import 'saved_bands_page.dart';

class MainShellPage extends StatefulWidget {
  const MainShellPage({
    super.key,
    this.initialIndex = 0,
    this.api,
  });

  final int initialIndex;
  final MusicBrainzApi? api;

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey<HomePageState> _homeKey = GlobalKey<HomePageState>();
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, 2);
  }

  void _openDrawer() {
    _scaffoldKey.currentState?.openDrawer();
  }

  void _selectTab(int index) {
    if (_currentIndex == index) return;
    setState(() => _currentIndex = index);
  }

  void _quickSearchBand(String band) {
    setState(() => _currentIndex = 0);
    _homeKey.currentState?.searchFor(band);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: BandDrawer(
        currentIndex: _currentIndex,
        onSelectTab: _selectTab,
        onQuickSearch: _quickSearchBand,
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          HomePage(
            key: _homeKey,
            onOpenDrawer: _openDrawer,
            api: widget.api,
          ),
          ExploreGenrePage(
            onOpenDrawer: _openDrawer,
            api: widget.api,
          ),
          SavedBandsPage(
            onOpenDrawer: _openDrawer,
            onSearchPressed: () => _selectTab(0),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        backgroundColor: const Color(0xff1d1a26),
        indicatorColor: const Color(0xff342c4d),
        onDestinationSelected: _selectTab,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.search_outlined),
            selectedIcon: Icon(Icons.search, color: Color(0xff9b8cff)),
            label: 'Cari',
          ),
          const NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore, color: Color(0xff9b8cff)),
            label: 'Jelajah',
          ),
          NavigationDestination(
            icon: ValueListenableBuilder<int>(
              valueListenable: FavoritesService.instance.totalCount,
              builder: (_, total, _) => Badge(
                isLabelVisible: total > 0,
                label: Text('$total'),
                child: const Icon(Icons.bookmarks_outlined),
              ),
            ),
            selectedIcon: ValueListenableBuilder<int>(
              valueListenable: FavoritesService.instance.totalCount,
              builder: (_, total, _) => Badge(
                isLabelVisible: total > 0,
                label: Text('$total'),
                child: const Icon(Icons.bookmarks, color: Color(0xff9b8cff)),
              ),
            ),
            label: 'Koleksi',
          ),
        ],
      ),
    );
  }
}
