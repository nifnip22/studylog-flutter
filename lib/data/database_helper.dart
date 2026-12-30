import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Pembuka basis data SQLite untuk fitur Campus Report.
///
/// Berkas basis data disimpan di direktori aplikasi, jadi ikut terhapus bila
/// aplikasi dihapus. Saat skema berubah, naikkan [versiBasisData] supaya
/// onCreate dijalankan kembali atau migrasinya ditangani di onUpgrade.
class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  static const String namaBasisData = 'campus_report.db';
  static const int versiBasisData = 2;
  static const String tabelReports = 'reports';
  static const String tabelAkademik = 'akademik_cache';
  static const String tabelBerkas = 'berkas';

  Database? _basisData;

  Future<Database> get database async => _basisData ??= await _buka();

  Future<Database> _buka() async {
    final folder = await getDatabasesPath();
    return openDatabase(
      p.join(folder, namaBasisData),
      version: versiBasisData,
      onCreate: _buatSkema,
      onUpgrade: _naikkanVersi,
    );
  }

  Future<void> _buatSkema(Database db, int versi) async {
    await db.execute('''
      CREATE TABLE $tabelReports (
        local_id     TEXT PRIMARY KEY,
        title        TEXT NOT NULL,
        category     TEXT NOT NULL,
        description  TEXT NOT NULL,
        priority     TEXT NOT NULL DEFAULT 'sedang',
        created_at   TEXT NOT NULL,
        photo_path   TEXT,
        latitude     REAL,
        longitude    REAL,
        status       TEXT NOT NULL DEFAULT 'DRAFT',
        server_id    TEXT,
        last_error   TEXT
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_reports_status ON $tabelReports(status)',
    );
    await db.execute(
      'CREATE INDEX idx_reports_created ON $tabelReports(created_at DESC)',
    );
    await _tabelTambahan(db);
  }

  /// Tabel yang ditambahkan pada versi 2: cermin lokal data akademik dan
  /// antrean berkas Tugas Akhir.
  Future<void> _tabelTambahan(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $tabelAkademik (
        kunci            TEXT PRIMARY KEY,
        isi              TEXT NOT NULL,
        disinkron_pada   TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $tabelBerkas (
        local_id    TEXT PRIMARY KEY,
        nim         TEXT NOT NULL,
        jenis       TEXT NOT NULL,
        nama        TEXT NOT NULL,
        path        TEXT NOT NULL,
        ukuran      INTEGER NOT NULL DEFAULT 0,
        status      TEXT NOT NULL DEFAULT 'DRAFT',
        server_id   TEXT,
        last_error  TEXT,
        created_at  TEXT NOT NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_berkas_jenis ON $tabelBerkas(jenis)',
    );
  }

  Future<void> _naikkanVersi(Database db, int versiLama, int versiBaru) async {
    if (versiLama < 2) {
      await _tabelTambahan(db);
    }
  }

  Future<void> tutup() async {
    await _basisData?.close();
    _basisData = null;
  }
}
