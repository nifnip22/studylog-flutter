import 'package:flutter/foundation.dart';

import 'package:studylog_flutter/services/akademik_api.dart';
import 'package:studylog_flutter/services/notifikasi_service.dart';
import 'package:studylog_flutter/services/penyimpan_sesi.dart';

/// Status sesi login mahasiswa.
///
/// Tanpa [api] (mis. di tes unit) store tetap bekerja di memori dan langsung
/// dianggap siap supaya layar beranda bisa diuji tanpa backend.
class AuthStore extends ChangeNotifier {
  AuthStore({AkademikApi? api, PenyimpanSesi? penyimpan})
    : _api = api,
      _penyimpan = penyimpan;

  final AkademikApi? _api;
  final PenyimpanSesi? _penyimpan;

  bool _siap = false;
  bool _sudahMasuk = false;
  String? _token;
  String? _nim;
  String? _nama;

  bool get siap => _siap;
  bool get sudahMasuk => _sudahMasuk;
  String? get nim => _nim;
  String? get nama => _nama;

  /// Memeriksa token tersimpan ke server. Dipanggil sekali saat aplikasi buka.
  Future<void> muat() async {
    final api = _api;
    if (api == null) {
      _siap = true;
      _sudahMasuk = true;
      notifyListeners();
      return;
    }
    final tersimpan = await _penyimpan?.baca();
    if (tersimpan != null) {
      Map<String, Object?>? sesi;
      try {
        // Batas waktu: saat luring panggilan RPC bisa menggantung lama.
        sesi = await api
            .cekSesi(tersimpan.token)
            .timeout(const Duration(seconds: 4));
      } catch (_) {
        sesi = <String, Object?>{'jaringanGagal': true};
      }
      final jaringanGagal = sesi != null && sesi['jaringanGagal'] == true;
      if (jaringanGagal) {
        // Luring (mode pesawat): percayai sesi tersimpan agar aplikasi tetap
        // bisa dibuka dan menampilkan data dari cache SQLite.
        _token = tersimpan.token;
        _nim = tersimpan.nim;
        _nama = tersimpan.nama;
        _sudahMasuk = true;
      } else if (sesi != null) {
        _token = tersimpan.token;
        _nim = '${sesi['nim']}';
        _nama = '${sesi['nama']}';
        _sudahMasuk = true;
      } else {
        // Server menolak token (kedaluwarsa/dihapus): minta login ulang.
        await _penyimpan?.hapus();
      }
    }
    _siap = true;
    notifyListeners();
  }

  /// Mengembalikan null bila berhasil, atau pesan galat untuk ditampilkan.
  Future<String?> masuk(String nim, String sandi) async {
    final api = _api;
    if (api == null) {
      _sudahMasuk = true;
      _nim = nim;
      notifyListeners();
      return null;
    }
    final isi = await api.masuk(nim, sandi);
    if (isi == null) {
      return 'NIM atau sandi salah, atau server tidak terjangkau.';
    }
    _token = '${isi['token']}';
    _nim = '${isi['nim']}';
    _nama = '${isi['nama']}';
    _sudahMasuk = true;
    await _penyimpan?.simpan(
      SesiTersimpan(token: _token!, nim: _nim, nama: _nama),
    );
    notifyListeners();
    return null;
  }

  Future<void> keluar() async {
    final token = _token;
    if (token != null) {
      await _api?.keluar(token);
    }
    await NotifikasiService.instans.berhenti();
    await _penyimpan?.hapus();
    _token = null;
    _nim = null;
    _nama = null;
    _sudahMasuk = false;
    notifyListeners();
  }
}
