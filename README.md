# SIAM Mobile (StudyLog Remake)

Aplikasi **SIAM Mobile** (Sistem Informasi Akademik Mahasiswa Universitas Mulia) yang dibangun dari perombakan besar **StudyLog** di branch `siam`. Seluruh fitur lama (**Catatan Perkuliahan** & **Laporan Fasilitas / Campus Report**) tetap dipertahankan, ditambah 12 modul akademik baru dengan antarmuka **Liquid Glass iOS 26** dan rendering engine **Impeller**.

## Fitur Utama

### Modul Baru (SIAM Mobile)
- **Beranda Modular:** Ringkasan IPK, SKS Lulus, Jatah KRS, grid aksi cepat 4×2, sheet notifikasi akademik, dan kuliah terdekat.
- **Entri KRS:** Pencarian mata kuliah, pemantauan batas SKS otomatis sesuai IPS, serta nonaktif otomatis (abu-abu) untuk mata kuliah yang bentrok jadwal.
- **LMS:** Materi perkuliahan, filter per mata kuliah, dan daftar tugas.
- **Lihat KRS, Lihat KHS & Rekap Nilai:** Transkrip nilai, IPS per semester, dan IPK kumulatif.
- **Jadwal Kuliah, Jadwal Ujian & Kalender Akademik:** Jadwal mingguan, UTS/UAS, dan agenda kampus.
- **KKP, KKN & Skripsi:** Pengecekan syarat SKS dan progres bimbingan.
- **Pengaturan In-App:** Tema aplikasi, info penyimpanan lokal, dan profil mahasiswa.

### Fitur Lama (Dipertahankan)
- **Catatan Perkuliahan:** Penyimpanan lokal SQLite secara offline.
- **Laporan Fasilitas (Campus Report):** Pelaporan fasilitas kampus offline-first beserta sinkronisasi antrean.

## Teknologi & Paket UI Remake
- **Flutter & Dart** (`sdk: '>=3.9.2 <4.0.0'`), **Impeller** wajib aktif di Android (`AndroidManifest.xml`).
- `liquid_glass_widgets` (`GlassTabBar.bottom`, `GlassAppBar`, `GlassSearchBar`, `GlassContainer.card`, `GlassButton`).
- `adaptive_platform_ui`, `stupid_simple_sheet`, `cupertino_icons`.
- `provider`, `sqflite`, `http`, `shared_preferences`.

## Instalasi & Menjalankan

```bash
git clone https://github.com/nifnip22/studylog-flutter.git
cd studylog-flutter
git checkout siam
flutter pub get
flutter analyze
flutter test
flutter run -d <ID_PERANGKAT_ANDROID>
```

> **Catatan:** Gunakan perangkat atau emulator Android (Impeller aktif).

## Struktur Proyek

```text
lib/
  main.dart
  core/             # hasil.dart, aturan_akademik.dart, tema_siam.dart
  data/             # siam_dummy_data.dart (+ repository & database lama)
  models/           # model Catatan & Laporan
  viewmodels/       # CatatanStore & LaporanViewModel
  ui/
    komponen/       # komponen_siam.dart, layar_kerangka_modul.dart
    layar/
      beranda/      # beranda_siam_page.dart
      akademik/krs/ # entri_krs_page.dart, krs_view_model.dart
      lms/          # lms_page.dart
      jadwal/       # jadwal_kalender_page.dart
      nilai/        # nilai_khs_page.dart
      tugas_akhir/  # tugas_akhir_page.dart
      pengaturan/   # pengaturan_page.dart
  screens/          # layar StudyLog & Campus Report lama
docs/blueprint/     # dokumen analisis, perancangan, & to-do list anggota
test/               # unit test (14/14 passing)
```

## Anggota Tim & Pembagian Kontribusi (60 / 10 / 10 / 10 / 10)

| Nama | NIM | Porsi | Kontribusi |
|---|---|---|---|
| **Muhammad Rengga Wicaksono** | 2411044 | 60% (Lead) | Fondasi arsitektur (`core`, `data`, `komponen_siam`), UI Remake Liquid Glass iOS 26, Beranda, Entri KRS, LMS, navigasi 5 tab, blueprint & presentasi |
| **Hanif Ahmad** | 2411098 | 10% | Modul Jadwal Kuliah, Jadwal Ujian & Kalender Akademik (`lib/ui/layar/jadwal/`) |
| **Andi Ahmad Harun Arrasyid** | 2411011 | 10% | Modul Lihat KRS, Lihat KHS & Rekap Nilai (`lib/ui/layar/nilai/`) |
| **Syanov Nur Rahmat** | 2411056 | 10% | Modul KKP, KKN & Skripsi (`lib/ui/layar/tugas_akhir/`) |
| **Jud Son Phangestu** | 2411090 | 10% | Modul Pengaturan In-App & pemeliharaan modul StudyLog lama (`lib/ui/layar/pengaturan/`) |

Panduan pengerjaan untuk 4 anggota tersedia di `docs/blueprint/12-todolist-anggota.md`.