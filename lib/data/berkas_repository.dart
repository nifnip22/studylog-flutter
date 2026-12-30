import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import 'package:studylog_flutter/data/database_helper.dart';
import 'package:studylog_flutter/services/akademik_api.dart';
import 'package:studylog_flutter/services/supabase_akademik.dart';

/// Satu berkas Tugas Akhir yang tersimpan di perangkat.
class BerkasTugas {
  final String localId;
  final String nim;
  final String jenis;
  final String nama;
  final String path;
  final int ukuran;
  final String status; // DRAFT | PENDING | SENT | GAGAL
  final String? serverId;
  final String? lastError;
  final String createdAt;

  const BerkasTugas({
    required this.localId,
    required this.nim,
    required this.jenis,
    required this.nama,
    required this.path,
    required this.ukuran,
    required this.status,
    this.serverId,
    this.lastError,
    required this.createdAt,
  });

  bool get terkirim => serverId != null;

  factory BerkasTugas.dariBaris(Map<String, Object?> b) => BerkasTugas(
    localId: '${b['local_id']}',
    nim: '${b['nim']}',
    jenis: '${b['jenis']}',
    nama: '${b['nama']}',
    path: '${b['path']}',
    ukuran: (b['ukuran'] as num?)?.toInt() ?? 0,
    status: '${b['status']}',
    serverId: b['server_id'] as String?,
    lastError: b['last_error'] as String?,
    createdAt: '${b['created_at']}',
  );
}

/// Antrean unggah berkas Tugas Akhir (pola offline-first seperti Campus Report).
///
/// Berkas selalu masuk SQLite lebih dulu; pengiriman ke MySQL lewat
/// `POST /berkas` memakai `local_id` sebagai `clientId` sehingga kirim ulang
/// tidak pernah menduplikasi entri di server.
class BerkasRepository {
  BerkasRepository({AkademikApi? api, DatabaseHelper? basisData})
    : _api = api ?? SupabaseAkademik(),
      _basisData = basisData ?? DatabaseHelper.instance;

  final AkademikApi _api;
  final DatabaseHelper _basisData;

  Future<List<BerkasTugas>> daftar({String? nim, String? jenis}) async {
    final db = await _basisData.database;
    final syarat = <String>[];
    final argumen = <Object?>[];
    if (nim != null) {
      syarat.add('nim = ?');
      argumen.add(nim);
    }
    if (jenis != null) {
      syarat.add('jenis = ?');
      argumen.add(jenis);
    }
    final baris = await db.query(
      DatabaseHelper.tabelBerkas,
      where: syarat.isEmpty ? null : syarat.join(' AND '),
      whereArgs: argumen.isEmpty ? null : argumen,
      orderBy: 'created_at DESC',
    );
    return baris.map(BerkasTugas.dariBaris).toList();
  }

  /// Menyalin berkas terpilih ke direktori aplikasi lalu memasukkannya ke antrean.
  Future<BerkasTugas> antrekan({
    required String nim,
    required String jenis,
    required String nama,
    required String pathSumber,
  }) async {
    final db = await _basisData.database;
    final id = const Uuid().v4();
    final folder = Directory(p.join(await _folderBerkas(), id));
    await folder.create(recursive: true);
    final tujuan = p.join(folder.path, nama);
    await File(pathSumber).copy(tujuan);
    final ukuran = await File(tujuan).length();

    final item = BerkasTugas(
      localId: id,
      nim: nim,
      jenis: jenis,
      nama: nama,
      path: tujuan,
      ukuran: ukuran,
      status: 'PENDING',
      createdAt: DateTime.now().toIso8601String(),
    );
    await db.insert(DatabaseHelper.tabelBerkas, {
      'local_id': item.localId,
      'nim': item.nim,
      'jenis': item.jenis,
      'nama': item.nama,
      'path': item.path,
      'ukuran': item.ukuran,
      'status': item.status,
      'created_at': item.createdAt,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    return item;
  }

  Future<String> _folderBerkas() async {
    final dbFolder = await _basisData.database;
    final path = dbFolder.path;
    return p.join(p.dirname(path), 'berkas_tugas');
  }

  /// Mengirim satu berkas ke server. Mengembalikan true bila terkirim.
  /// `local_id` dipakai ulang sebagai clientId supaya kirim ulang tetap idempoten.
  Future<bool> kirim(String localId) async {
    final db = await _basisData.database;
    final baris = await db.query(
      DatabaseHelper.tabelBerkas,
      where: 'local_id = ?',
      whereArgs: [localId],
      limit: 1,
    );
    if (baris.isEmpty) return false;
    final item = BerkasTugas.dariBaris(baris.first);
    if (item.terkirim) return true;

    try {
      final berkas = File(item.path);
      if (!await berkas.exists()) {
        await _tandai(localId, 'GAGAL', galat: 'Berkas lokal tidak ditemukan');
        return false;
      }
      final data64 = base64Encode(await berkas.readAsBytes());
      final serverId = await _api.kirimBerkas(
        clientId: item.localId,
        nim: item.nim,
        jenis: item.jenis,
        nama: item.nama,
        dataBase64: data64,
        mime: _mime(item.nama),
        ukuran: item.ukuran,
      );
      if (serverId == null) {
        await _tandai(localId, 'PENDING', galat: 'Server belum terjangkau');
        return false;
      }
      await db.update(
        DatabaseHelper.tabelBerkas,
        {'status': 'SENT', 'server_id': serverId, 'last_error': null},
        where: 'local_id = ?',
        whereArgs: [localId],
      );
      return true;
    } catch (galat) {
      await _tandai(localId, 'GAGAL', galat: '$galat');
      return false;
    }
  }

  /// Mengirim seluruh berkas yang belum terkirim. Mengembalikan jumlah terkirim.
  Future<int> kirimSemua() async {
    final tertunda = (await daftar()).where((b) => !b.terkirim).toList();
    var jumlah = 0;
    for (final b in tertunda) {
      if (await kirim(b.localId)) jumlah++;
    }
    return jumlah;
  }

  Future<void> hapus(String localId) async {
    final db = await _basisData.database;
    final baris = await db.query(
      DatabaseHelper.tabelBerkas,
      where: 'local_id = ?',
      whereArgs: [localId],
      limit: 1,
    );
    if (baris.isNotEmpty) {
      final path = '${baris.first['path']}';
      try {
        final f = File(path);
        if (await f.exists()) await f.delete();
      } catch (_) {
        // Berkas mungkin sudah hilang; baris tetap dihapus.
      }
    }
    await db.delete(
      DatabaseHelper.tabelBerkas,
      where: 'local_id = ?',
      whereArgs: [localId],
    );
  }

  Future<void> _tandai(String localId, String status, {String? galat}) async {
    final db = await _basisData.database;
    await db.update(
      DatabaseHelper.tabelBerkas,
      {'status': status, 'last_error': galat},
      where: 'local_id = ?',
      whereArgs: [localId],
    );
  }

  String _mime(String nama) {
    final ext = p.extension(nama).toLowerCase();
    switch (ext) {
      case '.jpg':
      case '.jpeg':
        return 'image/jpeg';
      case '.png':
        return 'image/png';
      case '.webp':
        return 'image/webp';
      case '.gif':
        return 'image/gif';
      case '.heic':
      case '.heif':
        return 'image/heic';
      case '.pdf':
        return 'application/pdf';
      default:
        return 'application/octet-stream';
    }
  }
}
