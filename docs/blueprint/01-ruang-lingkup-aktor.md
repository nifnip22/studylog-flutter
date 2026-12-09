# Bab 1 — Ruang Lingkup dan Aktor

## 1.1 Latar Belakang

StudyLog lahir sebagai aplikasi praktikum: mencatat perkuliahan dan melaporkan fasilitas kampus. Kedua hal itu berjalan, tetapi tidak saling terhubung — mahasiswa mencatat di satu tempat, mencari jadwal di grup WhatsApp, menanyakan nilai ke dosen, mengecek KRS di situs yang harus dibuka di laptop, dan menanyakan status KKP ke koordinator secara langsung.

Perombakan ini mengubah StudyLog dari "aplikasi catatan" menjadi **SIAM Mobile** — satu pintu untuk kebutuhan akademik mahasiswa sehari-hari. Yang lama tidak dibuang; keduanya menjadi dua modul di dalam kerangka baru.

## 1.2 Tujuan Proyek

| ID | Tujuan |
|---|---|
| T-01 | Menyatukan seluruh kebutuhan akademik mahasiswa dalam satu aplikasi seluler |
| T-02 | Menghapus ketergantungan pada laptop untuk urusan administratif ringan (KRS, KHS, rekap nilai) |
| T-03 | Memberi kejelasan status untuk proses panjang: KKP, KKN, skripsi |
| T-04 | Menaikkan mutu rasa (feel) aplikasi ke standar iOS, tanpa meninggalkan Android |
| T-05 | Menjaga aplikasi tetap berguna saat jaringan kampus buruk |

## 1.3 Ruang Lingkup

### 1.3.1 Termasuk (in scope)

| Kelompok | Isi |
|---|---|
| Modul akademik baru | Entri KRS, Lihat KRS, Lihat KHS, Rekap Nilai, Jadwal Kuliah, Jadwal Ujian, Kalender Akademik |
| Modul tugas akhir | KKP, KKN, Skripsi |
| Modul pembelajaran | LMS (materi, tugas, pengumuman) |
| Modul aplikasi | Pengaturan (tema, akun, notifikasi, penyimpanan, tentang) |
| Modul lama yang dipertahankan | Catatan perkuliahan, Laporan Fasilitas (Campus Report) |
| Fondasi | Perombakan UI ke iOS 26 liquid glass, Impeller, arsitektur offline-first |

### 1.3.2 Tidak termasuk (out of scope)

Ditulis eksplisit supaya tidak jadi harapan palsu di sidang.

| Di luar lingkup | Alasan |
|---|---|
| Aplikasi untuk dosen dan staf | Fokus porsi ini adalah sisi mahasiswa; sisi pengelola ada di sistem kampus |
| Pembayaran UKT / keuangan | Butuh integrasi gateway, di luar kapasitas satu semester |
| Pengisian KRS oleh admin kurikulum | Milik sistem akademik pusat |
| Chat / pesan real-time antar mahasiswa | Bukan kebutuhan akademik inti, membuka ranah sosial |
| Absensi berbasis geofence atau NFC | Butuh perangkat keras dan izin lokasi latar belakang |
| Integrasi SSO kampus asli | Bergantung ketersediaan API institusi — lihat `OD-01` |
| Versi web | Cakupan seluler saja |

## 1.4 Aktor

| ID | Aktor | Deskripsi | Hak utama |
|---|---|---|---|
| **AC-MHS** | Mahasiswa | Pengguna utama, pemilik akun | Membaca seluruh data pribadinya; mengisi KRS; mengunggah berkas KKP/KKN/Skripsi |
| **AC-DOS** | Dosen | Dosen pengampu / pembimbing | *Tampilan saja* — hanya melihat, tidak ada di fase ini |
| **AC-ADM** | Admin Akademik | Pengelola KRS dan KHS di sisi kampus | *Tampilan saja* — mensimulasikan sumber data |
| **AC-SIS** | Sistem Akademik | Bukan manusia — sumber data kebenaran (API) | Menyediakan data KRS, KHS, jadwal, kalender |
| **AC-LMS** | Sistem LMS | Bukan manusia — penyedia materi dan tugas | Menyediakan daftar kursus, materi, tenggat |

Catatan penting: dalam fase praktikum ini **hanya `AC-MHS` yang benar-benar dibangun**. Dua aktor manusia lain dirujuk sebagai sumber data dan muncul di dokumen arsitektur, bukan di kode. Ini yang membuat proyek selesai dalam satu semester tanpa mengarang kebutuhan yang tidak akan diuji.

## 1.5 Peta Perjalanan Mahasiswa

Enam tahap yang dilalui satu mahasiswa dalam satu semester, dan modul yang menyertainya.

```
PRA-SEMESTER     →  AWAL SEMESTER   →  SELAMA KULIAH  →  UJIAN       →  AKHIR      →  TUGAS AKHIR
Kalender Akademik   Entri KRS           Jadwal Kuliah     Jadwal Ujian   Lihat KHS    KKP
                    Lihat KRS           LMS               Rekap Nilai    Kalender     KKN
                    Pengaturan          Catatan                          Pengaturan   Skripsi
                                        Laporan Fasilitas
```

Inilah alasan tata letak TabBar ditentukan urutan ini, bukan urutan abjad fitur.

## 1.6 Asumsi dan Ketergantungan

| ID | Asumsi | Dampak bila salah |
|---|---|---|
| AS-01 | Data akademik tersedia lewat REST JSON | Bila hanya ada scraper situs, lapisan API harus ditulis ulang |
| AS-02 | Mahasiswa memakai Android 8+ atau iOS 13+ | Ikon adaptif dan API Impeller tidak berlaku di bawahnya |
| AS-03 | Satu semester: ±16 minggu efektif | Memotong jumlah sprint |
| AS-04 | Server kampus kadang lambat/tidak stabil | Justifikasi seluruh rancangan offline-first |
| AS-05 | Tim berlima, kapasitas ±10 jam/orang/minggu | Menentukan besarnya potongan lingkup per sprint |

## 1.7 Pembatasan yang Disengaja

Keputusan untuk **membatasi** adalah bagian dari desain, bukan kekurangan.

1. **Satu pengguna per perangkat.** Tidak ada multi-akun dalam satu sesi. Menyederhanakan penyimpanan lokal secara drastis.
2. **Baca-lebih-banyak daripada tulis.** Dari 12 modul baru, hanya KRS, LMS-pengumpulan tugas, dan tiga modul tugas akhir yang menulis data. Sisanya baca.
3. **Tanpa notifikasi push sungguhan di v1.** Pengingat dihitung lokal dari tenggat yang sudah tersimpan.
4. **Tanpa unggah berkas besar.** Batas unggah 10 MB per berkas; gambar dikompres sebelum dikirim.

## Bukti

- [x] Repositori dapat dibuka publik: `studylog-flutter`
- [x] Modul lama berjalan di perangkat fisik (Android 14) — tangkapan layar ada di `D:\Project\Personal\tugas kuliah\SS 00` … `SS 14`
- [ ] Repositori publik untuk SIAM Mobile — `[BELUM ADA]`