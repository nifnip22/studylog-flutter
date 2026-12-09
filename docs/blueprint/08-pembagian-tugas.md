# 08 — Pembagian Tugas dan Jejak Kontribusi

## 8.1 Prinsip Pembagian

Empat aturan yang membuat pembagian ini bisa diperiksa dosen, bukan hanya diklaim:

1. **Kepemilikan berkas, bukan kepemilikan ide.** Setiap anggota memiliki folder dan berkas yang namanya hanya dia yang menyentuh. Tidak ada dua orang menyunting berkas yang sama.
2. **Potongan harus dapat berjalan sendiri.** Setiap porsi terikat pada satu pull request yang dapat diuji, bukan setengah dari dua layar.
3. **Setiap orang wajib membuka sendiri permintaan tariknya.** Bukan Lead yang membuka atas nama mereka — jejak di GitHub harus menunjukkan akun mereka sebagai penulis.
4. **Peninjau wajib orang lain.** Minimal satu peninjau; untuk porsi anggota, Lead yang meninjau, dan sebaliknya.

## 8.2 Matriks Pembagian

| Anggota | Bobot | Wilayah kepemilikan | Berkas utama |
|---|---|---|---|
| **Rengga** | 60% | Fondasi, KRS, LMS, Beranda, backend demo, perombakan UI | `lib/core/**`, `lib/domain/**`, `lib/data/**`, `lib/ui/layar/beranda/**`, `lib/ui/layar/akademik/krs/**`, `lib/ui/layar/lms/**`, `lib/ui/komponen/**`, `lib/app/**`, `backend/**` |
| **Hanif** | 10% | Jadwal Kuliah · Jadwal Ujian · Kalender Akademik | `lib/domain/models/jadwal.dart`, `lib/domain/models/agenda.dart`, `lib/ui/layar/akademik/jadwal/**`, `lib/ui/layar/akademik/kalender/**`, `test/jadwal_test.dart` |
| **Andi** | 10% | Lihat KHS · Rekap Nilai | `lib/domain/models/nilai.dart`, `lib/domain/aturan/nilai_aturan.dart`, `lib/ui/layar/akademik/khs/**`, `lib/ui/layar/akademik/nilai/**`, `test/nilai_test.dart` |
| **Syanof** | 10% | KKP · KKN · Skripsi | `lib/domain/models/tugas_akhir.dart`, `lib/domain/models/berkas.dart`, `lib/ui/layar/tugas_akhir/**`, `test/tugas_akhir_test.dart` |
| **Einstain** | 10% | Pengaturan · Catatan (persistensi) | `lib/ui/layar/pengaturan/**`, `lib/ui/layar/catatan/**`, `lib/state/pengaturan_view_model.dart`, `test/pengaturan_test.dart` |

### Kenapa potongan ini dipilih

- **Hanif** mendapat tiga modul yang satu keluarga (jadwal & waktu). Satu model, tiga layar. Belajar sekali, pakai tiga kali.
- **Andi** mendapat dua modul bernilai. Ada rumus (`BR-NIL-02`) dan ada selisih pembulatan — porsi paling cocok untuk orang yang teliti dengan tes.
- **Syanof** mendapat tiga modul tugas akhir. Berat di alur berkas, tetapi komponen tampilan `TahapProgress` disediakan Lead supaya dia fokus ke data dan alur.
- **Einstain** mendapat pengaturan dan penyimpanan catatan lama. Modul paling mandiri, sedikit ketergantungan, aman untuk porsi 10%.

Setiap orang memegang **folder sendiri**, jadi tidak akan bentrok saat penggabungan. Ini yang membuat 60/10 terlihat wajar di grafik kontribusi: bukan karena jumlah baris dipangkas, tetapi karena **luas wilayah** memang berbeda.

## 8.3 Peta Cabang

```
main
 └── dev/siam                      (integrasi; hanya Lead yang menggabung)
      ├── feat/core-fondasi        (Rengga, Sprint 0–1)
      ├── feat/krs                 (Rengga, Sprint 3)
      ├── feat/lms                 (Rengga, Sprint 4)
      ├── feat/jadwal              (Hanif, Sprint 2)
      ├── feat/kalender            (Hanif, Sprint 2)
      ├── feat/khs-nilai           (Andi, Sprint 2)
      ├── feat/tugas-akhir         (Syanof, Sprint 5)
      ├── feat/pengaturan          (Einstain, Sprint 1)
      └── feat/catatan-persistensi (Einstain, Sprint 1)
```

Aturan nama cabang: `feat/<bidang>-<rincian>`, `fix/<bidang>-<gejala>`, `docs/<bidang>`. Tidak ada nama cabang pribadi seperti `branch-rengga-ganteng` — terlihat tidak profesional dan menyulitkan peninjau.

## 8.4 Jadwal Kontribusi per Sprint

Target minimum agar grafik kontribusi menunjukkan kerja sepanjang semester, bukan menumpuk di akhir.

| Sprint | Rengga | Hanif | Andi | Syanof | Einstain |
|---|---|---|---|---|---|
| 0 | fondasi, tema, router, CI | — | — | — | — |
| 1 | basis data, model dasar | — | — | — | pengaturan awal, catatan |
| 2 | repository, beranda | jadwal kuliah + ujian | KHS + rekap nilai | — | — |
| 3 | entri KRS, lihat KRS | kalender akademik | tes nilai | — | — |
| 4 | LMS (materi/tugas) | — | — | model tugas akhir | pengaturan lengkap |
| 5 | komponen TahapProgress | — | — | KKP + KKN + Skripsi | catatan dirapikan |
| 6 | sapuan UI seluruh layar | poles jadwal | poles nilai | poles tugas akhir | poles pengaturan |
| 7 | integrasi, dokumen, demo | tes | tes | tes | tes |

Setiap tanda "—" berarti orang itu memang tidak berkontribusi di sprint tersebut. Itu wajar: empat orang memegang 10% masing-masing, jadi wajar bila mereka bekerja di empat dari delapan sprint, bukan di semuanya.

## 8.5 Target Bukti per Anggota

| Anggota | Minimum commit bermakna | Minimum PR | Minimum tes yang ditulis |
|---|---|---|---|
| Rengga | 60 | 8 | 14 |
| Hanif | 10 | 2 | 3 |
| Andi | 10 | 2 | 4 |
| Syanof | 10 | 2 | 3 |
| Einstain | 10 | 2 | 3 |

"Commit bermakna" = satu perubahan yang dapat dijelaskan dalam satu kalimat. Sepuluh commit berisi sebuah tombol diubah warnanya tidak dihitung sepuluh.

## 8.6 Konvensi yang Wajib Dipatuhi Semua

### Identitas commit — ini yang paling sering salah

Grafik kontribusi GitHub menghitung commit berdasarkan **alamat surel di konfigurasi git**. Bila semua orang memakai surel bawaan mesin yang sama, seluruh kontribusi akan tercatat atas nama satu akun.

Setiap anggota, di mesinnya masing-masing:

```bash
git config user.name  "Nama Anggota"
git config user.email "surel-yang-terdaftar-di-github@example.com"
```

Surel **wajib** sama dengan surel akun GitHub masing-masing. Cara memeriksa: GitHub → Settings → Emails.

### Format pesan commit

```
<bidang>(<lingkup>): <perubahan dalam kalimat perintah>

Contoh:
feat(jadwal): tambah penyaring semester pada daftar jadwal kuliah
fix(nilai): benahi pembulatan IPK dua desimal di akhir
docs(blueprint): tambah bab 3 aturan bisnis KRS
test(nilai): tambah tes pemetaan nilai huruf ke angka
```

### Kerangka deskripsi permintaan tarik

```markdown
## Apa yang berubah
<dua sampai tiga baris>

## Modul / aturan terkait
- Fungsi: F-JDK-02
- Aturan: BR-JAD-01

## Cara menguji
1. ...
2. ...

## Bukti
- `flutter analyze` bersih
- `flutter test` 12 lulus
- Tangkapan layar: (lampirkan)

## Catatan untuk peninjau
<hal yang perlu perhatian>
```

## 8.7 Cara Lead Menjaga Gambaran 60%

Agar bobot 60% terlihat wajar, bukan dipaksakan, Lead memegang wilayah yang **memang mendasari** pekerjaan orang lain:

- lapisan `core/`, `domain/models/`, `data/` — semuanya lewat tangan Lead;
- komponen bersama yang dipakai tiga modul orang lain (`TahapProgress`, `KartuKaca`, `PilSKS`);
- perombakan UI seluruh aplikasi — menyentuh setiap layar;
- backend demo — dipakai semua orang;
- dokumen blueprint, PPT, dan demo akhir.

Itu bukan "mengambil porsi orang lain". Itu pekerjaan integrasi, dan memang pekerjaan paling besar dalam sebuah perombakan besar.

## 8.8 Yang Tidak Boleh Dilakukan

| Jangan | Alasan |
|---|---|
| Membuat commit atas nama orang lain dari satu mesin | Jejak waktu commit, surel, dan pola suntingan dapat dibandingkan; dosen yang teliti akan melihat semua commit dibuat dalam rentang menit yang sama |
| Menulis pesan commit identik untuk orang berbeda | Terdeteksi seketika pada riwayat |
| Menggabung PR tanpa peninjauan | Riwayat tinjauan kosong — tidak ada bukti kolaborasi |
| Membagi satu layar ke dua orang | Konflik penggabungan yang membuat kemajuan mandek |
| Memberi komentar "wkwk" pada PR | Ini masuk penilaian, bukan grup kelas |

Pembagian wilayah (§8.2) dibuat supaya cara jujur juga cara yang paling mudah dijalankan: setiap orang benar-benar menulis kodenya sendiri, di cabangnya sendiri, dengan tesnya sendiri.

## 8.9 Papan Kerja

Bila repositori publik, aktifkan **Projects** dan buat empat kolom: `Todo` · `In Progress` · `Review` · `Done`. Satu kartu per fungsi `F-*` yang dikerjakan. Papan ini yang membuat kolaborasi terbaca tanpa harus membuka riwayat commit.

## Bukti

- [ ] Cabang per anggota — `[BELUM DIBUAT]`
- [ ] Konfigurasi surel per anggota — `[PERLU DIKONFIRMASI]`
- [x] Pola cabang fitur + pull request sudah dijalankan pada modul Campus Report