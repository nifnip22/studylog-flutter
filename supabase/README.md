# Supabase — SIAM Mobile

Publishable key dipakai aplikasi (aman di klien). Secret key hanya untuk
pemeliharaan, TIDAK ditulis di kode aplikasi.

## Sekali saja

1. Buka Supabase Dashboard → proyek `ladwfdubomlixdhvybhg` → **SQL Editor**.
2. Tempel seluruh isi `supabase/skema.sql` → **Run**.
3. Verifikasi dari terminal:

   ```bash
   python verifikasi.py
   ```

## Isi skema

- Tabel akademik: `mahasiswa`, `mata_kuliah`, `nilai`, `jadwal_ujian`,
  `kalender_akademik`, `materi_lms`, `tugas_akhir`
- Tabel tulis: `catatan`, `krs_draf`, `krs_draf_mk`, `berkas_tugas`
- Akun: `akun` (demo/123), `sesi`
- Notifikasi: `notifikasi` + Realtime + 3 trigger
  (catatan baru, berkas terkirim, KRS diajukan)
- RPC: `masuk`, `cek_sesi`, `keluar`, `simpan_krs`, `ajukan_krs`,
  `kirim_notifikasi`

## Menembak notifikasi untuk uji popup

Dari SQL editor:

```sql
select kirim_notifikasi('2311102441054', 'Halo dari dosen', 'Jadwal UAS maju jadi 10 Jan.', 'info');
```

Atau dari terminal dengan secret key:

```bash
curl -s https://ladwfdubomlixdhvybhg.supabase.co/rest/v1/rpc/kirim_notifikasi \
  -H "apikey: $SUPABASE_SECRET" -H "Authorization: Bearer $SUPABASE_SECRET" \
  -H "Content-Type: application/json" \
  -d '{"p_nim":"2311102441054","p_judul":"Halo","p_isi":"Pesan uji popup"}'
```

Popuplah muncul di HP selama aplikasi terbuka (Realtime `postgres_changes` pada
tabel `notifikasi`, filter `nim`).
