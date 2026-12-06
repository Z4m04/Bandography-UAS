import 'package:flutter/material.dart';

import '../services/favorites_service.dart';

class BandDrawer extends StatelessWidget {
  const BandDrawer({
    super.key,
    required this.currentIndex,
    required this.onSelectTab,
    required this.onQuickSearch,
  });

  final int currentIndex;
  final ValueChanged<int> onSelectTab;
  final ValueChanged<String> onQuickSearch;

  static const _quickBands = [
    'Slipknot',
    'Radiohead',
    'Linkin Park',
    'Coldplay',
  ];

  void _selectTab(BuildContext context, int index) {
    Navigator.pop(context);
    onSelectTab(index);
  }

  void _triggerQuickSearch(BuildContext context, String band) {
    Navigator.pop(context);
    onQuickSearch(band);
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: const Color(0xff15131c),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xff5b4bc4), Color(0xff9b8cff)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: const [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: Color(0xff15131c),
                  child: Icon(
                    Icons.album_rounded,
                    color: Color(0xff9b8cff),
                    size: 22,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'Bandography v2.0',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  'Pencari Diskografi & Koleksi Musik',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.search_rounded),
            title: const Text('Cari Band'),
            selected: currentIndex == 0,
            selectedColor: const Color(0xff9b8cff),
            onTap: () => _selectTab(context, 0),
          ),
          ListTile(
            leading: const Icon(Icons.explore_outlined),
            title: const Text('Jelajah Genre'),
            selected: currentIndex == 1,
            selectedColor: const Color(0xff9b8cff),
            onTap: () => _selectTab(context, 1),
          ),
          ValueListenableBuilder<int>(
            valueListenable: FavoritesService.instance.totalCount,
            builder: (_, total, _) => ListTile(
              leading: const Icon(Icons.bookmarks_outlined),
              title: const Text('Koleksi Favorit'),
              trailing: total > 0 ? Badge(label: Text('$total')) : null,
              selected: currentIndex == 2,
              selectedColor: const Color(0xff9b8cff),
              onTap: () => _selectTab(context, 2),
            ),
          ),
          const Divider(color: Color(0xFF2D273E)),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text(
              'Band Populer',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Color(0xFFA69EC4),
              ),
            ),
          ),
          for (final band in _quickBands)
            ListTile(
              leading: const Icon(Icons.music_note_rounded, size: 20),
              title: Text(band),
              onTap: () => _triggerQuickSearch(context, band),
            ),
          const Divider(color: Color(0xFF2D273E)),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Tentang Aplikasi'),
            onTap: () {
              Navigator.pop(context);
              showAboutDialog(
                context: context,
                applicationName: 'Bandography',
                applicationVersion: 'v2.0.0 (UAS)',
                applicationIcon: const CircleAvatar(
                  backgroundColor: Color(0xff9b8cff),
                  child: Icon(Icons.album_rounded, color: Colors.black),
                ),
                children: const [
                  Text(
                    'Aplikasi pencari diskografi band berbasis Flutter dan MusicBrainz API dengan fitur Jelajah Genre, Koleksi Favorit lokal, serta sistem navigasi lengkap (NavigationBar, Drawer, dan Named Routes).',
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Pengembang: Ahmad Zamroni (240605110216)\nJurusan Teknik Informatika — UIN Maulana Malik Ibrahim Malang',
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
