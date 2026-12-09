# Bab 2 — Model Fungsional dan Interaksi

## 2.1 Cara Membaca Bab Ini

Setiap modul ditulis dengan pola yang sama:

- **Tujuan** — satu kalimat, kenapa modul ini ada.
- **Fungsi** — tabel fungsi ber-ID `F-<modul>-<nn>` dengan prioritas.
- **Interaksi** — layar dan gerakan yang dipakai, memakai konvensi iOS 26.
- **Sumber data** — entitas yang dibaca/ditulis.
- **Keadaan** — kondisi layar saat kosong, memuat, galat, dan berhasil.

Prioritas memakai MoSCoW: **M** (Must), **S** (Should), **C** (Could).

---

## 2.2 Modul: Entri KRS — `F-KRS`

**Tujuan:** mahasiswa mengisi rencana studi semester depan tanpa membuka laptop.

| ID | Fungsi | Prioritas |
|---|---|---|
| F-KRS-01 | Menampilkan daftar mata kuliah yang ditawarkan, dikelompokkan per semester dan program studi | M |
| F-KRS-02 | Mencari mata kuliah berdasarkan nama, kode, atau dosen | M |
| F-KRS-03 | Menambahkan mata kuliah ke keranjang rencana studi | M |
| F-KRS-04 | Menghapus mata kuliah dari keranjang | M |
| F-KRS-05 | Menampilkan penghitung SKS berjalan terhadap batas maksimum | M |
| F-KRS-06 | Memvalidasi bentrok jadwal antar mata kuliah terpilih | M |
| F-KRS-07 | Memvalidasi prasyarat mata kuliah | S |
| F-KRS-08 | Menyimpan KRS sebagai draf lokal | M |
| F-KRS-09 | Mengirim KRS final ke server dan menampilkan nomor bukti | M |
| F-KRS-10 | Menampilkan status persetujuan setelah dikirim (menunggu/disetujui/ditolak + alasan) | S |
| F-KRS-11 | Membatalkan KRS yang masih berstatus menunggu | C |

**Interaksi**

- Tab **KRS** → tombol mengambang **Tambah** membuka bottom sheet daftar mata kuliah.
- Mengetuk satu mata kuliah: *context menu* (iOS) / *long press* (Android) berisi **Lihat detail**, **Tambah ke rencana**, **Bandingkan jadwal**.
- Penghitung SKS menempel di toolbar atas sebagai pil kaca tipis; berubah merah saat melewati batas.
- Penolakan aturan muncul sebagai *alert* native, bukan snackbar — karena ini keputusan yang harus dibaca.

**Sumber data:** `EN-MK`, `EN-KRS`, `EN-JADWAL`
**Keadaan:** kosong (belum ada penawaran), memuat, galat jaringan (tampilkan draf lokal), bentrok (`BR-KRS-03`), sukses.

---

## 2.3 Modul: Lihat KRS — `F-LKRS`

**Tujuan:** mahasiswa memeriksa KRS yang sudah disetujui, termasuk semester lampau.

| ID | Fungsi | Prioritas |
|---|---|---|
| F-LKRS-01 | Menampilkan KRS aktif beserta status persetujuannya | M |
| F-LKRS-02 | Menampilkan riwayat KRS per semester (pemilih semester) | M |
| F-LKRS-03 | Menampilkan rincian per mata kuliah: kode, SKS, dosen, jadwal, ruang | M |
| F-LKRS-04 | Menghitung dan menampilkan total SKS semester terpilih | M |
| F-LKRS-05 | Mengekspor KRS ke PDF | C |

**Interaksi:** daftar bertingkat (kelompok per mata kuliah) dengan *disclosure chevron*. Geser ke kiri pada baris → **Lihat jadwal**.

**Sumber data:** `EN-KRS`, `EN-MK`

---

## 2.4 Modul: Lihat KHS — `F-KHS`

**Tujuan:** mahasiswa melihat hasil studi per semester beserta indeks prestasi.

| ID | Fungsi | Prioritas |
|---|---|---|
| F-KHS-01 | Menampilkan nilai per mata kuliah (huruf dan angka) per semester | M |
| F-KHS-02 | Menampilkan IPS semester dan IPK kumulatif | M |
| F-KHS-03 | Menampilkan total SKS lulus dan SKS ditempuh | M |
| F-KHS-04 | Membandingkan IPS antar semester dalam grafik batang | S |
| F-KHS-05 | Menyorot mata kuliah dengan nilai di bawah ambang | S |

**Interaksi:** pemilih semester berupa *segmented control* di toolbar. Grafik memakai bilah sederhana, bukan pustaka grafik berat — sesuai `NF-PERF-02`.

**Sumber data:** `EN-KHS`, `EN-MK`

---

## 2.5 Modul: Rekap Nilai — `F-NIL`

**Tujuan:** satu layar yang menjawab "berapa nilai saya sejauh ini" tanpa membuka tiap semester.

| ID | Fungsi | Prioritas |
|---|---|---|
| F-NIL-01 | Menampilkan tabel seluruh mata kuliah lintas semester | M |
| F-NIL-02 | Menyaring berdasarkan semester, status kelulusan, atau rentang nilai | M |
| F-NIL-03 | Mengurutkan berdasarkan nama, SKS, atau nilai | S |
| F-NIL-04 | Menampilkan distribusi nilai dalam bentuk ringkasan (A/B/C/D/E) | S |
| F-NIL-05 | Menampilkan proyeksi: "bila semester ini begini, IPK jadi begini" | C |

**Interaksi:** tabel dapat digulir mendatar; baris judul menempel (*sticky header*). Ketuk pemilik nilai → *context menu* berisi **Salin nilai** dan **Lihat KHS semester ini**.

**Sumber data:** `EN-KHS`

---

## 2.6 Modul: Kuliah Kerja Praktik — `F-KKP`

**Tujuan:** mahasiswa tahu persis di tahap mana KKP-nya, dan apa langkah berikutnya.

| ID | Fungsi | Prioritas |
|---|---|---|
| F-KKP-01 | Menampilkan status KKP dalam peta tahap (pengajuan → surat → pelaksanaan → laporan → sidang → selesai) | M |
| F-KKP-02 | Menampilkan data tempat magang: nama instansi, alamat, pembimbing lapangan | M |
| F-KKP-03 | Mengunggah berkas persyaratan (proposal, surat balasan, laporan) | M |
| F-KKP-04 | Menampilkan status verifikasi tiap berkas | M |
| F-KKP-05 | Mencatat log harian kegiatan magang | S |
| F-KKP-06 | Menampilkan sisa hari terhadap tenggat tahap aktif | S |
| F-KKP-07 | Menampilkan catatan revisi dari pembimbing | C |

**Interaksi:** peta tahap berbentuk *stepper vertikal* dengan garis penghubung. Tahap aktif memakai kaca; tahap selesai memakai centang; tahap mendatang memakai warna solid redup (bukan kaca — larangan `NF-UI-03`). Ketuk kartu berkas → bottom sheet berisi pratinjau, unggah ulang, dan riwayat versi.

**Sumber data:** `EN-KKP`, `EN-BERKAS`

---

## 2.7 Modul: Kuliah Kerja Nyata — `F-KKN`

**Tujuan:** sama seperti KKP, tetapi untuk KKN yang sifatnya berkelompok.

| ID | Fungsi | Prioritas |
|---|---|---|
| F-KKN-01 | Menampilkan status KKN dalam peta tahap | M |
| F-KKN-02 | Menampilkan lokasi dan kelompok KKN beserta anggota | M |
| F-KKN-03 | Menampilkan dosen pembimbing lapangan | M |
| F-KKN-04 | Mengunggah berkas persyaratan dan laporan akhir | M |
| F-KKN-05 | Mencatat log kegiatan harian kelompok | S |
| F-KKN-06 | Menampilkan status verifikasi berkas | M |

**Interaksi:** identik dengan KKP (komponen bersama), dibedakan pada data kelompok. Ini keputusan arsitektur: satu komponen `TahapProgress`, dua konfigurasi.

**Sumber data:** `EN-KKN`, `EN-BERKAS`

---

## 2.8 Modul: Skripsi — `F-SKR`

**Tujuan:** memantau progres skripsi dari pengajuan judul hingga sidang.

| ID | Fungsi | Prioritas |
|---|---|---|
| F-SKR-01 | Menampilkan judul yang diajukan beserta status penerimaan | M |
| F-SKR-02 | Menampilkan dosen pembimbing I dan II | M |
| F-SKR-03 | Menampilkan peta tahap: judul → proposal → bab → sidang → revisi → selesai | M |
| F-SKR-04 | Mengunggah dokumen per bab | M |
| F-SKR-05 | Menampilkan riwayat bimbingan (tanggal, catatan, status) | S |
| F-SKR-06 | Menampilkan sisa masa berlaku skripsi terhadap tenggat kampus | S |
| F-SKR-07 | Menampilkan syarat sidang yang sudah dan belum terpenuhi | S |

**Interaksi:** linimasa bimbingan berbentuk *timeline* dengan penanda bulan. Unggahan bab memakai bottom sheet dengan daftar berkas dan status centang.

**Sumber data:** `EN-SKRIPSI`, `EN-BERKAS`

---

## 2.9 Modul: Jadwal Kuliah — `F-JDK`

**Tujuan:** jadwal mingguan yang bisa dibaca dalam dua detik.

| ID | Fungsi | Prioritas |
|---|---|---|
| F-JDK-01 | Menampilkan jadwal dalam dua bentuk: daftar per hari dan tampilan pekan | M |
| F-JDK-02 | Menyorot kelas yang sedang atau akan berlangsung | M |
| F-JDK-03 | Menampilkan jam, ruang, dosen, dan jenis kelas (teori/praktikum) | M |
| F-JDK-04 | Menyaring hanya jadwal semester aktif | M |
| F-JDK-05 | Membuka lokasi ruang pada peta bila koordinat tersedia | C |
| F-JDK-06 | Pengingat lokal H-30 menit sebelum kelas | S |

**Interaksi:** hari aktif dipilih lewat *segmented control* di bawah toolbar. Baris jadwal memakai kartu semi-transparan solid (bukan kaca di atas kaca). Kelas berlangsung memakai penanda tepi berwarna.

**Sumber data:** `EN-JADWAL`

---

## 2.10 Modul: Jadwal Ujian — `F-JDU`

**Tujuan:** tidak ada lagi mahasiswa yang salah ruang atau salah jam saat ujian.

| ID | Fungsi | Prioritas |
|---|---|---|
| F-JDU-01 | Menampilkan jadwal ujian (UTS/UAS) per mata kuliah | M |
| F-JDU-02 | Menampilkan tanggal, jam, ruang, dan jenis ujian | M |
| F-JDU-03 | Menampilkan hitung mundur ke ujian terdekat | M |
| F-JDU-04 | Menandai ujian yang berdekatan (dua ujian di hari sama) | S |
| F-JDU-05 | Menambahkan ujian ke kalender perangkat | C |

**Interaksi:** kartu besar untuk ujian terdekat dengan hitung mundur; sisanya daftar. Ketuk kartu → context menu **Tambah ke Kalender**, **Salin ruang**.

**Sumber data:** `EN-JADWAL`

---

## 2.11 Modul: LMS — `F-LMS`

**Tujuan:** materi, tugas, dan pengumuman mata kuliah dalam satu tempat yang juga bisa dibuka offline.

| ID | Fungsi | Prioritas |
|---|---|---|
| F-LMS-01 | Menampilkan daftar mata kuliah yang punya ruang LMS | M |
| F-LMS-02 | Menampilkan materi per pertemuan (berkas dan tautan) | M |
| F-LMS-03 | Mengunduh materi untuk dibuka tanpa jaringan | M |
| F-LMS-04 | Menampilkan daftar tugas beserta tenggat | M |
| F-LMS-05 | Mengunggah jawaban tugas | M |
| F-LMS-06 | Menampilkan status pengumpulan dan nilai tugas | S |
| F-LMS-07 | Menampilkan pengumuman dari dosen | S |
| F-LMS-08 | Menghitung sisa waktu menuju tenggat tugas | S |

**Interaksi:** tiga tab di dalam modul: **Materi**, **Tugas**, **Pengumuman**. Berkas yang sudah diunduh diberi penanda unduh penuh; yang belum, penanda awan. Unggah tugas memakai bottom sheet dengan pemilih berkas native.

**Sumber data:** `EN-KURSUS`, `EN-MATERI`, `EN-TUGAS`

---

## 2.12 Modul: Kalender Akademik — `F-KAL`

**Tujuan:** satu sumber kebenaran untuk "tanggal berapa ini sebenarnya".

| ID | Fungsi | Prioritas |
|---|---|---|
| F-KAL-01 | Menampilkan kalender bulanan dengan penanda agenda | M |
| F-KAL-02 | Menampilkan daftar agenda pada tanggal terpilih | M |
| F-KAL-03 | Menampilkan daftar agenda penting semester (awal kuliah, UTS, UAS, libur) | M |
| F-KAL-04 | Menyorot agenda yang jatuh dalam 7 hari ke depan | S |
| F-KAL-05 | Menyaring agenda berdasarkan jenis | C |

**Interaksi:** kalender grid dengan sudut squircle besar; hari beragenda memakai titik berwarna sesuai jenis. Geser bulan dengan gerakan mendatar.

**Sumber data:** `EN-AGENDA`

---

## 2.13 Modul: Pengaturan — `F-SET`

**Tujuan:** mahasiswa mengendalikan aplikasinya sendiri, dan tahu apa yang tersimpan di perangkatnya.

| ID | Fungsi | Prioritas |
|---|---|---|
| F-SET-01 | Menampilkan profil: nama, NIM, program studi, angkatan, foto | M |
| F-SET-02 | Memilih tema terang/gelap/mengikuti sistem | M |
| F-SET-03 | Mengatur notifikasi lokal (jadwal, tenggat, ujian) | M |
| F-SET-04 | Menampilkan pemakaian penyimpanan dan tombol bersihkan unduhan | M |
| F-SET-05 | Mengosongkan antrean gagal dan data lokal | M |
| F-SET-06 | Menampilkan versi aplikasi, status backend, dan halaman tentang | M |
| F-SET-07 | Keluar akun | M |
| F-SET-08 | Memilih server (demo lokal / kampus) untuk keperluan praktikum | S |

**Interaksi:** daftar pengaturan bergaya *inset grouped* iOS, dengan ikon berujung squircle. Aksi berbahaya (keluar, hapus data) memakai alert konfirmasi native.

**Sumber data:** `EN-PENGGUNA`, preferensi lokal

---

## 2.14 Modul Lama: Catatan Perkuliahan — `F-CAT`

**Tujuan:** mempertahankan fungsi asli StudyLog. Tidak ada yang dihapus.

| ID | Fungsi | Prioritas |
|---|---|---|
| F-CAT-01 | Menampilkan daftar catatan | M |
| F-CAT-02 | Menambah catatan (mata kuliah, judul, isi) | M |
| F-CAT-03 | Melihat detail catatan | M |
| F-CAT-04 | Mengubah dan menghapus catatan | S |
| F-CAT-05 | Menyimpan catatan ke SQLite agar bertahan setelah aplikasi ditutup | S |

Kebutuhan terkait: `F-CAT-05` menutup kesenjangan yang sudah diketahui — catatan saat ini hanya di memori dan hilang saat aplikasi ditutup.

---

## 2.15 Modul Lama: Laporan Fasilitas — `F-CR`

**Tujuan:** mempertahankan Campus Report utuh, termasuk seluruh bukti ujinya.

| ID | Fungsi | Status |
|---|---|---|
| F-CR-01 | Membuat laporan (judul, kategori, deskripsi, prioritas) | Sudah ada |
| F-CR-02 | Melampirkan foto dari kamera | Sudah ada |
| F-CR-03 | Melampirkan koordinat | Sudah ada |
| F-CR-04 | Menyimpan laporan lokal berstatus DRAFT | Sudah ada |
| F-CR-05 | Mengirim ke API dengan kunci idempoten `clientReportId` | Sudah ada |
| F-CR-06 | Menampilkan status SENDING/SUCCESS/FAILED | Sudah ada |
| F-CR-07 | Mengirim ulang laporan gagal | Sudah ada |
| F-CR-08 | Memulihkan status SENDING yang tertinggal saat aplikasi dibuka | Sudah ada |
| F-CR-09 | Menghapus laporan | Sudah ada |

Bukti: 9 unit test lulus, 5 tes backend lulus, alur diuji pada perangkat fisik.

---

## 2.16 Peta Navigasi

Struktur akhir: **TabBar 5 tab** dengan halaman bertumpuk di dalam masing-masing.

```
Tab 1  BERANDA      Ringkasan hari ini, ujian terdekat, tugas mendekati tenggat
Tab 2  AKADEMIK     KRS · KHS · Rekap Nilai · Jadwal Kuliah · Jadwal Ujian · Kalender
Tab 3  LMS          Materi · Tugas · Pengumuman
Tab 4  TUGAS AKHIR  KKP · KKN · Skripsi
Tab 5  LAINNYA      Catatan · Laporan Fasilitas · Pengaturan
```

Alasan pemisahan ini: lima tab adalah batas atas yang masih nyaman di iOS. Dua belas modul baru tidak mungkin menjadi dua belas tab — jadi dikelompokkan menurut **waktu pemakaian**, bukan menurut jenis data.

## 2.17 Matriks Keterlacakan Fungsi → Bab Lain

| Kelompok fungsi | Aturan bisnis terkait | Kebutuhan nonfungsional |
|---|---|---|
| `F-KRS-*` | `BR-KRS-01` … `BR-KRS-06` | `NF-PERF-01`, `NF-DATA-02` |
| `F-LKRS-*`, `F-KHS-*`, `F-NIL-*` | `BR-NIL-01`, `BR-NIL-02` | `NF-PERF-02` |
| `F-KKP-*`, `F-KKN-*`, `F-SKR-*` | `BR-BERKAS-01` … `BR-BERKAS-03` | `NF-STORE-01` |
| `F-LMS-*` | `BR-LMS-01`, `BR-LMS-02` | `NF-STORE-02`, `NF-OFF-01` |
| `F-JDK-*`, `F-JDU-*`, `F-KAL-*` | `BR-JAD-01` | `NF-OFF-01` |
| `F-SET-*` | — | `NF-SEC-01` |
| `F-CR-*` | `BR-CR-01` (idempoten) | `NF-OFF-02` |