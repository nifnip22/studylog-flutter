import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import 'package:studylog_flutter/data/database_helper.dart';
import 'package:studylog_flutter/data/siam_dummy_data.dart';
import 'package:studylog_flutter/services/akademik_api.dart';
import 'package:studylog_flutter/services/supabase_akademik.dart';

/// Sumber data akademik: MySQL lewat backend, dengan cermin SQLite lokal.
///
/// Alur: coba `GET /akademik`. Bila berhasil, seluruh data contoh diganti dan
/// payload disimpan ke tabel `akademik_cache`. Bila jaringan mati, isi cache
/// terakhir dipakai supaya layar tetap terisi (mode pesawat).
class SiamRepository {
  SiamRepository({AkademikApi? api, DatabaseHelper? basisData})
    : _api = api ?? SupabaseAkademik(),
      _basisData = basisData ?? DatabaseHelper.instance;

  static const String kunciAkademik = 'akademik';

  final AkademikApi _api;
  final DatabaseHelper _basisData;

  /// Mengembalikan true bila data terbaru berasal dari jaringan.
  Future<bool> segarkan() async {
    // Cache dipakai lebih dulu supaya layar terisi tanpa menunggu jaringan
    // (mode pesawat: cache sudah tampil sebelum permintaan jaringan menyerah).
    try {
      final cache = await _bacaCache();
      if (cache != null) {
        SiamDummyData.gantiDari(cache.$1, waktu: cache.$2);
      }
    } catch (_) {
      // Cache rusak/tidak ada: biarkan data contoh yang terpasang.
    }

    Map<String, Object?>? isi;
    try {
      isi = await _api.ambilAkademik().timeout(const Duration(seconds: 4));
    } catch (_) {
      isi = null;
    }
    if (isi == null) return false;

    final waktu = DateTime.now().toIso8601String();
    SiamDummyData.gantiDari(isi, waktu: waktu);
    try {
      await _simpanCache(isi, waktu);
    } catch (_) {
      // Gagal menulis cache tidak boleh membatalkan data yang sudah tampil.
    }
    return true;
  }

  Future<void> _simpanCache(Map<String, Object?> isi, String waktu) async {
    final db = await _basisData.database;
    await db.insert(DatabaseHelper.tabelAkademik, {
      'kunci': kunciAkademik,
      'isi': jsonEncode(isi),
      'disinkron_pada': waktu,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<(Map<String, Object?>, String)?> _bacaCache() async {
    final db = await _basisData.database;
    final baris = await db.query(
      DatabaseHelper.tabelAkademik,
      where: 'kunci = ?',
      whereArgs: [kunciAkademik],
      limit: 1,
    );
    if (baris.isEmpty) return null;
    final isi =
        jsonDecode(baris.first['isi'] as String) as Map<String, Object?>;
    return (isi, baris.first['disinkron_pada'] as String);
  }
}
