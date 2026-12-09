# 11 — Kamus Data

Konvensi: nama tabel dan kolom memakai `snake_case`; setiap entitas yang disinkronkan memiliki lima kolom wajib dari Bab 4 §4.4 (`id`, `remote_id`, `status`, `updated_at`, `terakhir_galat`). Tipe mengikuti penyimpanan SQLite.

## 11.1 Kolom Wajib (dipakai ulang di setiap tabel tersinkron)

| Kolom | Tipe | Wajib | Keterangan |
|---|---|---|---|
| `id` | TEXT | ya | UUID v4, dibuat di perangkat |
| `remote_id` | TEXT | tidak | Kunci server, terisi setelah sinkron |
| `status` | TEXT | ya | `DRAFT` `PENDING` `SENDING` `SUCCESS` `FAILED` |
| `updated_at` | TEXT | ya | ISO-8601, zona `Asia/Makassar` |
| `terakhir_galat` | TEXT | tidak | Pesan kegagalan terakhir |

---

## 11.2 `pengguna` — EN-PENGGUNA

Profil mahasiswa. Satu baris per pemasangan.

| Kolom | Tipe | Keterangan |
|---|---|---|
| `id` | TEXT | UUID perangkat |
| `nim` | TEXT | Nomor induk mahasiswa, unik |
| `nama` | TEXT | Nama lengkap |
| `prodi` | TEXT | Program studi |
| `angkatan` | INTEGER | Tahun masuk |
| `kelas` | TEXT | Kelas, contoh `IFB5A` |
| `foto_lokal` | TEXT | Jalur foto profil |
| `token` | TEXT | **Disimpan di secure storage, bukan tabel ini** (`NF-SEC-01`) |

---

## 11.3 `mata_kuliah` — EN-MK

| Kolom | Tipe | Keterangan |
|---|---|---|
| `id` | TEXT | UUID |
| `kode` | TEXT | Contoh `IF2103` |
| `nama` | TEXT | Nama mata kuliah |
| `sks` | INTEGER | Bobot SKS |
| `semester_ke` | INTEGER | Semester penawaran |
| `prodi` | TEXT | Program studi pemilik |
| `prasyarat_kode` | TEXT | Kode mata kuliah prasyarat, dipisah koma; kosong bila tidak ada (`BR-KRS-04`) |

---

## 11.4 `penawaran` — EN-PENAWARAN

Kelas yang dibuka pada satu semester.

| Kolom | Tipe | Keterangan |
|---|---|---|
| `id` | TEXT | UUID |
| `mk_kode` | TEXT | Menunjuk `mata_kuliah.kode` |
| `semester` | TEXT | Contoh `2026/2027-1` |
| `kelas` | TEXT | Contoh `A`, `B` |
| `dosen` | TEXT | Nama dosen pengampu |
| `kapasitas` | INTEGER | Daya tampung (`BR-KRS-05`) |
| `terisi` | INTEGER | Jumlah pendaftar saat ini |
| `jenis` | TEXT | `teori` \| `praktikum` |

---

## 11.5 `jadwal` — EN-JADWAL

Satu baris = satu sesi. Satu mata kuliah dapat punya lebih dari satu (`BR-JAD-01`).

| Kolom | Tipe | Keterangan |
|---|---|---|
| `id` | TEXT | UUID |
| `penawaran_id` | TEXT | Menunjuk `penawaran.id` |
| `jenis` | TEXT | `kuliah` \| `uts` \| `uas` |
| `hari` | INTEGER | 1 = Senin … 7 = Minggu |
| `jam_mulai` | TEXT | `HH:mm` |
| `jam_selesai` | TEXT | `HH:mm` |
| `ruang` | TEXT | Contoh `R.302` |
| `pekan_mulai` | INTEGER | Pekan awal bila jadwalnya bergilir |
| `pekan_selesai` | INTEGER | Pekan akhir |
| `koordinat` | TEXT | `lat,lng` opsional untuk peta ruang |

**Indeks:** `idx_jadwal_hari` pada `(hari, jam_mulai)`; `idx_jadwal_jenis` pada `jenis`.

---

## 11.6 `krs` — EN-KRS

Satu baris kepala per semester.

| Kolom | Tipe | Keterangan |
|---|---|---|
| `id` | TEXT | UUID, **sekaligus kunci idempoten pengiriman** (`BR-*`, `NF-DATA-04`) |
| `semester` | TEXT | Contoh `2026/2027-1` |
| `total_sks` | INTEGER | Dihitung saat menyimpan, disimpan agar tidak dihitung ulang |
| `status` | TEXT | `DRAFT` `PENDING` `SENDING` `SUCCESS` `FAILED` (menggantikan pemakaian umum) |
| `status_persetujuan` | TEXT | `MENUNGGU` `DISETUJUI` `DITOLAK` |
| `nomor_bukti` | TEXT | Dari server setelah dikirim |
| `alasan_tolak` | TEXT | Alasan dari server bila ditolak (`BR-KRS-06`) |
| `dikirim_pada` | TEXT | ISO-8601 |
| `disetujui_pada` | TEXT | ISO-8601 |

## 11.7 `krs_baris` — EN-KRS_BARIS

| Kolom | Tipe | Keterangan |
|---|---|---|
| `id` | TEXT | UUID |
| `krs_id` | TEXT | Menunjuk `krs.id` |
| `penawaran_id` | TEXT | Menunjuk `penawaran.id` |
| `mk_kode` | TEXT | Disimpan untuk mempercepat tampilan |
| `sks` | INTEGER | Disalin saat ditambahkan |

**Kendala unik:** `(krs_id, penawaran_id)` — mencegah duplikat (`BR-KRS-07`) di lapisan basis data, bukan hanya di kode.

---

## 11.8 `nilai` — EN-NILAI

| Kolom | Tipe | Keterangan |
|---|---|---|
| `id` | TEXT | UUID |
| `semester` | TEXT | Semester pengambilan |
| `mk_kode` | TEXT | Menunjuk `mata_kuliah.kode` |
| `sks` | INTEGER | SKS saat diambil |
| `nilai_huruf` | TEXT | `A` `A-` `B+` `B` `B-` `C+` `C` `D` `E` |
| `nilai_angka` | REAL | Hasil pemetaan `BR-NIL-01` |
| `mengulang` | INTEGER | 0/1; bila 1, menggantikan nilai lama (`BR-NIL-03`) |
| `dihitung_lulus` | INTEGER | 0/1; E tidak dihitung (`BR-NIL-04`) |

## 11.9 `khs` — EN-KHS

Ringkasan per semester; nilainya ada di `nilai`.

| Kolom | Tipe | Keterangan |
|---|---|---|
| `id` | TEXT | UUID |
| `semester` | TEXT | Unik per mahasiswa |
| `ips` | REAL | Dihitung `BR-NIL-02`, disimpan di sini |
| `sks_semester` | INTEGER | SKS yang ditempuh |
| `sks_lulus_kumulatif` | INTEGER | Akumulasi SKS lulus |
| `ipk_kumulatif` | REAL | Akumulasi IPK sampai semester ini |

---

## 11.10 `tugas_akhir` — EN-KKP / EN-KKN / EN-SKRIPSI

Satu tabel dengan pembeda `jenis`, karena tiga modul ini berbagi bentuk yang sama.

| Kolom | Tipe | Keterangan |
|---|---|---|
| `id` | TEXT | UUID |
| `jenis` | TEXT | `kkp` \| `kkn` \| `skripsi` |
| `tahap_aktif` | TEXT | Contoh `pelaksanaan`, `bab_3` |
| `tahap_selesai` | TEXT | Daftar tahap yang sudah lulus, dipisah koma |
| `instansi` | TEXT | Nama instansi/lokasi (KKP/KKN) |
| `alamat` | TEXT | Alamat |
| `pembimbing` | TEXT | Dosen pembimbing |
| `pembimbing_lapangan` | TEXT | Pembimbing lapangan (KKP/KKN) |
| `judul` | TEXT | Judul skripsi |
| `pembimbing_1` | TEXT | Skripsi |
| `pembimbing_2` | TEXT | Skripsi |
| `tenggat_tahap` | TEXT | ISO-8601, untuk hitung sisa hari (`F-KKP-06`) |
| `catatan_revisi` | TEXT | Catatan terakhir dari pembimbing |

## 11.11 `berkas` — EN-BERKAS

| Kolom | Tipe | Keterangan |
|---|---|---|
| `id` | TEXT | UUID, **kunci idempoten unggah** (`BR-BERKAS-02`) |
| `pemilik_jenis` | TEXT | `kkp` \| `kkn` \| `skripsi` \| `tugas` |
| `pemilik_id` | TEXT | Menunjuk entitas pemilik |
| `kategori` | TEXT | `proposal` \| `surat` \| `laporan` \| `bab` \| `jawaban` |
| `nama_asli` | TEXT | Nama berkas asli |
| `jalur_lokal` | TEXT | Jalur di penyimpanan aplikasi; kosong bila belum diunduh |
| `ukuran` | INTEGER | Byte; batas 10 MB (`BR-BERKAS-01`) |
| `tipe` | TEXT | `pdf` \| `jpg` \| `png` \| `docx` |
| `versi` | INTEGER | Bertambah saat unggah ulang (`BR-BERKAS-03`) |
| `status` | TEXT | Memakai kolom wajib |
| `catatan_verifikator` | TEXT | Alasan bila ditolak |

## 11.12 `lms_kursus` dan `lms_materi`

`lms_kursus`: `id`, `mk_kode`, `nama`, `dosen`, `semester`, `warna_penanda`.

`lms_materi`: `id`, `kursus_id`, `pertemuan`, `judul`, `tipe` (`berkas`|`tautan`), `tautan`, `jalur_lokal`, `ukuran`, `terunduh` (0/1), `diunduh_pada` (`BR-LMS-03`).

## 11.13 `lms_tugas`

| Kolom | Tipe | Keterangan |
|---|---|---|
| `id` | TEXT | UUID |
| `kursus_id` | TEXT | Menunjuk `lms_kursus.id` |
| `judul` | TEXT | Judul tugas |
| `deskripsi` | TEXT | Uraian |
| `tenggat` | TEXT | ISO-8601 |
| `status_kumpul` | TEXT | `BELUM` `TERKUMPUL` `TERLAMBAT` `DINILAI` |
| `nilai` | REAL | Kosong bila belum dinilai |
| `berkas_id` | TEXT | Menunjuk `berkas.id` hasil pengumpulan |

Aturan `BR-LMS-01`: pengumpulan melewati `tenggat` tetap diterima, `status_kumpul` menjadi `TERLAMBAT`.
Aturan `BR-LMS-02`: satu berkas aktif per tugas; versi lama disimpan sebagai riwayat.

---

## 11.14 `agenda` — EN-AGENDA

Kalender akademik.

| Kolom | Tipe | Keterangan |
|---|---|---|
| `id` | TEXT | UUID |
| `judul` | TEXT | Nama agenda |
| `tanggal_mulai` | TEXT | ISO-8601 |
| `tanggal_selesai` | TEXT | ISO-8601; sama dengan mulai bila satu hari |
| `jenis` | TEXT | `kuliah` `ujian` `libur` `registrasi` `lain` |
| `keterangan` | TEXT | Uraian |
| `penting` | INTEGER | 0/1; disorot pada `F-KAL-03` |

## 11.15 `catatan` — EN-CATATAN (modul lama, naik ke basis data)

| Kolom | Tipe | Keterangan |
|---|---|---|
| `id` | TEXT | UUID |
| `judul` | TEXT | Judul catatan |
| `isi` | TEXT | Isi |
| `mk_kode` | TEXT | Mata kuliah terkait, opsional |
| `dibuat_pada` | TEXT | ISO-8601 |
| `diubah_pada` | TEXT | ISO-8601 |

Catatan **tidak disinkronkan** — sumber kebenarannya ada di perangkat.

## 11.16 `reports` — EN-LAPORAN (modul lama, tidak berubah)

Dipertahankan apa adanya agar seluruh bukti uji Campus Report tetap sah. Kolomnya: `local_id`, `client_report_id`, `server_id`, `title`, `category`, `description`, `priority`, `photo_path`, `latitude`, `longitude`, `status`, `created_at`, `updated_at`, `last_error`.

Catatan penting: tabel ini memakai `snake_case` sementara model Campus Report di kode memakai `camelCase`. Perbedaan ini sudah ada sejak awal dan **tidak diubah** pada perombakan ini, supaya tes yang sudah lulus tetap lulus.

---

## 11.17 Daftar Indeks

| Indeks | Tabel | Kolom | Alasan |
|---|---|---|---|
| `idx_jadwal_hari` | `jadwal` | `hari, jam_mulai` | Layar jadwal per hari |
| `idx_jadwal_jenis` | `jadwal` | `jenis` | Memisahkan kuliah dan ujian |
| `idx_nilai_semester` | `nilai` | `semester` | KHS dan rekap |
| `idx_krs_semester` | `krs` | `semester` | Riwayat KRS |
| `idx_berkas_pemilik` | `berkas` | `pemilik_jenis, pemilik_id` | Daftar berkas per modul |
| `idx_agenda_tanggal` | `agenda` | `tanggal_mulai` | Kalender bulanan |
| `idx_tugas_tenggat` | `lms_tugas` | `tenggat` | Beranda: tenggat mendekat |
| `idx_reports_status` | `reports` | `status` | Sudah ada |
| `idx_reports_created` | `reports` | `created_at` | Sudah ada |

## 11.18 Aturan Migrasi

1. Setiap perubahan skema menaikkan `versiSkema` tepat satu.
2. Satu langkah migrasi = satu fungsi bernomor, tidak digabung.
3. Tidak ada `DROP TABLE` di jalur produksi. Kolom yang tidak terpakai dibiarkan, ditandai usang.
4. Migrasi wajib diuji dengan basis data berisi data contoh dari versi sebelumnya (`NF-DATA-03`).
5. Penambahan entitas baru selalu memakai lima kolom wajib §11.1 tanpa kecuali.

## Bukti

- [x] Tabel `reports` beserta dua indeksnya sudah berjalan dan diuji (modul Campus Report)
- [x] Konvensi `snake_case` sudah diterapkan pada modul yang ada
- [ ] Seluruh tabel baru — `[BELUM DIBUAT]` — rencana Sprint 1