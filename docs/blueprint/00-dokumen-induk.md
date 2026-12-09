# 00 — Dokumen Induk Proyek v0.1

## 0.1 Dasar dan Status Dokumen

### Dasar penyusunan

Blueprint ini disusun dari empat sumber:

1. **Kode yang sudah ada** — repositori `studylog-flutter`, branch `main` dan `integrasi-campus-report`. Isinya: kerangka StudyLog (catatan perkuliahan + penyimpanan sementara) dan modul **Campus Report** (laporan fasilitas offline-first dengan SQLite, kamera, lokasi, API demo).
2. **Workbook Praktikum 2** yang sudah dikerjakan — menjadi bukti bahwa pola arsitektur yang dipakai di Campus Report (lokal dulu, kirim belakangan, status berjenjang) sudah pernah diuji dan lulus 9 unit test.
3. **Daftar fitur baru** dari Project Lead: 12 modul akademik.
4. **Arahan UI remake**: iOS 26 UIKit, liquid glass, Impeller.

### Status dokumen

| Bagian | Status | Catatan |
|---|---|---|
| Bab 1 Ruang lingkup & aktor | **Draf lengkap** | Menunggu konfirmasi daftar aktor non-mahasiswa |
| Bab 2 Model fungsional | **Draf lengkap** | 12 modul baru + 2 modul lama, semua ber-ID |
| Bab 3 Alur kritis & aturan bisnis | **Draf lengkap** | Angka SKS/nilai masih asumsi, lihat `OD-02` |
| Bab 4 Arsitektur, data, API | **Draf lengkap** | Keputusan backend belum final, lihat `OD-01` |
| Bab 5 Kesenjangan & nonfungsional | **Draf lengkap** | Ambang performa masih usulan |
| Bab 6 Roadmap & validasi | **Draf lengkap** | Tanggal mengikuti kalender akademik, perlu disesuaikan |
| Bab 7 Register keputusan terbuka | **Hidup** | Diperbarui setiap sprint review |

### Riwayat versi

| Versi | Tanggal | Perubahan | Oleh |
|---|---|---|---|
| 0.1 | 2026-12 | Draf pertama: 7 bab, pembagian tugas, spesifikasi UI | Rengga |

---

## 0.2 Sasaran Keberhasilan

Sasaran ditulis supaya bisa dinilai lulus/tidak lulus, bukan sekadar semangat.

| ID | Sasaran | Ukuran keberhasilan | Cara membuktikan |
|---|---|---|---|
| **SG-01** | Seluruh modul akademik inti bisa dipakai tanpa jaringan | 8 dari 12 modul baru terbaca penuh saat mode pesawat | Rekaman layar + tes widget `offline` |
| **SG-02** | Alur KRS tidak bisa dilanggar aturannya | 0 celah dari 6 aturan `BR-KRS-*` saat diuji | Tes unit aturan + demo penolakan |
| **SG-03** | UI terasa seperti aplikasi iOS asli di dua platform | TabBar, Toolbar, Alert, Context Menu memakai widget native per platform | Tangkapan layar berdampingan Android vs iOS |
| **SG-04** | Aplikasi tetap 60 fps saat daftar panjang digulir | Frame time rata-rata < 16 ms pada daftar 500 baris | DevTools timeline + `--profile` |
| **SG-05** | Setiap anggota punya jejak kerja yang bisa diperiksa | ≥ 8 commit bermakna dan ≥ 2 pull request per orang | Grafik kontribusi GitHub + daftar PR |
| **SG-06** | Fitur lama tidak rusak oleh perombakan | 9 tes Campus Report + tes catatan tetap hijau | `flutter test` di CI |
| **SG-07** | Dokumen dan presentasi siap sebelum tenggat | Dokumen Word final + PPT 10 slide terkirim | Berkas terkirim ke dosen |

---

## 0.3 Cara Membaca Paket

Paket ini disusun berlapis, dari "apa" ke "bagaimana" ke "kapan".

```
README.md                → peta dan aturan main
  ├── 00 dokumen induk   → dasar, status, sasaran (SG-*)
  ├── 01 ruang lingkup   → batas proyek, aktor
  ├── 02 fungsional      → daftar fungsi (F-*)
  ├── 03 alur & aturan   → alur kritis + aturan bisnis (BR-*)
  ├── 04 arsitektur      → lapisan, entitas, kontrak API
  ├── 05 kesenjangan     → jarak dari kondisi kini + NF-*
  ├── 06 roadmap         → sprint, milestone, validasi
  └── 07 keputusan       → OD-* yang masih terbuka
```

### Konvensi penomoran

| Awalan | Arti | Contoh |
|---|---|---|
| `SG-` | Sasaran keberhasilan | `SG-03` |
| `AC-` | Aktor | `AC-MHS` |
| `F-` | Fungsi | `F-KRS-02` |
| `BR-` | Aturan bisnis | `BR-KRS-04` |
| `NF-` | Kebutuhan nonfungsional | `NF-PERF-01` |
| `OD-` | Keputusan terbuka | `OD-03` |
| `EN-` | Entitas data | `EN-KRS` |

### Pemetaan ke dokumen Word

| Bab Word | Sumber markdown |
|---|---|
| Bab 1 RUANG LINGKUP DAN AKTOR | `01-ruang-lingkup-aktor.md` |
| Bab 2 MODEL FUNGSIONAL DAN INTERAKSI | `02-model-fungsional.md` |
| Bab 3 ALUR KRITIS DAN ATURAN BISNIS | `03-alur-kritis-aturan-bisnis.md` |
| Bab 4 ARSITEKTUR, DATA DAN API | `04-arsitektur-data-api.md` + `11-kamus-data.md` |
| Bab 5 KESENJANGAN DAN KEBUTUHAN NONFUNGSIONAL | `05-kesenjangan-nonfungsional.md` |
| Bab 6 ROADMAP DAN VALIDASI | `06-roadmap-validasi.md` |
| Bab 7 REGISTER KEPUTUSAN TERBUKA | `07-register-keputusan-terbuka.md` |