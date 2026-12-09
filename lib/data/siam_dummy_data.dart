// Sumber data dummy realistis terpusat (single source of truth) untuk SIAM Mobile.
// Seluruh angka akademik konsisten lintas layar (Beranda, KRS, KHS, Jadwal, LMS, TA).

class ProfilMahasiswa {
  final String nim;
  final String nama;
  final String prodi;
  final String fakultas;
  final int angkatan;
  final String kelas;
  final int semesterAktif;
  final String dosenWali;
  final String statusAktif;

  const ProfilMahasiswa({
    required this.nim,
    required this.nama,
    required this.prodi,
    required this.fakultas,
    required this.angkatan,
    required this.kelas,
    required this.semesterAktif,
    required this.dosenWali,
    required this.statusAktif,
  });
}

class MataKuliahTawaran {
  final String kode;
  final String nama;
  final int sks;
  final String kelas;
  final String hari;
  final String jam;
  final String ruang;
  final String dosen;
  final int kuota;
  final int terisi;

  const MataKuliahTawaran({
    required this.kode,
    required this.nama,
    required this.sks,
    required this.kelas,
    required this.hari,
    required this.jam,
    required this.ruang,
    required this.dosen,
    required this.kuota,
    required this.terisi,
  });

  int get menitMulai => _parseMenit(jam.split('-').first);
  int get menitSelesai => _parseMenit(jam.split('-').last);

  static int _parseMenit(String hhmm) {
    final p = hhmm.trim().split(':');
    return int.parse(p[0]) * 60 + int.parse(p[1]);
  }

  bool bentrokDengan(MataKuliahTawaran lain) {
    if (hari != lain.hari) return false;
    return menitMulai < lain.menitSelesai && lain.menitMulai < menitSelesai;
  }
}

class NilaiMataKuliah {
  final int semester;
  final String kode;
  final String nama;
  final int sks;
  final String huruf;
  final double bobot;

  const NilaiMataKuliah({
    required this.semester,
    required this.kode,
    required this.nama,
    required this.sks,
    required this.huruf,
    required this.bobot,
  });
}

class JadwalUjianItem {
  final String jenis; // UTS / UAS
  final String tanggal;
  final String jam;
  final String kode;
  final String nama;
  final String ruang;
  final String pengawas;

  const JadwalUjianItem({
    required this.jenis,
    required this.tanggal,
    required this.jam,
    required this.kode,
    required this.nama,
    required this.ruang,
    required this.pengawas,
  });
}

class AgendaKalender {
  final String tanggal;
  final String judul;
  final String kategori; // Akademik / Ujian / Libur / KRS

  const AgendaKalender({
    required this.tanggal,
    required this.judul,
    required this.kategori,
  });
}

class MateriLms {
  final String kodeMk;
  final String namaMk;
  final int pertemuan;
  final String judul;
  final String tipe; // PDF / Slide / Tugas
  final String tenggat;
  final bool sudahUnduh;

  const MateriLms({
    required this.kodeMk,
    required this.namaMk,
    required this.pertemuan,
    required this.judul,
    required this.tipe,
    required this.tenggat,
    this.sudahUnduh = false,
  });
}

class StatusTugasAkhir {
  final String jenis; // KKP / KKN / Skripsi
  final String status;
  final String judul;
  final String pembimbing;
  final int jumlahBimbingan;
  final int syaratSks;

  const StatusTugasAkhir({
    required this.jenis,
    required this.status,
    required this.judul,
    required this.pembimbing,
    required this.jumlahBimbingan,
    required this.syaratSks,
  });
}

class SiamDummyData {
  SiamDummyData._();

  static const ProfilMahasiswa mahasiswa = ProfilMahasiswa(
    nim: '2311102441054',
    nama: 'Rengga Pratama',
    prodi: 'S1 Informatika',
    fakultas: 'Fakultas Ilmu Komputer',
    angkatan: 2023,
    kelas: 'IFB5A',
    semesterAktif: 5,
    dosenWali: 'Dr. Wahyu Nur Alimyaningtias, M.Kom.',
    statusAktif: 'Aktif · Ganjil 2026/2027',
  );

  /// Daftar mata kuliah ditawarkan untuk Entri KRS semester 5.
  static const List<MataKuliahTawaran> penawaranKrs = [
    MataKuliahTawaran(
      kode: 'IF501',
      nama: 'Pemrograman Mobile Lanjut',
      sks: 3,
      kelas: 'IFB5A',
      hari: 'Senin',
      jam: '08:00 - 10:30',
      ruang: 'Lab Mobile 2',
      dosen: 'M. Arifin, M.Kom.',
      kuota: 40,
      terisi: 34,
    ),
    MataKuliahTawaran(
      kode: 'IF502',
      nama: 'Rekayasa Perangkat Lunak',
      sks: 3,
      kelas: 'IFB5A',
      hari: 'Senin',
      jam: '13:00 - 15:30',
      ruang: 'R.304 FIKOM',
      dosen: 'Dr. Wahyu Nur A., M.Kom.',
      kuota: 40,
      terisi: 38,
    ),
    MataKuliahTawaran(
      kode: 'IF503',
      nama: 'Kecerdasan Buatan',
      sks: 3,
      kelas: 'IFB5A',
      hari: 'Selasa',
      jam: '08:00 - 10:30',
      ruang: 'Lab AI 1',
      dosen: 'Rizaldy Akbar, M.T.',
      kuota: 36,
      terisi: 31,
    ),
    MataKuliahTawaran(
      kode: 'IF504',
      nama: 'Keamanan Jaringan',
      sks: 3,
      kelas: 'IFB5A',
      hari: 'Rabu',
      jam: '10:30 - 13:00',
      ruang: 'Lab Jaringan',
      dosen: 'Hendra Saputra, M.Kom.',
      kuota: 36,
      terisi: 29,
    ),
    MataKuliahTawaran(
      kode: 'IF505',
      nama: 'Sistem Terdistribusi',
      sks: 3,
      kelas: 'IFB5A',
      hari: 'Kamis',
      jam: '08:00 - 10:30',
      ruang: 'R.202 FIKOM',
      dosen: 'Dian Pratiwi, M.Cs.',
      kuota: 40,
      terisi: 27,
    ),
    MataKuliahTawaran(
      kode: 'IF506',
      nama: 'Interaksi Manusia & Komputer',
      sks: 3,
      kelas: 'IFB5A',
      hari: 'Jumat',
      jam: '08:00 - 10:30',
      ruang: 'R.301 FIKOM',
      dosen: 'Nadia Kusuma, M.Kom.',
      kuota: 40,
      terisi: 35,
    ),
    MataKuliahTawaran(
      kode: 'IF507',
      nama: 'Metodologi Penelitian TI',
      sks: 2,
      kelas: 'IFB5A',
      hari: 'Kamis',
      jam: '13:00 - 14:40',
      ruang: 'R.205 FIKOM',
      dosen: 'Dr. Bambang Setiawan',
      kuota: 40,
      terisi: 30,
    ),
    // Sengaja dibuat bentrok dengan IF501 (Senin 08:00-10:30) untuk uji validasi BR-KRS.
    MataKuliahTawaran(
      kode: 'IF508',
      nama: 'Cloud Computing (Pilihan)',
      sks: 3,
      kelas: 'IFB5B',
      hari: 'Senin',
      jam: '09:00 - 11:30',
      ruang: 'Lab Cloud',
      dosen: 'Fajar Nugroho, M.Kom.',
      kuota: 30,
      terisi: 22,
    ),
  ];

  /// Riwayat nilai semester 1–4 (dipakai KHS, Rekap Nilai, dan perhitungan IPK).
  static const List<NilaiMataKuliah> riwayatNilai = [
    NilaiMataKuliah(semester: 1, kode: 'IF101', nama: 'Algoritma & Pemrograman', sks: 4, huruf: 'A', bobot: 4.00),
    NilaiMataKuliah(semester: 1, kode: 'IF102', nama: 'Matematika Diskrit', sks: 3, huruf: 'A-', bobot: 3.75),
    NilaiMataKuliah(semester: 1, kode: 'IF103', nama: 'Pengantar Teknologi Informasi', sks: 3, huruf: 'A', bobot: 4.00),
    NilaiMataKuliah(semester: 2, kode: 'IF201', nama: 'Struktur Data', sks: 4, huruf: 'A', bobot: 4.00),
    NilaiMataKuliah(semester: 2, kode: 'IF202', nama: 'Basis Data', sks: 3, huruf: 'A-', bobot: 3.75),
    NilaiMataKuliah(semester: 2, kode: 'IF203', nama: 'Sistem Operasi', sks: 3, huruf: 'B+', bobot: 3.50),
    NilaiMataKuliah(semester: 3, kode: 'IF301', nama: 'Pemrograman Berorientasi Objek', sks: 4, huruf: 'A', bobot: 4.00),
    NilaiMataKuliah(semester: 3, kode: 'IF302', nama: 'Jaringan Komputer', sks: 3, huruf: 'A-', bobot: 3.75),
    NilaiMataKuliah(semester: 3, kode: 'IF303', nama: 'Pemrograman Web', sks: 3, huruf: 'A', bobot: 4.00),
    NilaiMataKuliah(semester: 4, kode: 'IF401', nama: 'Analisis & Perancangan Sistem', sks: 3, huruf: 'A', bobot: 4.00),
    NilaiMataKuliah(semester: 4, kode: 'IF402', nama: 'Pemrograman Mobile Dasar', sks: 4, huruf: 'A', bobot: 4.00),
    NilaiMataKuliah(semester: 4, kode: 'IF403', nama: 'Statistika & Probabilitas', sks: 3, huruf: 'B+', bobot: 3.50),
  ];

  static const double ipsTerakhir = 3.76;
  static const int sksDitempuh = 92;

  static double get ipk {
    double totalBobot = 0;
    int totalSks = 0;
    for (final n in riwayatNilai) {
      totalBobot += n.bobot * n.sks;
      totalSks += n.sks;
    }
    if (totalSks == 0) return 0;
    return double.parse((totalBobot / totalSks).toStringAsFixed(2));
  }

  static const List<JadwalUjianItem> jadwalUjian = [
    JadwalUjianItem(
      jenis: 'UAS',
      tanggal: 'Senin, 12 Jan 2027',
      jam: '08:00 - 10:00',
      kode: 'IF501',
      nama: 'Pemrograman Mobile Lanjut',
      ruang: 'Lab Mobile 2',
      pengawas: 'M. Arifin, M.Kom.',
    ),
    JadwalUjianItem(
      jenis: 'UAS',
      tanggal: 'Selasa, 13 Jan 2027',
      jam: '10:30 - 12:30',
      kode: 'IF503',
      nama: 'Kecerdasan Buatan',
      ruang: 'Lab AI 1',
      pengawas: 'Rizaldy Akbar, M.T.',
    ),
    JadwalUjianItem(
      jenis: 'UAS',
      tanggal: 'Rabu, 14 Jan 2027',
      jam: '08:00 - 10:00',
      kode: 'IF504',
      nama: 'Keamanan Jaringan',
      ruang: 'Lab Jaringan',
      pengawas: 'Hendra Saputra, M.Kom.',
    ),
  ];

  static const List<AgendaKalender> kalenderAkademik = [
    AgendaKalender(tanggal: '14 - 20 Des 2026', judul: 'Masa Perwalian & Pengisian KRS', kategori: 'KRS'),
    AgendaKalender(tanggal: '25 Des 2026', judul: 'Libur Hari Raya Natal', kategori: 'Libur'),
    AgendaKalender(tanggal: '11 - 22 Jan 2027', judul: 'Ujian Akhir Semester (UAS) Ganjil', kategori: 'Ujian'),
    AgendaKalender(tanggal: '01 Feb 2027', judul: 'Pengumuman KHS Semester Ganjil', kategori: 'Akademik'),
  ];

  static const List<MateriLms> materiLms = [
    MateriLms(
      kodeMk: 'IF501',
      namaMk: 'Pemrograman Mobile Lanjut',
      pertemuan: 10,
      judul: 'Arsitektur Offline-First & SQLite di Flutter',
      tipe: 'PDF',
      tenggat: '15 Des 2026',
      sudahUnduh: true,
    ),
    MateriLms(
      kodeMk: 'IF502',
      namaMk: 'Rekayasa Perangkat Lunak',
      pertemuan: 11,
      judul: 'Blueprint Analisis, Use Case & Aturan Bisnis',
      tipe: 'Tugas',
      tenggat: '18 Des 2026',
      sudahUnduh: false,
    ),
    MateriLms(
      kodeMk: 'IF503',
      namaMk: 'Kecerdasan Buatan',
      pertemuan: 9,
      judul: 'Deteksi Objek Real-Time dengan YOLO',
      tipe: 'Slide',
      tenggat: '20 Des 2026',
      sudahUnduh: true,
    ),
  ];

  static const List<StatusTugasAkhir> tugasAkhir = [
    StatusTugasAkhir(
      jenis: 'KKP',
      status: 'Memenuhi Syarat SKS',
      judul: 'Belum diajukan — siap pendaftaran periode Genap',
      pembimbing: '-',
      jumlahBimbingan: 0,
      syaratSks: 90,
    ),
    StatusTugasAkhir(
      jenis: 'KKN',
      status: 'Belum Memenuhi SKS',
      judul: 'Kurang 8 SKS dari syarat minimum 100 SKS',
      pembimbing: '-',
      jumlahBimbingan: 0,
      syaratSks: 100,
    ),
    StatusTugasAkhir(
      jenis: 'Skripsi',
      status: 'Belum Memenuhi SKS',
      judul: 'Kurang 18 SKS dari syarat minimum 110 SKS',
      pembimbing: '-',
      jumlahBimbingan: 0,
      syaratSks: 110,
    ),
  ];
}
