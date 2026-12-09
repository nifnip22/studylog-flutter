# SIAM Mobile — Paket Blueprint Analisis dan Perancangan

> Dokumen sumber tunggal (single source of truth) untuk proyek perombakan StudyLog menjadi **SIAM Mobile**.
> Semua turunan — dokumen Word, PPT 10 slide, pembagian tugas, desain UI — dibaca dari folder ini.

## Status

| Atribut | Nilai |
|---|---|
| Nama produk | **SIAM Mobile** (Sistem Informasi Akademik Mahasiswa) |
| Nama lama / basis kode | StudyLog (`com.example.studylog_flutter`) |
| Versi dokumen | 0.1 — draf untuk direview |
| Pemilik produk | Rengga (Project Lead) |
| Tim | Rengga, Hanif, Andi, Syanof, Einstain — 5 orang |
| Institusi | Universitas Mulia, Fakultas Ilmu Komputer |
| Mata kuliah | Praktikum (lanjutan dari Workbook Praktikum 2) |
| Repositori | `studylog-flutter` (branch utama kerja: `dev/siam`) |
| Tanggal mulai | 2026-12 |
| Target serah | Akhir semester |

## Cara Membaca Paket

Urutan baca disarankan (dan urutan yang dipakai saat menyusun dokumen Word):

1. **`00-dokumen-induk.md`** — dasar, status, sasaran keberhasilan, aturan main paket.
2. **`01-ruang-lingkup-aktor.md`** — apa yang masuk, apa yang tidak, siapa penggunanya.
3. **`02-model-fungsional.md`** — 12 modul baru + modul lama, dalam bentuk daftar fungsi ber-ID.
4. **`03-alur-kritis-aturan-bisnis.md`** — alur yang tidak boleh salah, dan aturan bisnis ber-ID.
5. **`04-arsitektur-data-api.md`** — lapisan aplikasi, model data, kontrak API.
6. **`05-kesenjangan-nonfungsional.md`** — jarak dari kondisi sekarang + kebutuhan nonfungsional.
7. **`06-roadmap-validasi.md`** — sprint, milestone, cara membuktikan bahwa ini jadi.
8. **`07-register-keputusan-terbuka.md`** — hal yang belum diputuskan, beserta pemilik dan tenggat.

Berkas kerja pendukung:

| Berkas | Isi |
|---|---|
| `08-pembagian-tugas.md` | Pembagian kerja 60/10, peta branch, issue, dan bukti aktivitas GitHub |
| `09-spesifikasi-ui-remake.md` | Aturan desain iOS 26 liquid glass, paket, dan larangan teknis |
| `10-outline-ppt-10-slide.md` | Kerangka pitch deck 10 slide gaya startup |
| `11-kamus-data.md` | Entitas, atribut, dan tipe kolom (dipakai Bab 4 dan kode) |

## Aturan Main Paket

- **Satu sumber angka.** Semua angka (jumlah modul, SKS, bobot nilai) hanya boleh hidup di sini, lalu disalin. Kalau berubah, ubah di sini dulu.
- **Setiap klaim punya ID.** Aturan bisnis `BR-*`, fungsi `F-*`, kebutuhan nonfungsional `NF-*`, keputusan terbuka `OD-*`. Dokumen Word dan slide menyebut ID, bukan paragraf bebas.
- **Bukti di atas narasi.** Setiap bab punya bagian "Bukti" berisi tautan commit, PR, atau tangkapan layar. Bab tanpa bukti ditandai `[BELUM ADA BUKTI]` — jangan dihapus, itu jujur.
- **Fitur lama tidak dihapus.** Catatan perkuliahan dan Laporan Fasilitas (Campus Report) tetap hidup dan tetap punya alur uji sendiri.