import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

/// Menyimpan pilihan mode tampilan (sistem/terang/gelap) ke berkas kecil di
/// direktori aplikasi supaya pilihan pengguna bertahan setelah aplikasi ditutup.
class PenyimpanTema {
  const PenyimpanTema();

  static const String _namaBerkas = 'tema.txt';

  Future<File> _berkas() async {
    final folder = await getApplicationSupportDirectory();
    return File('${folder.path}${Platform.pathSeparator}$_namaBerkas');
  }

  Future<ThemeMode?> baca() async {
    try {
      final berkas = await _berkas();
      if (!await berkas.exists()) return null;
      final teks = (await berkas.readAsString()).trim();
      return ThemeMode.values.where((m) => m.name == teks).firstOrNull;
    } catch (_) {
      return null;
    }
  }

  Future<void> simpan(ThemeMode mode) async {
    try {
      final berkas = await _berkas();
      await berkas.writeAsString(mode.name, flush: true);
    } catch (_) {
      // Gagal menulis pilihan tema tidak boleh menghentikan aplikasi.
    }
  }
}
