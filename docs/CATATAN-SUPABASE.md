# Catatan perubahan: pindah ke Supabase + notifikasi popup

Dibaca sebelum commit. Semua poin di bawah sudah diuji (flutter analyze bersih,
flutter test 50/50, verifikasi REST 14/14 ke proyek Supabase).

## 1. Palet DSC (sebelumnya)
- `lib/core/palet_dsc.dart` — token warna disalin dari `dsc/src/app/globals.css`
  (terang + gelap). `WarnaDsc.of(context)` memilih sesuai tema aktif.
- `lib/core/tema_siam.dart` — konstanta lama dipetakan ke token DSC.
- `lib/ui/layar/beranda/beranda_siam_page.dart` — beranda bergaya kartu bank
  (header profil, kartu gradien, aksi 4x2, banner, agenda, chip "Powered by DSC"
  dengan easter egg ketuk 3x).

## 2. Backend Supabase
- `lib/services/supabase_konfig.dart` — URL + publishable key. Secret key tidak
  pernah masuk aplikasi.
- `lib/services/akademik_api.dart` — kontrak operasi (akademik, catatan, KRS,
  berkas, sesi). Dua pelaksana: `ApiService` (HTTP lama, dipakai tes) dan
  `SupabaseAkademik` (utama).
- `lib/services/supabase_akademik.dart` — select/upsert ke tabel + RPC
  `masuk`, `cek_sesi`, `keluar`, `simpan_krs`, `ajukan_krs`.
- `supabase/skema.sql` — tabel, seed, RPC, trigger notifikasi, publikasi
  Realtime, RLS dimatikan untuk demo. `supabase/verifikasi.py` mengecek semua
  jalur lewat REST publishable key.
- `lib/data/siam_repository.dart` — muat `/akademik` dari Supabase lalu simpan
  payload ke SQLite (`akademik_cache`) untuk mode pesawat.
- `lib/data/database_helper.dart` — versi 2 + migrasi tabel `akademik_cache`
  dan `berkas`.
- `lib/data/berkas_repository.dart` + `lib/ui/layar/tugas_akhir/tugas_akhir_page.dart`
  — antrean unggah berkas (SQLite lalu `berkas_tugas`, idempoten via `client_id`).
- `lib/viewmodels/auth_store.dart` + `lib/services/penyimpan_sesi.dart` +
  `lib/ui/layar/masuk/masuk_page.dart` — login (demo/123), sesi 30 hari,
  gerbang rute `GerbangAuth` di `lib/main.dart`.
- `lib/ui/layar/pengaturan/pengaturan_view_model.dart` +
  `lib/services/penyimpan_tema.dart` — mode tema tersimpan permanen.

## 3. Notifikasi popup ala WhatsApp (fitur baru)
- Tabel `notifikasi` + Realtime + trigger: catatan baru, berkas terkirim,
  KRS diajukan.
- `lib/services/notifikasi_service.dart` — langganan `postgres_changes` INSERT
  dengan filter `nim`; id tertinggi dicatat saat mulai agar riwayat lama tidak
  ikut pop.
- `lib/ui/komponen/popup_notifikasi.dart` — banner meluncur dari atas (Overlay),
  ikon per kategori, hilang sendiri 4,5 detik, tutup dengan ketuk/geser naik.
- `PendengarNotifikasi` membungkus beranda setelah login; logout memutus kanal.

## 4. Berkas lama yang tetap ada
- `backend/` dan `lib/services/api_service.dart` sudah dihapus: seluruh data
  (akademik, catatan, KRS, berkas, sesi, laporan fasilitas) ditangani Supabase.
- `lib/services/laporan_api.dart` + `lib/services/supabase_laporan.dart` —
  Campus Report mengirim lewat RPC `kirim_laporan` (idempoten via
  `client_report_id`); `ReportRepository` menerima `PengirimLaporan`.
- Tes memakai pelaksana palsu di memori (`AkademikPalsu`, `_AuthPalsu`,
  `PengirimPalsu`); dependensi `http` sudah dicabut dari pubspec.
  Tes baru: `test/akademik_auth_test.dart`, `test/api_akademik_test.dart`.

## Cara uji popup
Di SQL Editor Supabase sementara aplikasi terbuka:

```sql
select kirim_notifikasi('2311102441054', 'Halo', 'Pesan uji popup', 'info');
```
