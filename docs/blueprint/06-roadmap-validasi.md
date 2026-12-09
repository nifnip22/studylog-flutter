# Bab 6 — Roadmap dan Validasi

## 6.1 Bentuk Roadmap

Semester dibagi **8 sprint dua pekanan** (±16 minggu efektif, sesuai asumsi `AS-03`). Setiap sprint punya satu hasil nyata yang bisa ditunjukkan, bukan sekadar "progres berjalan".

Aturan: **setiap sprint harus menghasilkan sesuatu yang bisa dilihat dosen atau dijalankan.**

## 6.2 Sprint

### Sprint 0 — Fondasi (pekan 1–2)
- Cabang `dev/siam` dibuat dari `main`; cabang fitur per anggota.
- Struktur folder §4.3 ditanam; Impeller diverifikasi aktif di Android dan iOS.
- Tema warna Universitas Mulia + skala sudut squircle + komponen kaca dasar.
- Gerbang rute dan lapisan `Result`/`Galat` berdiri.
- CI sederhana: `flutter analyze` + `flutter test` pada setiap pull request.

**Hasil yang dapat ditunjukkan:** aplikasi kosong yang bisa dibuka, dengan tab bar adaptif dan satu kartu kaca contoh.

### Sprint 1 — Kerangka Akademik (pekan 3–4)
- Rangka dasar Akademik, LMS, Tugas Akhir, dan Lainnya; tiap tab berisi layar kosong yang sudah rapi.
- Basis data berversi + migrasi pertama, menjalankan pola lima kolom §4.4.
- Modul Pengaturan versi awal: profil, tema, tentang.

**Hasil:** lima tab dapat ditekan, tema terang/gelap berpindah.

### Sprint 2 — Akademik Baca (pekan 5–6)
- Jadwal Kuliah, Jadwal Ujian, Kalender Akademik.
- KHS dan Rekap Nilai (baca saja, dari backend demo).
- Cache lokal + penanda "terakhir sinkron".

**Hasil:** jadwal dan nilai tampil, lalu tetap tampil saat mode pesawat.

### Sprint 3 — KRS (pekan 7–8)
- Entri KRS lengkap dengan keranjang, penghitung SKS, dan validasi `BR-KRS-02` … `BR-KRS-05`.
- Lihat KRS + riwayat semester.
- Tes aturan KRS (`NF-DEV-02`).

**Hasil:** demo penolakan bentrok jadwal dan penolakan kelebihan SKS di depan kelas.

### Sprint 4 — LMS (pekan 9–10)
- Daftar kursus, materi, tugas, pengumuman.
- Unduh materi untuk mode luring (`NF-STORE-02`).
- Unggah jawaban tugas.

**Hasil:** satu tugas dapat diunduh, dikerjakan, dan dikumpulkan dari perangkat.

### Sprint 5 — Tugas Akhir (pekan 11–12)
- Komponen bersama `TahapProgress`.
- KKP, KKN, Skripsi dalam tiga konfigurasi.
- Antrean unggah berkas dengan idempotensi (`BR-BERKAS-02`).

**Hasil:** unggah berkas, putus jaringan, lanjutkan — tidak ada duplikat.

### Sprint 6 — Perombakan UI dan Poles (pekan 13–14)
- Sapuan seluruh layar ke komponen kaca dan kerangka iOS 26.
- Audit `NF-UI-01` … `NF-UI-06`: pencarian kaca bertumpuk, jarak, latar.
- Audit aksesibilitas `NF-A11Y-*`.

**Hasil:** tangkapan layar Android dan iOS berdampingan untuk sepuluh layar utama.

### Sprint 7 — Penguncian dan Validasi (pekan 15–16)
- Perbaikan cacat, penyelesaian tes, penyetelan laporan.
- Dokumen Word final, PPT 10 slide, tautan repositori.
- Latihan demo.

**Hasil:** paket lengkap siap dikirim ke dosen.

## 6.3 Milestone

| Milestone | Akhir pekan | Syarat lulus |
|---|---|---|
| M1 Kerangka berdiri | 4 | Lima tab, tema, CI hijau |
| M2 Data akademik terbaca | 8 | Jadwal, nilai, KRS berjalan dari backend demo |
| M3 Fitur lengkap | 12 | 12 modul baru semuanya ada, meski belum dipoles |
| M4 Rasa iOS | 14 | Audit UI nonfungsional lulus |
| M5 Serah | 16 | Dokumen + PPT + repositori siap |

## 6.4 Strategi Validasi

Piramida pengujian — semakin ke bawah semakin banyak dan semakin cepat.

```
        /\         DEMO DI KELAS  (5 skenario, dijalankan langsung)
       /  \
      /____\       UJI TERIMA PENGGUNA  (5 mahasiswa mencoba, 10 menit)
     /      \
    /________\     TES WIDGET  (per layar: kosong · memuat · galat · sukses)
   /          \
  /____________\   TES ATURAN DAN MODEL  (BR-* dan pemetaan nilai, fungsi murni)
```

### 6.4.1 Tes Aturan (paling banyak)

Fungsi murni di `domain/aturan/`. Karena tidak menyentuh Flutter maupun jaringan, tesnya berjalan dalam milidetik.

Wajib ada untuk: `BR-KRS-02` batas SKS, `BR-KRS-03` bentrok jadwal, `BR-NIL-01` pemetaan nilai, `BR-NIL-02` perhitungan IPK, `BR-BERKAS-01` batas ukuran, `BR-CR-01` pemulihan status menggantung.

### 6.4.2 Uji Terima Pengguna

Lima mahasiswa, lima tugas, tanpa diarahkan:

1. Cari kelas hari Selasa dan sebutkan ruangnya.
2. Lihat IPK semester lalu.
3. Tambahkan dua mata kuliah yang bentrok jadwalnya → **harus ditolak**.
4. Unduh satu materi → matikan jaringan → buka materi itu.
5. Unggah satu berkas ke skripsi.

Yang dicatat: waktu penyelesaian dan jumlah kali bertanya. Bila lebih dari satu dari lima perlu diarahkan pada tugas 1 atau 2, navigasi perlu disederhanakan.

### 6.4.3 Lima Skenario Demo

Dijalankan langsung di depan dosen, berurutan dari yang paling meyakinkan:

1. **KRS ditolak karena bentrok** — memperlihatkan aturan bisnis berjalan, bukan sekadar tampilan.
2. **Mode pesawat** — jadwal dan nilai tetap terbaca (menutup `SG-01`).
3. **Unggah berkas dengan jaringan diputus di tengah** — dilanjutkan, tidak ada duplikat (menutup `SG-02`, `BR-BERKAS-02`).
4. **Mode gelap + efek kaca** — memperlihatkan perombakan UI (menutup `SG-03`).
5. **Gulir daftar 500 baris dengan penghitung frame** — memperlihatkan `NF-PERF-02`.

Butir 5 sengaja ditaruh terakhir: angka frame di layar adalah bukti yang paling sulit dibantah.

## 6.5 Definisi Selesai untuk Satu Fitur

Sebuah fitur disebut selesai hanya bila **seluruh** butir ini terpenuhi:

- [ ] Layar menangani empat keadaan: kosong, memuat, galat, sukses
- [ ] Membaca dari cache lebih dulu, jaringan di latar
- [ ] Aturan bisnis terkait punya tes yang lulus
- [ ] `flutter analyze` bersih untuk berkas yang disentuh
- [ ] Ada tes widget minimal satu per layar baru
- [ ] Tampil benar di mode terang dan gelap
- [ ] Diaudit terhadap `NF-UI-03` (tidak ada kaca bertumpuk)
- [ ] Digabung lewat pull request dengan deskripsi berisi tangkapan layar

## 6.6 Risiko dan Penanganan

| ID | Risiko | Dampak | Penanganan |
|---|---|---|---|
| R-01 | API kampus tidak tersedia atau tidak terdokumentasi | Seluruh modul akademik kehilangan sumber data | Backend demo dengan kontrak identik (§4.9); penggantian hanya URL |
| R-02 | Impeller bermasalah pada perangkat tertentu | Efek kaca tersendat | Uji pada minimal dua perangkat; sediakan jalur cadangan tanpa blur |
| R-03 | Anggota tim tidak dapat menyelesaikan porsi fiturnya | Milestone M3 meleset | Porsi terikat komponen, bukan hari; Lead menutup kekurangan tanpa mengubah jumlah kontribusi tercatat |
| R-04 | Perombakan UI memecahkan layar modul lama | `SG-06` gagal | Modul Campus Report dan Catatan dikunci tes sebelum sapuan UI dimulai |
| R-05 | Ukuran aplikasi membengkak | `NF-PERF-05` gagal | Audit APK di akhir setiap sprint; buang aset tak terpakai |
| R-06 | Data pengguna hilang saat pembaruan | Kepercayaan hancur | Migrasi berversi + uji pembaruan dengan data contoh (`NF-DATA-03`) |

## 6.7 Irama Kerja Tim

| Ritme | Kapan | Isi |
|---|---|---|
| Rapat sprint | Senin pekan ganjil, 30 menit | Tetapkan hasil sprint, bagi kartu kerja |
| Pembagian harian | Setiap hari kerja | Tiga baris: kemarin, hari ini, penghalang |
| Tinjauan sprint | Jumat pekan genap, 30 menit | Tunjukkan hasil, bukan cerita |
| Tarik permintaan | Setiap penggabungan | Minimal satu peninjau, selain penulis |

Aturan sederhana yang menyelamatkan proyek: **tidak ada cabang yang hidup lebih dari satu pekan tanpa penggabungan.** Cabang panjang adalah tempat konflik berkembang biak.

## Bukti

- [x] Irama kerja dan penggabungan lewat pull request sudah dijalankan pada modul Campus Report (commit `802406f`, `5197f0f`, `4dffd22`)
- [ ] Pembagian kartu kerja per sprint — lihat `10-outline-ppt-10-slide.md` (belum) dan `08-pembagian-tugas.md` (belum) — `[BELUM DIBUAT]`