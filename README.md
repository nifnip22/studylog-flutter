# SIAM Mobile — StudyLog Remake

**Sistem Informasi Akademik Mahasiswa Universitas Mulia**

SIAM Mobile merupakan aplikasi sistem informasi akademik berbasis Flutter yang dikembangkan melalui pengembangan ulang (*major remake*) dari proyek StudyLog.

Proyek ini bertujuan menghadirkan pengalaman penggunaan sistem informasi akademik yang lebih modern, terintegrasi, dan mudah digunakan oleh mahasiswa Universitas Mulia.

Pengembangan dilakukan dengan mempertahankan fitur utama StudyLog sebelumnya, sekaligus memperluas fungsionalitas aplikasi melalui penambahan modul akademik dan pembaruan antarmuka menggunakan pendekatan desain Liquid Glass yang terinspirasi dari iOS 26.

## Fitur Utama

### 1. Modul Akademik SIAM Mobile

- **Beranda Modular:** Menampilkan ringkasan IPK, SKS lulus, jatah KRS, aksi cepat, notifikasi akademik, dan informasi perkuliahan terdekat.
- **Entri KRS:** Pencarian mata kuliah, pemantauan batas SKS berdasarkan IPS, serta identifikasi bentrok jadwal secara otomatis.
- **Learning Management System (LMS):** Akses materi perkuliahan, filter berdasarkan mata kuliah, dan daftar tugas.
- **Informasi Akademik:** Melihat KRS, KHS, rekap nilai, transkrip, IPS per semester, dan IPK kumulatif.
- **Jadwal Akademik:** Jadwal kuliah mingguan, jadwal ujian UTS/UAS, dan kalender akademik.
- **Tugas Akhir:** Informasi dan pemantauan persyaratan KKP, KKN, dan skripsi.
- **Pengaturan:** Pengelolaan tema aplikasi, informasi penyimpanan lokal, dan profil mahasiswa.

### 2. Fitur StudyLog Sebelumnya

Fitur yang sudah tersedia pada StudyLog tetap dipertahankan dalam pengembangan SIAM Mobile.

- **Catatan Perkuliahan:** Pencatatan aktivitas dan materi perkuliahan dengan penyimpanan lokal SQLite sehingga dapat digunakan secara offline.
- **Laporan Fasilitas (Campus Report):** Fasilitas pelaporan kondisi dan permasalahan fasilitas kampus dengan pendekatan offline-first dan sinkronisasi antrean laporan.

## Teknologi yang Digunakan

### Framework dan Bahasa

- Flutter
- Dart (`>=3.9.2 <4.0.0`)

### Antarmuka dan Desain

- `liquid_glass_widgets`
- `adaptive_platform_ui`
- `stupid_simple_sheet`
- `cupertino_icons`

### State Management dan Penyimpanan

- `provider`
- `sqflite`
- `shared_preferences`

### Komunikasi Data

- `http`

### Rendering

- Impeller sebagai rendering engine pada Android.

## Instalasi dan Menjalankan Aplikasi

### Persyaratan

Pastikan perangkat pengembangan telah memiliki:

- Flutter SDK yang kompatibel.
- Dart SDK.
- Android SDK.
- Perangkat Android atau emulator yang mendukung rendering Impeller.

### Langkah Instalasi

```bash
git clone https://github.com/nifnip22/studylog-flutter.git

cd studylog-flutter

flutter pub get
```

### Analisis dan Pengujian

Jalankan analisis kode:

```bash
flutter analyze
```

Jalankan pengujian:

```bash
flutter test
```

Jalankan aplikasi:

```bash
flutter run -d <ID_PERANGKAT_ANDROID>
```

**Catatan:** Gunakan perangkat Android atau emulator dengan dukungan Impeller aktif.

## Struktur Proyek

```text
lib/
├── main.dart
├── core/
│   ├── hasil.dart
│   ├── aturan_akademik.dart
│   └── tema_siam.dart
├── data/
│   └── siam_dummy_data.dart
├── models/
│   └── model_catatan_dan_laporan.dart
├── viewmodels/
│   ├── CatatanStore
│   └── LaporanViewModel
├── ui/
│   ├── komponen/
│   │   ├── komponen_siam.dart
│   │   └── layar_kerangka_modul.dart
│   └── layar/
│       ├── beranda/
│       ├── akademik/
│       │   └── krs/
│       ├── lms/
│       ├── jadwal/
│       ├── nilai/
│       ├── tugas_akhir/
│       └── pengaturan/
└── screens/
    └── Layar StudyLog dan Campus Report sebelumnya

docs/
└── blueprint/
    └── Dokumen analisis, perancangan, dan panduan pengerjaan

test/
└── Unit test dan pengujian aplikasi
```

## Tim Pengembang

Pengembangan SIAM Mobile dilakukan secara kolaboratif dengan pembagian tanggung jawab berdasarkan modul dan ruang lingkup pekerjaan masing-masing anggota.

| Anggota | NIM | Peran dan Tanggung Jawab |
|---|---|---|
| **Muhammad Rengga Wicaksono** | 2411044 | Project Lead, arsitektur aplikasi, fondasi sistem, desain UI Liquid Glass, Beranda, Entri KRS, LMS, integrasi navigasi, dokumentasi, dan presentasi. |
| **Hanif Ahmad** | 2411098 | Pengembangan modul Jadwal Kuliah, Jadwal Ujian, dan Kalender Akademik. |
| **Andi Ahmad Harun Arrasyid** | 2411011 | Pengembangan modul Lihat KRS, Lihat KHS, dan Rekap Nilai. |
| **Syanov Nur Rahmat** | 2411056 | Pengembangan modul KKP, KKN, dan Skripsi. |
| **Jud Son Phangestu** | 2411090 | Pengembangan modul Pengaturan In-App dan pemeliharaan fitur StudyLog sebelumnya. |

### Koordinasi Pengembangan

Project Lead bertanggung jawab terhadap koordinasi pengembangan, penentuan struktur aplikasi, integrasi antar-modul, serta konsistensi implementasi dan desain.

Setiap anggota bertanggung jawab terhadap ruang lingkup modul yang telah dibagikan.

Dokumen panduan pengerjaan dan pembagian tugas tersedia di:

`docs/blueprint/12-todolist-anggota.md`

## Status Pengembangan

SIAM Mobile dikembangkan sebagai proyek pengembangan dan perombakan StudyLog dengan penambahan modul-modul akademik.

Pengembangan mencakup implementasi antarmuka, struktur aplikasi, logika akademik, dan integrasi fitur.

---

**SIAM Mobile — StudyLog Remake**

Universitas Mulia  
Flutter Application Development
