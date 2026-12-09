# Bab 3 — Alur Kritis dan Aturan Bisnis

## 3.1 Definisi Alur Kritis

Alur kritis adalah alur yang **bila salah, kerugiannya nyata bagi mahasiswa**: KRS tidak sah, nilai salah baca, berkas tugas akhir hilang, atau data ganda di server. Alur lain (misalnya mengubah tema) tidak masuk daftar ini.

Setiap alur ditulis sebagai: pemicu → langkah → titik gagal → pemulihan.

---

## 3.2 AK-01 — Entri KRS sampai Disetujui

**Pemicu:** mahasiswa membuka tab KRS pada periode pengisian.

| # | Langkah | Titik gagal | Pemulihan |
|---|---|---|---|
| 1 | Sistem memeriksa periode KRS aktif | Diluar periode | Layar terkunci dengan keterangan tanggal buka/tutup; tombol tambah nonaktif |
| 2 | Sistem memuat penawaran mata kuliah | Jaringan mati | Tampilkan penawaran terakhir dari cache + penanda "data per <tanggal>" |
| 3 | Mahasiswa menambah mata kuliah ke keranjang | — | Keranjang disimpan lokal setiap perubahan (bukan saat keluar layar) |
| 4 | Setiap penambahan divalidasi `BR-KRS-02` … `BR-KRS-05` | Aturan dilanggar | Alert native menyebut aturan mana yang dilanggar dan mengapa; penambahan dibatalkan |
| 5 | Mahasiswa menekan **Kirim KRS** | Jaringan mati | KRS disimpan lokal berstatus `DRAFT_TERKIRIM`; masuk antrean kirim ulang |
| 6 | Server memvalidasi ulang dan memberi nomor bukti | Server menolak | Status `DITOLAK` + alasan dari server ditampilkan apa adanya |
| 7 | Status berubah menjadi `MENUNGGU` → `DISETUJUI` | — | Perubahan status terlihat saat aplikasi dibuka (tarik-untuk-menyegarkan) |

**Aturan pokok:** KRS **tidak pernah hilang** karena jaringan. Yang bisa gagal hanya pengiriman, bukan penyimpanan.

---

## 3.3 AK-02 — Sinkronisasi Data Akademik

**Pemicu:** aplikasi dibuka, atau mahasiswa menarik untuk menyegarkan.

```
BUKA APLIKASI
   ↓
BACA CACHE LOKAL  →  tampilkan seketika (tidak ada layar kosong)
   ↓
PANGGIL API (paralel, dengan batas waktu 10 detik)
   ↓
   ├── SUKSES  →  tulis ke SQLite → perbarui layar → catat waktu sinkron
   └── GAGAL   →  pertahankan cache → tampilkan penanda "terakhir sinkron <waktu>"
```

**Prinsip:** layar selalu punya sesuatu untuk ditampilkan. Tidak ada keadaan "memuat" tanpa isi kecuali pada pembukaan pertama setelah pemasangan.

---

## 3.4 AK-03 — Unggah Berkas Tugas Akhir (KKP/KKN/Skripsi)

| # | Langkah | Titik gagal | Pemulihan |
|---|---|---|---|
| 1 | Mahasiswa memilih jenis berkas (proposal/surat/laporan/bab) | — | — |
| 2 | Pemilih berkas native dibuka | Berkas > 10 MB | Tolak lebih awal dengan pesan ukuran, jangan unggah lalu gagal |
| 3 | Berkas disalin ke penyimpanan aplikasi | Ruang penuh | Pesan ruang tidak cukup + tombol bersihkan unduhan (`F-SET-04`) |
| 4 | Unggah dengan `berkasId` idempoten | Putus di tengah | Antre; ulangi dengan `berkasId` sama → server tidak membuat duplikat |
| 5 | Server memverifikasi | Ditolak | Status `DITOLAK` + catatan verifikator |
| 6 | Status berubah `MENUNGGU` → `DIVERIFIKASI` | — | Tampil di peta tahap |

---

## 3.5 AK-04 — Pembukaan Pertama Setelah Pemasangan

1. Layar pembuka (bukan kosong) selama hidrasi.
2. Bila belum ada sesi: layar masuk.
3. Bila sudah ada sesi: hidrasi cache → tampilkan beranda → sinkron di latar.
4. Bila cache kosong: tampilkan kerangka layar (skeleton) + jalankan sinkron penuh.

**Larangan:** tidak boleh ada layar putih tanpa penjelasan lebih dari 300 ms.

---

## 3.6 AK-05 — Pemulihan Status Menggantung

Pola yang sudah terbukti pada Campus Report, dipakai ulang.

**Masalah:** aplikasi ditutup paksa saat pengiriman sedang berjalan → status tersimpan `SENDING` selamanya.

**Aturan `BR-CR-01`:** saat aplikasi dibuka, semua baris berstatus `SENDING` yang lebih tua dari 60 detik dipulihkan menjadi `FAILED`, lalu masuk antrean kirim ulang.

Ini bukan teori — sudah ada implementasinya dan sudah ada unit test-nya di modul lama.

---

## 3.7 Register Aturan Bisnis

Aturan diberi ID agar bisa dirujuk di kode, tes, dan slide.

### 3.7.1 KRS

| ID | Aturan | Konsekuensi bila dilanggar |
|---|---|---|
| **BR-KRS-01** | KRS hanya dapat diisi dalam rentang tanggal yang ditetapkan kalender akademik | Tombol kirim nonaktif di luar rentang |
| **BR-KRS-02** | Batas SKS mengikuti IPS semester lalu: IPS ≥ 3,00 → 24 SKS; 2,50–2,99 → 21; 2,00–2,49 → 18; < 2,00 → 15 | Penambahan ditolak saat melewati batas |
| **BR-KRS-03** | Tidak boleh ada dua mata kuliah dengan irisan waktu dan pekan yang sama | Penambahan ditolak, alert menyebut pasangan yang bentrok |
| **BR-KRS-04** | Mata kuliah dengan prasyarat hanya bisa diambil bila prasyarat sudah lulus | Penambahan ditolak, alert menyebut prasyarat yang kurang |
| **BR-KRS-05** | Kapasitas kelas tidak boleh terlampaui | Penambahan ditolak, kelas ditandai "penuh" |
| **BR-KRS-06** | KRS berstatus `MENUNGGU` dapat dibatalkan; berstatus `DISETUJUI` tidak dapat dibatalkan lewat aplikasi | Tombol batal hilang saat status berubah |
| **BR-KRS-07** | Satu mata kuliah hanya boleh muncul sekali dalam satu semester | Duplikat ditolak di sisi klien dan server |

### 3.7.2 Nilai

| ID | Aturan |
|---|---|
| **BR-NIL-01** | Nilai huruf dan angka dipetakan tetap: A=4,00; A-=3,75; B+=3,25; B=3,00; B-=2,75; C+=2,25; C=2,00; D=1,00; E=0,00 |
| **BR-NIL-02** | IPK = Σ(nilai angka × SKS) ÷ Σ(SKS yang ditempuh), dihitung dengan pembulatan 2 desimal di akhir, bukan per mata kuliah |
| **BR-NIL-03** | Mata kuliah berstatus mengulang menimpa nilai lama; keduanya tetap tersimpan untuk riwayat |
| **BR-NIL-04** | Mata kuliah bernilai E tidak dihitung sebagai SKS lulus |

### 3.7.3 Berkas

| ID | Aturan |
|---|---|
| **BR-BERKAS-01** | Ukuran maksimum satu berkas 10 MB; hanya PDF, JPG, PNG, DOCX |
| **BR-BERKAS-02** | Setiap berkas punya `berkasId` idempoten; mengunggah ulang berkas yang sama membuat versi baru, bukan duplikat |
| **BR-BERKAS-03** | Berkas yang sudah `DIVERIFIKASI` tidak dapat dihapus, hanya dapat diganti dengan versi baru |
| **BR-BERKAS-04** | Berkas disimpan di perangkat hanya bila mahasiswa menekan unduh; unggahan dihapus dari cache setelah sukses |

### 3.7.4 LMS

| ID | Aturan |
|---|---|
| **BR-LMS-01** | Pengumpulan setelah tenggat ditandai `TERLAMBAT` tetapi tetap dapat dikirim |
| **BR-LMS-02** | Satu tugas menerima satu pengumpulan aktif; pengumpulan baru menimpa yang lama dan menyimpan riwayat |
| **BR-LMS-03** | Materi yang sudah diunduh tidak dihapus otomatis; hanya lewat `F-SET-04` |

### 3.7.5 Jadwal

| ID | Aturan |
|---|---|
| **BR-JAD-01** | Satu mata kuliah dapat punya lebih dari satu sesi (teori + praktikum) dengan jadwal berbeda |
| **BR-JAD-02** | Jadwal yang ditampilkan hanya semester aktif, kecuali mahasiswa memilih semester lain |

### 3.7.6 Umum

| ID | Aturan |
|---|---|
| **BR-CR-01** | Status `SENDING` lebih tua dari 60 detik dipulihkan menjadi `FAILED` saat aplikasi dibuka |
| **BR-CR-02** | Pengiriman ulang memakai `clientReportId` yang sama sehingga server tidak menduplikasi |
| **BR-AUTH-01** | Sesi kedaluwarsa (token > 30 hari atau ditolak server) memaksa layar masuk, tanpa menghapus data lokal |
| **BR-OFF-01** | Data yang dibaca dari cache wajib menampilkan waktu sinkron terakhir |

---

## 3.8 Matriks Ketergantungan Aturan

Aturan mana yang harus diuji lebih dulu — karena bila aturan dasar salah, turunannya ikut salah.

```
BR-KRS-01 (periode)
   └── BR-KRS-02 (batas SKS)
         └── BR-KRS-03 (bentrok)      ← paling sering salah
               ├── BR-KRS-04 (prasyarat)
               ├── BR-KRS-05 (kapasitas)
               └── BR-KRS-07 (duplikat)

BR-NIL-01 (pemetaan nilai)
   └── BR-NIL-02 (IPK)   ← paling mudah salah pembulatan
         ├── BR-NIL-03 (mengulang)
         └── BR-NIL-04 (SKS lulus)
```

Urutan pengerjaan tes mengikuti urutan ini.

## Bukti

- [x] `BR-CR-01` dan `BR-CR-02` sudah diimplementasikan dan diuji pada modul lama (`test/laporan_test.dart`, 9 tes lulus)
- [ ] Tes aturan `BR-KRS-*` — `[BELUM ADA]`
- [ ] Tes aturan `BR-NIL-*` — `[BELUM ADA]`