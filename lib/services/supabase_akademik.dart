import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:studylog_flutter/services/akademik_api.dart';

/// Pelaksana [AkademikApi] di atas Supabase (PostgreSQL + RPC + Storage-less).
///
/// Semua panggilan memakai publishable key dari aplikasi; verifikasi sandi dan
/// penulisan atomik dikerjakan fungsi `security definer` di basis data
/// (`masuk`, `cek_sesi`, `keluar`, `simpan_krs`, `ajukan_krs`).
class SupabaseAkademik implements AkademikApi {
  SupabaseAkademik({SupabaseClient? klien}) : _klien = klien;

  final SupabaseClient? _klien;

  SupabaseClient get _c => _klien ?? Supabase.instance.client;

  @override
  Future<Map<String, Object?>?> ambilAkademik() async {
    // Kolom snake_case dipetakan ke kunci camelCase yang dibaca SiamDummyData.gantiDari.
    // sksDitempuh/ipsTerakhir dihitung di klien karena tabel hanya menyimpan baris mentah.
    try {
      final mhs = await _c.from('mahasiswa').select().limit(1).maybeSingle();
      final mk = await _c.from('mata_kuliah').select().order('kode');
      final nilai = await _c.from('nilai').select().order('semester');
      final ujian = await _c.from('jadwal_ujian').select().order('id');
      final kalender = await _c.from('kalender_akademik').select().order('id');
      final materi = await _c.from('materi_lms').select().order('id');
      final tugas = await _c.from('tugas_akhir').select().order('id');

      final daftarNilai = nilai.map<Map<String, Object?>>((b) {
        return <String, Object?>{
          'semester': b['semester'],
          'kode': b['kode'],
          'nama': b['nama'],
          'sks': b['sks'],
          'huruf': b['huruf'],
          'bobot': (b['bobot'] as num).toDouble(),
        };
      }).toList();

      return <String, Object?>{
        'mahasiswa': mhs == null
            ? null
            : <String, Object?>{
                'nim': mhs['nim'],
                'nama': mhs['nama'],
                'prodi': mhs['prodi'],
                'fakultas': mhs['fakultas'],
                'angkatan': mhs['angkatan'],
                'kelas': mhs['kelas'],
                'semesterAktif': mhs['semester_aktif'],
                'dosenWali': mhs['dosen_wali'],
                'statusAktif': mhs['status_aktif'],
              },
        'penawaranKrs': mk,
        'nilai': daftarNilai,
        'jadwalUjian': ujian,
        'kalender': kalender,
        'materiLms': materi.map((b) {
          return <String, Object?>{
            'kodeMk': b['kode_mk'],
            'namaMk': b['nama_mk'],
            'pertemuan': b['pertemuan'],
            'judul': b['judul'],
            'tipe': b['tipe'],
            'tenggat': b['tenggat'],
            'sudahUnduh': b['sudah_unduh'] == true,
          };
        }).toList(),
        'tugasAkhir': tugas.map((b) {
          return <String, Object?>{
            'jenis': b['jenis'],
            'status': b['status'],
            'judul': b['judul'],
            'pembimbing': b['pembimbing'],
            'jumlahBimbingan': b['jumlah_bimbingan'],
            'syaratSks': b['syarat_sks'],
          };
        }).toList(),
        'sksDitempuh': daftarNilai.fold<int>(
          0,
          (jumlah, n) => jumlah + (n['sks'] as int),
        ),
        'ipsTerakhir': _ipsTerakhir(daftarNilai),
      };
    } catch (_) {
      return null;
    }
  }

  static double _ipsTerakhir(List<Map<String, Object?>> nilai) {
    // IPS = rata-rata berbobot SKS pada semester tertinggi yang ada datanya.
    if (nilai.isEmpty) return 0;
    final semester = nilai
        .map((n) => n['semester'] as int)
        .reduce((a, b) => a > b ? a : b);
    final baris = nilai.where((n) => n['semester'] == semester).toList();
    final sks = baris.fold<int>(0, (j, n) => j + (n['sks'] as int));
    if (sks == 0) return 0;
    final bobot = baris.fold<double>(
      0,
      (j, n) => j + (n['bobot'] as double) * (n['sks'] as int),
    );
    return double.parse((bobot / sks).toStringAsFixed(2));
  }

  @override
  Future<List<Map<String, Object?>>?> daftarCatatan() async {
    // Urutan terbaru dulu supaya daftar di aplikasi sama dengan kebiasaan pengguna.
    try {
      final baris = await _c
          .from('catatan')
          .select()
          .order('dibuat_pada', ascending: false);
      return baris.map<Map<String, Object?>>((b) {
        return <String, Object?>{
          'id': b['id'],
          'nim': b['nim'],
          'mataKuliah': b['mata_kuliah'],
          'judul': b['judul'],
          'isi': b['isi'],
          'dibuatPada': '${b['dibuat_pada']}',
        };
      }).toList();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<bool> simpanCatatan(Map<String, Object?> catatan) async {
    try {
      await _c.from('catatan').upsert(<String, Object?>{
        'id': catatan['id'],
        'nim': catatan['nim'],
        'mata_kuliah': catatan['mataKuliah'],
        'judul': catatan['judul'],
        'isi': catatan['isi'],
      }, onConflict: 'id');
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> hapusCatatan(String id) async {
    try {
      await _c.from('catatan').delete().eq('id', id);
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<Map<String, Object?>?> ambilKrs(String nim) async {
    try {
      final draf = await _c
          .from('krs_draf')
          .select()
          .eq('nim', nim)
          .limit(1)
          .maybeSingle();
      final mk = await _c
          .from('krs_draf_mk')
          .select('kode')
          .eq('nim', nim)
          .order('kode');
      return <String, Object?>{
        'nim': nim,
        'status': (draf?['status'] ?? 'draft').toString(),
        'diperbarui': draf == null ? null : '${draf['diperbarui']}',
        'kode': mk.map((b) => b['kode'] as String).toList(),
      };
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Map<String, Object?>?> simpanKrs(
    String nim, {
    required String status,
    required List<String> kode,
  }) async {
    // RPC supaya delete+insert krs_draf_mk satu transaksi.
    try {
      await _c.rpc(
        'simpan_krs',
        params: <String, Object?>{
          'p_nim': nim,
          'p_status': status,
          'p_kode': kode,
        },
      );
      return <String, Object?>{'nim': nim, 'status': status, 'kode': kode};
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Map<String, Object?>?> ajukanKrs(String nim) async {
    try {
      final hasil = await _c.rpc(
        'ajukan_krs',
        params: <String, Object?>{'p_nim': nim},
      );
      if (hasil is Map && hasil['ok'] == true) {
        return <String, Object?>{'nim': nim, 'status': 'diajukan'};
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<String?> kirimBerkas({
    required String clientId,
    required String nim,
    required String jenis,
    required String nama,
    required String dataBase64,
    String mime = 'application/octet-stream',
    int ukuran = 0,
  }) async {
    // upsert onConflict client_id: kirim ulang berkas tidak menduplikasi baris.
    try {
      final baris = await _c
          .from('berkas_tugas')
          .upsert(<String, Object?>{
            'client_id': clientId,
            'nim': nim,
            'jenis': jenis,
            'nama': nama,
            'mime': mime,
            'ukuran': ukuran,
            'data_base64': dataBase64,
          }, onConflict: 'client_id')
          .select('id')
          .maybeSingle();
      final id = baris?['id'];
      return id == null ? null : '$id';
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Map<String, Object?>?> masuk(String nim, String sandi) async {
    // Sandi tidak pernah dibandingkan di klien; RPC 'masuk' memeriksa hash di basis data.
    try {
      final hasil = await _c.rpc(
        'masuk',
        params: <String, Object?>{'p_pengguna': nim, 'p_sandi': sandi},
      );
      if (hasil is Map && hasil['ok'] == true) {
        return <String, Object?>{
          'token': '${hasil['token']}',
          'nim': '${hasil['nim']}',
          'nama': '${hasil['nama']}',
        };
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Map<String, Object?>?> cekSesi(String token) async {
    try {
      final hasil = await _c.rpc(
        'cek_sesi',
        params: <String, Object?>{'p_token': token},
      );
      if (hasil is Map && hasil['ok'] == true) {
        return <String, Object?>{
          'nim': '${hasil['nim']}',
          'nama': '${hasil['nama']}',
        };
      }
      return null;
    } catch (_) {
      // Tidak bisa menghubungi server (luring) ≠ token ditolak.
      return <String, Object?>{'jaringanGagal': true};
    }
  }

  @override
  Future<void> keluar(String token) async {
    try {
      await _c.rpc('keluar', params: <String, Object?>{'p_token': token});
    } catch (_) {
      // Abaikan; token lokal tetap dihapus oleh pemanggil.
    }
  }
}
