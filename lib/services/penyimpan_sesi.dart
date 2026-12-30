import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Sesi login yang tersimpan di perangkat.
class SesiTersimpan {
  final String token;
  final String? nim;
  final String? nama;

  const SesiTersimpan({required this.token, this.nim, this.nama});
}

/// Menyimpan sesi ({token, nim, nama}) sebagai JSON kecil di folder aplikasi.
///
/// Nim + nama ikut disimpan supaya aplikasi tetap bisa dibuka saat luring
/// (mode pesawat) walau server belum bisa memverifikasi token.
class PenyimpanSesi {
  const PenyimpanSesi();

  static const String _namaBerkas = 'sesi.txt';

  Future<File> _berkas() async {
    final folder = await getApplicationSupportDirectory();
    return File('${folder.path}${Platform.pathSeparator}$_namaBerkas');
  }

  Future<SesiTersimpan?> baca() async {
    try {
      final berkas = await _berkas();
      if (!await berkas.exists()) return null;
      final teks = (await berkas.readAsString()).trim();
      if (teks.isEmpty) return null;
      try {
        final isi = jsonDecode(teks) as Map<String, Object?>;
        final token = '${isi['token'] ?? ''}';
        if (token.isEmpty) return null;
        return SesiTersimpan(
          token: token,
          nim: isi['nim']?.toString(),
          nama: isi['nama']?.toString(),
        );
      } catch (_) {
        // Format lama (token saja): tetap dianggap sah.
        return SesiTersimpan(token: teks);
      }
    } catch (_) {
      return null;
    }
  }

  Future<void> simpan(SesiTersimpan sesi) async {
    try {
      final berkas = await _berkas();
      await berkas.writeAsString(
        jsonEncode({'token': sesi.token, 'nim': sesi.nim, 'nama': sesi.nama}),
        flush: true,
      );
    } catch (_) {
      // Gagal menulis sesi berarti harus login ulang; tidak mendesak.
    }
  }

  Future<void> hapus() async {
    try {
      final berkas = await _berkas();
      if (await berkas.exists()) await berkas.delete();
    } catch (_) {
      // Biarkan; token di server sudah dihapus lewat RPC keluar.
    }
  }
}
