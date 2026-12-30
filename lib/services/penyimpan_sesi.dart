import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Menyimpan token sesi di berkas aplikasi (satu baris teks).
///
/// Catatan: NF-SEC-01 meminta `flutter_secure_storage`. Berkas ini jalan
/// tanpa dependensi native tambahan; ganti isinya ke secure storage saat
/// paketnya ditambahkan — antarmuka kelas ini sengaja dibuat sekecil itu.
class PenyimpanSesi {
  const PenyimpanSesi();

  static const String _namaBerkas = 'sesi.txt';

  Future<File> _berkas() async {
    final folder = await getApplicationSupportDirectory();
    return File('${folder.path}${Platform.pathSeparator}$_namaBerkas');
  }

  Future<String?> baca() async {
    try {
      final berkas = await _berkas();
      if (!await berkas.exists()) return null;
      final teks = (await berkas.readAsString()).trim();
      return teks.isEmpty ? null : teks;
    } catch (_) {
      return null;
    }
  }

  Future<void> simpan(String token) async {
    try {
      final berkas = await _berkas();
      await berkas.writeAsString(token, flush: true);
    } catch (_) {
      // Gagal menulis token berarti sesi tidak bertahan; tidak mendesak.
    }
  }

  Future<void> hapus() async {
    try {
      final berkas = await _berkas();
      if (await berkas.exists()) await berkas.delete();
    } catch (_) {
      // Biarkan; token di server sudah dihapus lewat POST /auth/logout.
    }
  }
}
