# Bab 7 — Register Keputusan Terbuka

## 7.1 Aturan Register

Dokumen ini hidup. Setiap keputusan punya **pemilik** dan **tenggat**. Keputusan yang tidak punya pemilik adalah keputusan yang tidak akan pernah diambil.

Status: `TERBUKA` · `DIPUTUSKAN` · `DITUNDA`.

| ID | Keputusan | Pemilik | Tenggat | Status |
|---|---|---|---|---|
| **OD-01** | Sumber data akademik: API kampus nyata, atau backend demo dengan kontrak identik? | Rengga | Akhir Sprint 1 | TERBUKA |
| **OD-02** | Angka resmi aturan akademik: batas SKS per IPS, pemetaan nilai huruf–angka, syarat sidang | Rengga (menanyakan ke BAAK) | Akhir Sprint 2 | TERBUKA |
| **OD-03** | Sistem desain final: palet kaca, radius, tipografi | Rengga | Akhir Sprint 0 | TERBUKA |
| **OD-04** | Kalender akademik nyata: tanggal UTS, UAS, libur — untuk mengisi modul Kalender | Rengga | Akhir Sprint 2 | TERBUKA |
| **OD-05** | Kedalaman integrasi LMS: kirim tugas ke LMS kampus, atau hanya tampilkan dan simpan lokal? | Rengga | Akhir Sprint 4 | TERBUKA |
| **OD-06** | Akun demo untuk penilaian: apakah dosen memakai akun bawaan dengan data contoh? | Rengga | Akhir Sprint 6 | TERBUKA |
| **OD-07** | Versi sistem operasi minimum yang disasar | Rengga | Akhir Sprint 0 | TERBUKA |
| **OD-08** | Apakah KRS boleh ditulis saat luring, atau wajib daring? | Rengga | Akhir Sprint 3 | TERBUKA |
| **OD-09** | Apakah `adaptive_platform_ui` dipakai di seluruh layar, atau hanya navigasi atas dan bawah? | Rengga | Akhir Sprint 6 | TERBUKA |
| **OD-10** | Bobot penilaian dosen terhadap dokumen, demo, dan repositori | Rengga (menanyakan ke dosen) | Segera | TERBUKA |
| **OD-11** | Nama resmi produk: tetap `studylog_flutter`, atau ganti ke `siam_mobile`? | Rengga | Akhir Sprint 0 | TERBUKA |

## 7.2 Rambu Penyelesaian

### OD-01 — Sumber Data
**Pilihan:** (a) API kampus, (b) backend demo, (c) keduanya, demo sebagai bawaan.
**Rekomendasi:** (c). Kontrak REST dibekukan (§4.6) sehingga penggantian hanya mengubah alamat basis. Jangan menunggu akses API untuk mulai bekerja — itu cara paling pasti untuk kehilangan satu sprint.

### OD-02 — Angka Aturan
**Kenapa penting:** `BR-KRS-02` dan `BR-NIL-01/02` memakai angka. Bila angkanya karangan, seluruh dokumen kehilangan dasar.
**Aksi:** tanyakan ke BAAK atau ambil dari buku pedoman akademik, lalu perbarui `03-alur-kritis-aturan-bisnis.md`. Selama belum ada, angka diberi penanda `[ASUMSI]` — jangan pernah ditulis seolah resmi.

### OD-05 — Kedalaman LMS
**Pilihan:** (a) tampilkan + simpan lokal, (b) kirim ke LMS kampus.
**Rekomendasi:** (a) untuk semester ini. Mengirim berkas ke LMS pihak ketiga menuntut autentikasi dan pemetaan pengguna yang tidak dapat diselesaikan tanpa kerja sama admin. Cukup tandai `[BATAS]` di dokumen.

### OD-09 — Cakupan Komponen Adaptif
**Pilihan:** (a) seluruh layar, (b) hanya navigasi.
**Rekomendasi:** (b) dengan pengecualian: Alert, Context Menu, Bottom Sheet, dan pemilih berkas juga memakai jalur adaptif — karena di sana rasa asli terasa paling kuat dan biayanya paling murah.

## 7.3 Yang Sudah Diputuskan

| Keputusan | Pilihan | Alasan | Tanggal |
|---|---|---|---|
| Pola arsitektur | Lokal dulu, jaringan belakangan | Sudah terbukti pada modul Campus Report | 2026-12 |
| Modul lama | Dipertahankan utuh, tidak dihapus | Permintaan Lead; sekaligus bahan bukti uji | 2026-12 |
| Manajemen status | `provider` + `ChangeNotifier` | Tidak menambah konsep baru saat perombakan besar | 2026-12 |
| Mesin render | Impeller wajib aktif | Permintaan arahan UI; mencegah *shader jank* pada efek kaca | 2026-12 |
| Bahasa antarmuka | Indonesia penuh | Pengguna mahasiswa Indonesia | 2026-12 |
| Pembagian kerja | 60% Lead, 4×10% anggota, per kepemilikan berkas | Lihat `08-pembagian-tugas.md` | 2026-12 |

## Bukti

- Register ini akan diperbarui setiap tinjauan sprint; setiap perubahan menambah baris di §7.3 dengan tanggal.
- [ ] Daftar pertanyaan untuk BAAK — `[BELUM DIBUAT]`