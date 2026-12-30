-- SIAM Mobile — skema Supabase (PostgreSQL)
-- Tempel seluruh berkas ini ke Supabase Dashboard → SQL Editor → Run.
-- Aman dijalankan berulang (semua CREATE pakai IF NOT EXISTS, seed dihapus
-- dulu sebelum diisi ulang).

-- ── Tabel akademik ─────────────────────────────────────────────────────────
create table if not exists mahasiswa (
  nim            text primary key,
  nama           text not null,
  prodi          text not null,
  fakultas       text not null,
  angkatan       int  not null,
  kelas          text not null,
  semester_aktif int  not null,
  dosen_wali     text not null,
  status_aktif   text not null
);

create table if not exists mata_kuliah (
  kode   text primary key,
  nama   text not null,
  sks    int  not null,
  kelas  text not null,
  hari   text not null,
  jam    text not null,
  ruang  text not null,
  dosen  text not null,
  kuota  int  not null,
  terisi int  not null default 0
);

create table if not exists nilai (
  id       bigserial primary key,
  nim      text not null,
  semester int  not null,
  kode     text not null,
  nama     text not null,
  sks      int  not null,
  huruf    text not null,
  bobot    numeric(3,2) not null
);

create table if not exists jadwal_ujian (
  id       bigserial primary key,
  jenis    text not null,
  tanggal  text not null,
  jam      text not null,
  kode     text not null,
  nama     text not null,
  ruang    text not null,
  pengawas text not null
);

create table if not exists kalender_akademik (
  id       bigserial primary key,
  tanggal  text not null,
  judul    text not null,
  kategori text not null
);

create table if not exists materi_lms (
  id          bigserial primary key,
  kode_mk     text not null,
  nama_mk     text not null,
  pertemuan   int  not null,
  judul       text not null,
  tipe        text not null,
  tenggat     text not null,
  sudah_unduh boolean not null default false
);

create table if not exists tugas_akhir (
  id               bigserial primary key,
  jenis            text not null,
  status           text not null,
  judul            text not null,
  pembimbing       text not null,
  jumlah_bimbingan int  not null default 0,
  syarat_sks       int  not null
);

-- ── Data yang ditulis aplikasi ────────────────────────────────────────────
create table if not exists catatan (
  id          uuid primary key default gen_random_uuid(),
  nim         text not null,
  mata_kuliah text not null,
  judul       text not null,
  isi         text not null,
  dibuat_pada timestamptz not null default now()
);

create table if not exists krs_draf (
  nim        text primary key,
  status     text not null default 'draft',
  diperbarui timestamptz not null default now()
);

create table if not exists krs_draf_mk (
  nim  text not null,
  kode text not null,
  primary key (nim, kode)
);

create table if not exists berkas_tugas (
  id          uuid primary key default gen_random_uuid(),
  client_id   text not null unique,
  nim         text not null,
  jenis       text not null,
  nama        text not null,
  mime        text not null default 'application/octet-stream',
  ukuran      int  not null default 0,
  data_base64 text,
  dibuat      timestamptz not null default now()
);

-- ── Akun + sesi ───────────────────────────────────────────────────────────
create table if not exists akun (
  nim           text primary key,
  sandi_hash    text not null,
  peran         text not null default 'mahasiswa',
  nama_pengguna text unique,
  dibuat        timestamptz not null default now()
);

create table if not exists sesi (
  token       text primary key,
  nim         text not null,
  dibuat      timestamptz not null default now(),
  kedaluwarsa timestamptz not null
);

-- ── Notifikasi (Realtime → popup ala WhatsApp) ────────────────────────────
create table if not exists notifikasi (
  id       bigserial primary key,
  nim      text not null,
  judul    text not null,
  isi      text not null,
  kategori text not null default 'info',
  dibaca   boolean not null default false,
  dibuat   timestamptz not null default now()
);

-- RLS dimatikan khusus demo kelas (semua akses lewat publishable key).
alter table mahasiswa          disable row level security;
alter table mata_kuliah        disable row level security;
alter table nilai              disable row level security;
alter table jadwal_ujian       disable row level security;
alter table kalender_akademik  disable row level security;
alter table materi_lms         disable row level security;
alter table tugas_akhir        disable row level security;
alter table catatan            disable row level security;
alter table krs_draf           disable row level security;
alter table krs_draf_mk        disable row level security;
alter table berkas_tugas       disable row level security;
alter table akun               disable row level security;
alter table sesi               disable row level security;
alter table notifikasi         disable row level security;

grant usage on schema public to anon, authenticated;
grant all on all tables in schema public to anon, authenticated;
grant all on all sequences in schema public to anon, authenticated;

-- ── Fungsi login (sandi diverifikasi di basis data) ──────────────────────
create or replace function masuk(p_pengguna text, p_sandi text)
returns json
language plpgsql
security definer
set search_path = public
as $$
declare
  v_nim   text;
  v_hash  text;
  v_nama  text;
  v_token text;
begin
  select a.nim, a.sandi_hash, m.nama
    into v_nim, v_hash, v_nama
    from akun a join mahasiswa m on m.nim = a.nim
   where a.nim = p_pengguna or lower(a.nama_pengguna) = lower(p_pengguna)
   limit 1;

  if v_nim is null then
    return json_build_object('ok', false, 'error', 'NIM atau sandi salah');
  end if;

  if v_hash <> encode(sha256(convert_to(p_sandi || 'siam2026', 'UTF8')), 'hex') then
    return json_build_object('ok', false, 'error', 'NIM atau sandi salah');
  end if;

  v_token := md5(random()::text || clock_timestamp()::text)
          || md5(random()::text || clock_timestamp()::text);

  insert into sesi (token, nim, kedaluwarsa)
  values (v_token, v_nim, now() + interval '30 days');

  return json_build_object('ok', true, 'token', v_token, 'nim', v_nim, 'nama', v_nama);
end $$;

create or replace function cek_sesi(p_token text)
returns json
language plpgsql
security definer
set search_path = public
as $$
declare v_nim text; v_nama text;
begin
  select s.nim, m.nama into v_nim, v_nama
    from sesi s join mahasiswa m on m.nim = s.nim
   where s.token = p_token and s.kedaluwarsa > now()
   limit 1;
  if v_nim is null then
    return json_build_object('ok', false);
  end if;
  return json_build_object('ok', true, 'nim', v_nim, 'nama', v_nama);
end $$;

create or replace function keluar(p_token text)
returns json
language plpgsql
security definer
set search_path = public
as $$
begin
  delete from sesi where token = p_token;
  return json_build_object('ok', true);
end $$;

-- ── Simpan draf KRS (atomik: hapus lalu isi ulang daftar MK) ──────────────
create or replace function simpan_krs(p_nim text, p_status text, p_kode text[])
returns json
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into krs_draf (nim, status, diperbarui)
  values (p_nim, p_status, now())
  on conflict (nim) do update set status = excluded.status, diperbarui = now();

  delete from krs_draf_mk where nim = p_nim;
  if p_kode is not null then
    insert into krs_draf_mk (nim, kode)
    select p_nim, k from unnest(p_kode) as k
    on conflict do nothing;
  end if;

  return json_build_object('ok', true, 'nim', p_nim, 'status', p_status, 'kode', coalesce(p_kode, '{}'));
end $$;

create or replace function ajukan_krs(p_nim text)
returns json
language plpgsql
security definer
set search_path = public
as $$
declare v_jumlah int;
begin
  select count(*) into v_jumlah from krs_draf_mk where nim = p_nim;
  if v_jumlah = 0 then
    return json_build_object('ok', false, 'error', 'Pilih minimal satu mata kuliah sebelum mengajukan KRS.');
  end if;
  insert into krs_draf (nim, status, diperbarui)
  values (p_nim, 'diajukan', now())
  on conflict (nim) do update set status = 'diajukan', diperbarui = now();
  return json_build_object('ok', true, 'nim', p_nim, 'status', 'diajukan');
end $$;

-- ── Notifikasi ────────────────────────────────────────────────────────────
create or replace function kirim_notifikasi(p_nim text, p_judul text, p_isi text, p_kategori text default 'info')
returns json
language plpgsql
security definer
set search_path = public
as $$
declare v_id bigint;
begin
  insert into notifikasi (nim, judul, isi, kategori)
  values (p_nim, p_judul, p_isi, coalesce(p_kategori, 'info'))
  returning id into v_id;
  return json_build_object('ok', true, 'id', v_id);
end $$;

-- Trigger: catatan baru → notifikasi
create or replace function trg_catatan_notif()
returns trigger language plpgsql as $$
begin
  insert into notifikasi (nim, judul, isi, kategori)
  values (new.nim, 'Catatan tersimpan', new.judul || ' · ' || new.mata_kuliah, 'catatan');
  return new;
end $$;

drop trigger if exists catatan_notif on catatan;
create trigger catatan_notif after insert on catatan
for each row execute function trg_catatan_notif();

-- Trigger: berkas tugas dikirim → notifikasi
create or replace function trg_berkas_notif()
returns trigger language plpgsql as $$
begin
  insert into notifikasi (nim, judul, isi, kategori)
  values (new.nim, 'Berkas ' || new.jenis || ' terkirim', new.nama, 'berkas');
  return new;
end $$;

drop trigger if exists berkas_notif on berkas_tugas;
create trigger berkas_notif after insert on berkas_tugas
for each row execute function trg_berkas_notif();

-- Trigger: KRS diajukan → notifikasi
create or replace function trg_krs_notif()
returns trigger language plpgsql as $$
begin
  if new.status = 'diajukan' and (tg_op = 'INSERT' or old.status is distinct from 'diajukan') then
    insert into notifikasi (nim, judul, isi, kategori)
    values (new.nim, 'KRS diajukan', 'KRS menunggu persetujuan dosen wali.', 'krs');
  end if;
  return new;
end $$;

drop trigger if exists krs_notif on krs_draf;
create trigger krs_notif after insert or update on krs_draf
for each row execute function trg_krs_notif();

-- Realtime: tabel notifikasi masuk publikasi supaya aplikasi bisa streaming
do $$
begin
  alter publication supabase_realtime add table notifikasi;
exception when duplicate_object then null;
end $$;

-- ── Seed data contoh ──────────────────────────────────────────────────────
delete from nilai;
delete from jadwal_ujian;
delete from kalender_akademik;
delete from materi_lms;
delete from tugas_akhir;
delete from mata_kuliah;

insert into mahasiswa (nim, nama, prodi, fakultas, angkatan, kelas, semester_aktif, dosen_wali, status_aktif)
values ('2311102441054', 'Rengga Pratama', 'S1 Informatika', 'Fakultas Ilmu Komputer', 2023, 'IFB5A', 5,
        'Dr. Wahyu Nur Alimyaningtias, M.Kom.', 'Aktif · Ganjil 2026/2027')
on conflict (nim) do update set nama = excluded.nama;

insert into akun (nim, sandi_hash, peran, nama_pengguna)
values ('2311102441054',
        encode(sha256(convert_to('123' || 'siam2026', 'UTF8')), 'hex'),
        'mahasiswa',
        'demo')
on conflict (nim) do update set sandi_hash = excluded.sandi_hash, nama_pengguna = excluded.nama_pengguna;

insert into mata_kuliah (kode, nama, sks, kelas, hari, jam, ruang, dosen, kuota, terisi) values
  ('IF501', 'Pemrograman Mobile Lanjut', 3, 'IFB5A', 'Senin', '08:00 - 10:30', 'Lab Mobile 2', 'M. Arifin, M.Kom.', 40, 34),
  ('IF502', 'Rekayasa Perangkat Lunak', 3, 'IFB5A', 'Senin', '13:00 - 15:30', 'R.304 FIKOM', 'Dr. Wahyu Nur A., M.Kom.', 40, 38),
  ('IF503', 'Kecerdasan Buatan', 3, 'IFB5A', 'Selasa', '08:00 - 10:30', 'Lab AI 1', 'Rizaldy Akbar, M.T.', 36, 31),
  ('IF504', 'Keamanan Jaringan', 3, 'IFB5A', 'Rabu', '10:30 - 13:00', 'Lab Jaringan', 'Hendra Saputra, M.Kom.', 36, 29),
  ('IF505', 'Sistem Terdistribusi', 3, 'IFB5A', 'Kamis', '08:00 - 10:30', 'R.202 FIKOM', 'Dian Pratiwi, M.Cs.', 40, 27),
  ('IF506', 'Interaksi Manusia & Komputer', 3, 'IFB5A', 'Jumat', '08:00 - 10:30', 'R.301 FIKOM', 'Nadia Kusuma, M.Kom.', 40, 35),
  ('IF507', 'Metodologi Penelitian TI', 2, 'IFB5A', 'Kamis', '13:00 - 14:40', 'R.205 FIKOM', 'Dr. Bambang Setiawan', 40, 30),
  ('IF508', 'Cloud Computing (Pilihan)', 3, 'IFB5B', 'Senin', '09:00 - 11:30', 'Lab Cloud', 'Fajar Nugroho, M.Kom.', 30, 22);

insert into nilai (nim, semester, kode, nama, sks, huruf, bobot) values
  ('2311102441054', 1, 'IF101', 'Algoritma & Pemrograman', 4, 'A', 4.00),
  ('2311102441054', 1, 'IF102', 'Matematika Diskrit', 3, 'A-', 3.75),
  ('2311102441054', 1, 'IF103', 'Pengantar Teknologi Informasi', 3, 'A', 4.00),
  ('2311102441054', 2, 'IF201', 'Struktur Data', 4, 'A', 4.00),
  ('2311102441054', 2, 'IF202', 'Basis Data', 3, 'A-', 3.75),
  ('2311102441054', 2, 'IF203', 'Sistem Operasi', 3, 'B+', 3.50),
  ('2311102441054', 3, 'IF301', 'Pemrograman Berorientasi Objek', 4, 'A', 4.00),
  ('2311102441054', 3, 'IF302', 'Jaringan Komputer', 3, 'A-', 3.75),
  ('2311102441054', 3, 'IF303', 'Pemrograman Web', 3, 'A', 4.00),
  ('2311102441054', 4, 'IF401', 'Analisis & Perancangan Sistem', 3, 'A', 4.00),
  ('2311102441054', 4, 'IF402', 'Pemrograman Mobile Dasar', 4, 'A', 4.00),
  ('2311102441054', 4, 'IF403', 'Statistika & Probabilitas', 3, 'B+', 3.50);

insert into jadwal_ujian (jenis, tanggal, jam, kode, nama, ruang, pengawas) values
  ('UAS', 'Senin, 12 Jan 2027', '08:00 - 10:00', 'IF501', 'Pemrograman Mobile Lanjut', 'Lab Mobile 2', 'M. Arifin, M.Kom.'),
  ('UAS', 'Selasa, 13 Jan 2027', '10:30 - 12:30', 'IF503', 'Kecerdasan Buatan', 'Lab AI 1', 'Rizaldy Akbar, M.T.'),
  ('UAS', 'Rabu, 14 Jan 2027', '08:00 - 10:00', 'IF504', 'Keamanan Jaringan', 'Lab Jaringan', 'Hendra Saputra, M.Kom.');

insert into kalender_akademik (tanggal, judul, kategori) values
  ('14 - 20 Des 2026', 'Masa Perwalian & Pengisian KRS', 'KRS'),
  ('25 Des 2026', 'Libur Hari Raya Natal', 'Libur'),
  ('11 - 22 Jan 2027', 'Ujian Akhir Semester (UAS) Ganjil', 'Ujian'),
  ('01 Feb 2027', 'Pengumuman KHS Semester Ganjil', 'Akademik');

insert into materi_lms (kode_mk, nama_mk, pertemuan, judul, tipe, tenggat, sudah_unduh) values
  ('IF501', 'Pemrograman Mobile Lanjut', 10, 'Arsitektur Offline-First & SQLite di Flutter', 'PDF', '15 Des 2026', true),
  ('IF502', 'Rekayasa Perangkat Lunak', 11, 'Blueprint Analisis, Use Case & Aturan Bisnis', 'Tugas', '18 Des 2026', false),
  ('IF503', 'Kecerdasan Buatan', 9, 'Deteksi Objek Real-Time dengan YOLO', 'Slide', '20 Des 2026', true);

insert into tugas_akhir (jenis, status, judul, pembimbing, jumlah_bimbingan, syarat_sks) values
  ('KKP', 'Memenuhi Syarat SKS', 'Belum diajukan — siap pendaftaran periode Genap', '-', 0, 90),
  ('KKN', 'Belum Memenuhi SKS', 'Kurang 8 SKS dari syarat minimum 100 SKS', '-', 0, 100),
  ('Skripsi', 'Belum Memenuhi SKS', 'Kurang 18 SKS dari syarat minimum 110 SKS', '-', 0, 110);

-- ── Laporan fasilitas (Campus Report) ─────────────────────────────────────
create table if not exists laporan_fasilitas (
  id               uuid primary key default gen_random_uuid(),
  client_report_id text not null unique,
  title            text not null,
  category         text not null,
  description      text not null,
  priority         text not null default 'sedang',
  created_at       timestamptz,
  latitude         double precision,
  longitude        double precision,
  punya_foto       boolean not null default false,
  foto_base64      text,
  dibuat           timestamptz not null default now()
);

alter table laporan_fasilitas disable row level security;
grant all on laporan_fasilitas to anon, authenticated;

-- Idempoten: client_report_id yang sama mengembalikan server_id lama.
create or replace function kirim_laporan(
  p_client_id text,
  p_title text,
  p_category text,
  p_description text,
  p_priority text default 'sedang',
  p_created_at timestamptz default null,
  p_latitude double precision default null,
  p_longitude double precision default null,
  p_punya_foto boolean default false,
  p_foto text default null
)
returns json
language plpgsql
security definer
set search_path = public
as $$
declare
  v_id   uuid;
  v_sid  text;
begin
  select id into v_id from laporan_fasilitas where client_report_id = p_client_id;
  if v_id is not null then
    return json_build_object(
      'ok', true,
      'server_id', 'SRV-' || left(replace(v_id::text, '-', ''), 10),
      'duplikat', true
    );
  end if;

  insert into laporan_fasilitas
    (client_report_id, title, category, description, priority,
     created_at, latitude, longitude, punya_foto, foto_base64)
  values
    (p_client_id, p_title, p_category, p_description, coalesce(p_priority, 'sedang'),
     p_created_at, p_latitude, p_longitude, coalesce(p_punya_foto, false), p_foto)
  returning id into v_id;

  v_sid := 'SRV-' || left(replace(v_id::text, '-', ''), 10);
  return json_build_object('ok', true, 'server_id', v_sid, 'duplikat', false);
end $$;
