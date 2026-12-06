# Bandography v2.0 (UAS Mobile Programming Praktikum)

**Bandography v2.0** adalah pengembangan lanjutan (UAS) dari aplikasi pencarian band dan diskografi musik berbasis Flutter dan Dart dengan sumber data dinamis dari **MusicBrainz Web Service API**. Proyek ini disusun pada folder dan repositori Git baru (`Bandography-UAS`) agar repositori UTS sebelumnya (`MobileProgramming`) tidak tertimpa.

## Apa yang Ditambahkan, Dikembangkan, dan Di-improve (UTS -> UAS)

| Kategori | Komponen | Rincian Perubahan |
| :--- | :--- | :--- |
| **Ditambahkan** | **UI Baru #1: `ExploreGenrePage`** | Halaman **Jelajah Genre** untuk menelusuri band berdasarkan genre (`Rock`, `Metal`, `Pop`, `Indie`, `Jazz`, `Punk`, `Alternative`, `Electronic`) maupun asal negara (`Band Indonesia`), lengkap dengan tombol simpan favorit cepat. |
| **Ditambahkan** | **UI Baru #2: `SavedBandsPage`** | Halaman **Koleksi Favorit** dengan `SegmentedButton` (*Band* dan *Album*) yang tersimpan secara lokal melalui `SharedPreferences`, dilengkapi *empty state* interaktif dan dialog konfirmasi *Hapus Semua*. |
| **Ditambahkan** | **Sistem Navigasi 3 Lapis** | 1. **Material 3 `NavigationBar`** pada `MainShellPage` (`Cari`, `Jelajah`, `Koleksi`) dengan `IndexedStack` dan `Badge` total koleksi secara *real-time*.<br>2. **`BandDrawer`** (*Navigation Drawer*) dengan pintasan tab, *Band Populer* (*quick search*), dan dialog *Tentang Aplikasi*.<br>3. **Centralized Named Routes** (`AppRoutes` & `AlbumDetailArgs`) untuk rute `/`, `/explore`, `/saved`, `/discography`, dan `/album`. |
| **Ditambahkan** | **`FavoritesService`** | Layanan reaktif berbasis `ValueNotifier` dan `SharedPreferences` untuk mengelola koleksi band dan album favorit secara persisten. |
| **Dikembangkan** | **Layanan `MusicBrainzApi` & Model** | Migrasi dari `dart:io` `HttpClient` ke `package:http` (mendukung Android & Web dengan pengaturan header `User-Agent` khusus non-web), *timeout* 15 detik, serta method baru `searchByTag()` dan `searchByCountry()`. Ditambahkan juga `toJson()` dan `totalDuration` pada `music_models.dart`. |
| **Di-improve** | **UX Halaman Eksisting** | `HomePage` (tombol Drawer, tombol hapus input, chip saran band cepat, ikon favorit); `DiscographyPage` (filter tipe `Semua/Album/EP/Single`, badge jumlah rilisan, favorit band, `RefreshIndicator`); `AlbumDetailPage` (favorit album, *chip* metadata, total durasi & jumlah lagu, kartu daftar lagu). |
| **Di-improve** | **Pengujian Otomatis** | Menulis 4 unit & widget test pada `test/widget_test.dart` untuk `FavoritesService`, `AppRoutes`, `NavigationBar`, `Drawer`, `ExploreGenrePage`, `SavedBandsPage`, dan filter `DiscographyPage`. |

## Daftar Halaman & Rute Navigasi

- `/` (`AppRoutes.home`): `MainShellPage` tab **Cari** (`HomePage`)
- `/explore` (`AppRoutes.explore`): `MainShellPage` tab **Jelajah** (`ExploreGenrePage`)
- `/saved` (`AppRoutes.saved`): `MainShellPage` tab **Koleksi** (`SavedBandsPage`)
- `/discography` (`AppRoutes.discography`): `DiscographyPage` (daftar rilisan band dengan filter tipe)
- `/album` (`AppRoutes.album`): `AlbumDetailPage` (metadata album & *track list* lengkap)

## Endpoint MusicBrainz API

- `GET /ws/2/artist?query=...&limit=20&fmt=json` — pencarian band/musisi berdasarkan nama
- `GET /ws/2/artist?query=tag:{genre}&limit=20&fmt=json` — eksplorasi band berdasarkan genre *(Baru di UAS)*
- `GET /ws/2/artist?query=country:ID&limit=20&fmt=json` — eksplorasi band asal Indonesia *(Baru di UAS)*
- `GET /ws/2/release-group?artist={id}&limit=100&type=album|ep|single&fmt=json` — diskografi band
- `GET /ws/2/release-group/{id}?inc=releases&fmt=json` dan `GET /ws/2/release/{id}?inc=recordings+labels&fmt=json` — detail rilisan & *track list*

## Struktur Project

```text
lib/
├── main.dart                       # [Di-improve] async init FavoritesService + onGenerateRoute
├── models/
│   └── music_models.dart           # [Dikembangkan] toJson() & totalDuration
├── pages/
│   ├── main_shell_page.dart        # [Baru] Shell NavigationBar + Drawer + IndexedStack
│   ├── home_page.dart              # [Di-improve] Drawer, quick search chips, favorit
│   ├── explore_genre_page.dart     # [Baru] UI Jelajah Genre & Band Indonesia
│   ├── saved_bands_page.dart       # [Baru] UI Koleksi Favorit (Band & Album)
│   ├── discography_page.dart       # [Di-improve] Filter tipe rilisan, favorit, refresh
│   └── album_detail_page.dart      # [Di-improve] Favorit album, metadata chips, total durasi
├── routes/
│   └── app_routes.dart             # [Baru] Named routes & AlbumDetailArgs
├── services/
│   ├── musicbrainz_api.dart        # [Dikembangkan] package:http, searchByTag, searchByCountry
│   └── favorites_service.dart      # [Baru] State & persistensi SharedPreferences
└── widgets/
    ├── band_drawer.dart            # [Baru] Navigation Drawer Material 3
    └── state_views.dart            # [Di-improve] LoadingView & ErrorView
```

## Cara Menjalankan & Menguji

1. Pastikan Flutter SDK telah terpasang.
2. Clone repositori baru ini:
   ```bash
   git clone <url-repositori-uas-baru>
   cd Bandography_UAS
   ```
3. Ambil dependensi:
   ```bash
   flutter pub get
   ```
4. Jalankan aplikasi:
   ```bash
   flutter run
   ```
5. Jalankan analisis dan pengujian otomatis:
   ```bash
   flutter analyze
   flutter test
   ```

## Pengembang

- **Nama:** Ahmad Zamroni
- **NIM:** 240605110216
- **Jurusan:** Teknik Informatika — UIN Maulana Malik Ibrahim Malang
