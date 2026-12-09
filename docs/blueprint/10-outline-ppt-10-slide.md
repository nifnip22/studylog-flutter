# 10 — Kerangka Presentasi 10 Slide

## 10.1 Aturan Presentasi

- **Gaya:** startup pitch deck. Satu gagasan per slide. Judul adalah kalimat, bukan label.
- **Aturan angka 10/20/30 versi tim:** 10 slide, ditargetkan 20 detik bicara per slide awal, dan tidak ada slide yang lebih padat dari 30 kata di luar diagram.
- **Urutan storytelling:** masalah → biaya masalah → wawasan → solusi → bukti → tim → permintaan.
- **Setiap klaim punya bukti.** Slide tanpa bukti diberi penanda jujur `[rencana]`.

## 10.2 Slide

---

### Slide 1 — Judul
**Judul:** SIAM Mobile — satu pintu untuk urusan akademik mahasiswa
**Isi:** Logo. Nama produk. Nama tim dan lima anggotanya. Nama institusi. Satu baris: "Blueprint analisis dan perancangan, v0.1".
**Bicara:** perkenalan tim dalam satu tarikan napas, lalu langsung masuk.

---

### Slide 2 — Masalah
**Judul:** Mahasiswa mengurus kampus dari lima tempat berbeda
**Isi:** lima ikon dengan satu baris masing-masing:

| Tempat | Yang dikerjakan di sana |
|---|---|
| Grup WhatsApp kelas | Jadwal, perubahan ruang, kabar ujian |
| Situs kampus di laptop | KRS dan KHS |
| Grup angkatan | Kalender akademik, tanggal penting |
| Chat pribadi ke dosen | Nilai, tenggat tugas |
| Bertanya langsung ke koor. | Status KKP, KKN, skripsi |

**Bicara:** "Lima tempat, satu manusia. Tidak ada satupun yang bicara dengan yang lain."

---

### Slide 3 — Biaya dari Masalah
**Judul:** Setiap pemindahan informasi menelan waktu dan menimbulkan salah paham
**Isi:** tiga baris angka/kejadian, contoh:

- Mahasiswa harus membuka laptop hanya untuk melihat satu nilai.
- Pertanyaan "jadwal besok jam berapa" muncul di grup setiap hari.
- Berkas skripsi hilang di percakapan, tidak ada yang tahu versi terakhir.

**Bicara:** jangan mengarang statistik. Pakai kejadian nyata di kelas sendiri; sebutkan sebagai pengamatan, bukan data riset.

---

### Slide 4 — Wawasan
**Judul:** Masalahnya bukan kekurangan data, tetapi data yang tidak berkumpul
**Isi:** satu diagram sederhana: lima kotak terpisah di kiri, satu lingkaran di kanan, satu tanda "satu aplikasi" di tengah.
**Bicara:** "Data akademik itu sudah ada semua. Hanya saja tidak pernah berdiri di satu tempat saat mahasiswa butuh."

---

### Slide 5 — Solusi
**Judul:** Satu aplikasi, empat belas modul, lima tab
**Isi:** tangkapan layar lima tab (Beranda, Akademik, LMS, Tugas Akhir, Lainnya) + daftar 12 modul baru dalam satu baris ikon.
**Bicara:** sebutkan tab, jangan bacakan daftarnya. Yang penting bentuknya terlihat.

---

### Slide 6 — Yang Membuatnya Berbeda
**Judul:** Bekerja saat jaringan kampus tidak bekerja
**Isi:** tiga kartu:

1. **Lokal dulu** — setiap layar terisi dari penyimpanan perangkat, jaringan hanya menyegarkan.
2. **Aturan ditegakkan** — KRS bentrok ditolak dengan alasan yang jelas, bukan diam-diam gagal.
3. **Kirim tidak pernah ganda** — kunci idempoten sejak modul pertama.

**Bicara:** ini slide paling penting secara teknis. Tiga kalimat. Berhenti.

---

### Slide 7 — Bukti yang Sudah Ada
**Judul:** Fondasinya sudah berjalan, bukan baru di atas kertas
**Isi:**

- Modul Laporan Fasilitas berjalan di perangkat fisik (Android 14) — 16 tangkapan layar.
- 9 tes aplikasi lulus · 5 tes backend lulus · `flutter analyze` bersih.
- Pola status berjenjang dan idempotensi terbukti pada alur luring → gagal → kirim ulang → sukses.
- Tiga commit bermakna sudah tergabung.

**Bicara:** tunjukkan satu tangkapan layar alur gagal → kirim ulang → sukses. Itu bukti terkuat yang dimiliki tim.

---

### Slide 8 — Rencana
**Judul:** Delapan sprint menuju fitur lengkap
**Isi:** garis waktu 8 sprint dengan lima milestone (M1 kerangka, M2 data terbaca, M3 fitur lengkap, M4 rasa iOS, M5 serah).
**Bicara:** sebut dua milestone, jangan delapan. "Fitur lengkap pekan 12, rasa iOS pekan 14, serah pekan 16."

---

### Slide 9 — Tim dan Peran
**Judul:** Lima orang, lima wilayah kerja, satu integrasi
**Isi:** tabel ringkas:

| Anggota | Wilayah | Porsi |
|---|---|---|
| Rengga | Fondasi, KRS, LMS, UI, integrasi | 60% |
| Hanif | Jadwal, ujian, kalender | 10% |
| Andi | KHS, rekap nilai | 10% |
| Syanof | KKP, KKN, skripsi | 10% |
| Einstain | Pengaturan, catatan | 10% |

Tambahkan: "Kepemilikan berkas — tidak ada dua orang menyunting berkas yang sama."
**Bicara:** porsi 60/10 disebut apa adanya sebagai **pembagian wilayah tanggung jawab**, bukan sebagai pemangkasan. Justifikasinya terlihat di slide 7 dan slide 8: Lead memegang fondasi, integrasi, dan dokumen.

---

### Slide 10 — Permintaan
**Judul:** Yang kami minta
**Isi:** tiga butir:

1. Umpan balik atas dokumen blueprint — khususnya Bab 7 (keputusan terbuka).
2. Akses atau contoh kontrak API akademik, bila ada (`OD-01`).
3. Angka resmi aturan akademik: batas SKS, pemetaan nilai, syarat sidang (`OD-02`).

**Bicara:** menutup dengan permintaan konkret lebih kuat daripada menutup dengan "terima kasih".

---

## 10.3 Hal yang Harus Dihindari di Slide

| Hindari | Ganti dengan |
|---|---|
| Slide berisi paragraf | Satu diagram atau maksimal tiga butir |
| Bacaan teks slide kata per kata | Slide berisi penanda; mulut yang menjelaskan |
| Klaim tanpa sumber ("90% mahasiswa...") | "Pengamatan kami di kelas: ..." |
| Menyembunyikan batas | Cantumkan `[rencana]` atau `[batas]` |
| Efek animasi berlebihan | Satu gerakan per slide, itu pun hanya pada slide kunci |

## 10.4 Pembagian Berbicara

| Slide | Pembicara | Alasan |
|---|---|---|
| 1–4 | Rengga | Membuka masalah, menjelaskan latar |
| 5 | Rengga | Solusi menyeluruh |
| 6 | Rengga | Butir teknis paling penting |
| 7 | Rengga | Bukti — bagian yang paling mengikat |
| 8 | Rengga | Rencana |
| 9 | Hanif, Andi, Syanof, Einstain masing-masing satu kalimat | Setiap anggota menyebut wilayahnya sendiri — ini bukti kepemilikan, bukan sekadar daftar nama |
| 10 | Rengga | Permintaan dan penutup |

Slide 9 sengaja begitu: seorang dosen yang teliti akan memperhatikan bahwa yang berbicara tentang modulnya adalah orang yang menulis modulnya.

## Bukti

- [ ] Berkas PPT — `[BELUM DIBUAT]`
- [x] Seluruh bahan bukti untuk slide 7 sudah ada (16 tangkapan layar, 9 tes aplikasi, 5 tes backend)