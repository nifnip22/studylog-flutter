# Bab 4 — Arsitektur, Data dan API

## 4.1 Prinsip Arsitektur

Lima keputusan yang mengunci seluruh isi bab ini.

| # | Prinsip | Konsekuensi |
|---|---|---|
| P-1 | **Lokal dulu, jaringan belakangan** | Setiap layar membaca dari SQLite; API hanya penyegar |
| P-2 | **Satu arah ketergantungan** | `UI → ViewModel → Repository → DataSource`. Tidak pernah sebaliknya |
| P-3 | **Sumber data dapat ditukar** | Repository berbicara pada antarmuka, bukan pada HTTP langsung — ini yang membuat tes cepat dan backend demo bisa diganti backend kampus |
| P-4 | **Status adalah data, bukan efek samping** | Setiap entitas yang dikirim punya kolom status eksplisit dan tercatat |
| P-5 | **Galat adalah nilai** | Semua kegagalan dikembalikan sebagai objek hasil, bukan dilempar sebagai pengecualian sampai ke UI |

Pola ini **bukan barang baru** — seluruhnya sudah dipakai di modul Campus Report yang lulus uji. Yang dilakukan perombakan ini adalah memperluas pola tersebut dari satu modul ke empat belas.

## 4.2 Lapisan Aplikasi

```
┌──────────────────────────────────────────────────────────┐
│  PRESENTATION                                            │
│  screens/ · widgets/ · adaptive_platform_ui · glass      │
│  Tidak tahu HTTP, tidak tahu SQL. Hanya tahu ViewModel.   │
├──────────────────────────────────────────────────────────┤
│  STATE                                                   │
│  viewmodels/ (ChangeNotifier)                            │
│  Memegang status layar: memuat, galat, data, saringan     │
├──────────────────────────────────────────────────────────┤
│  DOMAIN                                                  │
│  models/ · aturan bisnis (BR-*) sebagai fungsi murni      │
│  Tanpa Flutter, tanpa I/O → dapat diuji tanpa perangkat   │
├──────────────────────────────────────────────────────────┤
│  DATA                                                    │
│  repositories/ → antarmuka                                │
│  data_sources/ → lokal (SQLite) & jauh (HTTP)             │
├──────────────────────────────────────────────────────────┤
│  CORE                                                    │
│  hasil.dart (Result) · galat.dart · konstanta · tema      │
└──────────────────────────────────────────────────────────┘
```

**Aturan penegakan:** `dart analyze` + satu tes arsitektur yang memeriksa bahwa berkas di `screens/` tidak mengimpor `services/` atau `data/`. Kalau aturan ini tidak ditegakkan mesin, ia akan dilanggar pada sprint kedua.

## 4.3 Struktur Folder Sasaran

```
lib/
├── main.dart
├── app/
│   ├── app.dart                  MaterialApp + router + tema
│   ├── router.dart               rute bernama
│   └── tema/
│       ├── warna.dart            palet UM + permukaan kaca
│       ├── tipografi.dart
│       └── sudut.dart            radius squircle
├── core/
│   ├── hasil.dart                Result<T> / Galat
│   ├── format.dart               tanggal, angka, SKS
│   └── konstanta.dart
├── domain/
│   ├── models/                   EN-* (satu berkas per entitas)
│   └── aturan/                   BR-KRS, BR-NIL, BR-BERKAS (fungsi murni)
├── data/
│   ├── db/
│   │   ├── basis_data.dart       pembuka SQLite + migrasi
│   │   └── skema.sql
│   ├── lokal/
│   │   ├── krs_lokal.dart
│   │   ├── nilai_lokal.dart
│   │   └── ...
│   ├── jauh/
│   │   ├── api_client.dart
│   │   ├── krs_api.dart
│   │   └── ...
│   └── repositories/
│       ├── krs_repository.dart
│       └── ...
├── state/
│   ├── krs_view_model.dart
│   ├── nilai_view_model.dart
│   └── ...
└── ui/
    ├── komponen/                 TahapProgress, KartuKaca, PilSKS
    ├── layar/
    │   ├── beranda/
    │   ├── akademik/krs/
    │   ├── akademik/khs/
    │   ├── akademik/nilai/
    │   ├── akademik/jadwal/
    │   ├── akademik/kalender/
    │   ├── lms/
    │   ├── tugas_akhir/kkp/
    │   ├── tugas_akhir/kkn/
    │   ├── tugas_akhir/skripsi/
    │   ├── catatan/
    │   ├── laporan_fasilitas/
    │   └── pengaturan/
    └── navigasi/
        ├── tab_bar.dart          adaptive_platform_ui
        └── shell.dart
```

## 4.4 Model Data

Kamus rinci ada di `11-kamus-data.md`. Di sini hanya peta hubungan.

```
EN-PENGGUNA ─┬─< EN-KRS ─< EN-KRS_BARIS >─ EN-MK
             ├─< EN-KHS ─< EN-NILAI   >─ EN-MK
             ├─< EN-JADWAL >─ EN-MK
             ├─< EN-TUGAS_AKHIR (KKP | KKN | SKRIPSI)
             ├─< EN-BERKAS >─ (KKP | KKN | SKRIPSI | TUGAS)
             ├─< EN-CATATAN
             └─< EN-LAPORAN (modul lama, tidak berubah)
EN-MK ─< EN-PENAWARAN >─ EN-KURSUS (LMS)
EN-AGENDA          kalender akademik, milik institusi
```

### Kolom wajib pada setiap entitas tersinkron

| Kolom | Tipe | Fungsi |
|---|---|---|
| `id` | TEXT (UUID) | Kunci lokal, dibuat di perangkat |
| `remote_id` | TEXT NULL | Kunci di server, terisi setelah sinkron |
| `status` | TEXT | `DRAFT` `PENDING` `SENDING` `SUCCESS` `FAILED` |
| `updated_at` | TEXT (ISO-8601) | Untuk penyelesaian konflik |
| `terakhir_galat` | TEXT NULL | Pesan kegagalan terakhir, ditampilkan ke pengguna |

Pola lima kolom ini sudah terbukti di tabel `reports` dan dipakai ulang apa adanya.

## 4.5 Strategi Penyimpanan Lokal

| Kelompok data | Sifat | Perlakuan |
|---|---|---|
| KRS, KHS, Rekap Nilai, Jadwal, Kalender | Baca-saja dari server | Cermin penuh; ditimpa saat sinkron |
| KRS draf | Ditulis pengguna | Disimpan per perubahan; dikirim saat final |
| Tugas akhir, berkas | Campuran | Metadata dicermin; berkas fisik di penyimpanan aplikasi |
| LMS materi | Dapat diunduh | Berkas diunduh atas permintaan, ditandai |
| Catatan, Laporan Fasilitas | Milik pengguna, tidak bergantung server | Sumber kebenaran ada di perangkat |

**Migrasi:** setiap perubahan skema menaikkan `versiSkema` dan menambah satu fungsi migrasi bernomor. Tidak ada `drop table` di jalur produksi — data mahasiswa tidak boleh hilang karena pembaruan aplikasi.

## 4.6 Kontrak API

Basis: `GET/POST {BASE}/api/v1/...`, JSON, autentikasi `Authorization: Bearer <token>`.

| Metode | Jalur | Guna | Idempoten |
|---|---|---|---|
| POST | `/auth/masuk` | Tukar NIM+sandi jadi token | — |
| GET | `/akademik/penawaran` | Daftar mata kuliah ditawarkan | ya |
| GET | `/akademik/krs?semester=` | KRS satu semester | ya |
| POST | `/akademik/krs` | Kirim KRS | **ya** — kunci `krsId` |
| GET | `/akademik/khs?semester=` | KHS satu semester | ya |
| GET | `/akademik/nilai` | Seluruh nilai | ya |
| GET | `/akademik/jadwal?semester=` | Jadwal kuliah & ujian | ya |
| GET | `/akademik/kalender` | Agenda akademik | ya |
| GET | `/tugas-akhir/kkp` · `/kkn` · `/skripsi` | Status tahap | ya |
| POST | `/berkas` | Unggah berkas (multipart) | **ya** — kunci `berkasId` |
| GET | `/lms/kursus` | Daftar kursus | ya |
| GET | `/lms/materi?kursusId=` | Materi per kursus | ya |
| GET | `/lms/tugas?kursusId=` | Tugas & tenggat | ya |
| POST | `/lms/tugas/{id}/kumpul` | Kumpul tugas | **ya** |
| GET | `/health` | Status backend | ya |

### Bentuk galat seragam

```json
{ "galat": { "kode": "KRS_BENTROK", "pesan": "Bentrok dengan IF2103 Pemrograman Web", "rincian": {...} } }
```

Kode galat dipetakan ke aturan bisnis: `KRS_BENTROK` → `BR-KRS-03`, `KRS_SKS_LEWAT` → `BR-KRS-02`, dan seterusnya. Ini membuat pesan galat bisa diuji.

## 4.7 Alur Data Satu Layar (contoh: Rekap Nilai)

```
Layar dibuka
   ↓
NilaiViewModel.muat()
   ↓
NilaiRepository.daftar()
   ├── NilaiLokal.baca()      → langsung mengembalikan cache (layar langsung terisi)
   └── NilaiApi.daftar()      → berjalan di latar; hasilnya ditulis ke lokal
                                     ↓
                              notifyListeners() → layar diperbarui
```

Pola ini dipakai **semua** layar baca. Tidak ada layar yang menunggu jaringan sebelum menampilkan apa pun.

## 4.8 Keputusan Teknis yang Dikunci

| Keputusan | Pilihan | Alasan |
|---|---|---|
| Manajemen status | `provider` + `ChangeNotifier` | Sudah dipakai, cukup, tidak menambah konsep baru saat perombakan besar |
| Basis data | `sqflite` | Sudah dipakai dan teruji |
| Navigasi | `Navigator` dengan rute bernama per modul | Lebih sederhana dari `go_router` untuk kedalaman 3 |
| Rendering | **Impeller aktif** | Wajib; menghindari *shader jank* pada efek kaca |
| HTTP | `http` + pembungkus `ApiClient` | Sudah ada |
| Unggah berkas | `image_picker` + `file_picker` | Perlu pemilih berkas non-gambar untuk dokumen |
| Notifikasi | `flutter_local_notifications` | Pengingat lokal, tanpa server push |
| Ikon | `cupertino_icons` | Permintaan arahan UI |

## 4.9 Backend Demo

Backend tetap berupa satu berkas Python di `backend/app.py` yang menyimpan ke `reports.json`, **diperluas** mencakup seluruh jalur di §4.6.

Alasan: agar tim tidak menunggu akses server kampus, dan agar demo di sidang dapat dijalankan sepenuhnya di satu laptop tanpa internet. Skema REST-nya dibuat identik dengan kontrak akhir sehingga penggantian ke server nyata hanya mengganti `BASE` URL.

## Bukti

- [x] Pola lapisan, status lima kolom, dan idempotensi sudah berjalan di modul Campus Report (commit `802406f`)
- [x] Backend demo `/health` dan `/reports` terbukti pada perangkat fisik
- [ ] Kontrak API §4.6 — `[BELUM DIIMPLEMENTASIKAN]`
- [ ] Impeller aktif dan terverifikasi — `[BELUM DIVERIFIKASI]`