import 'package:studylog_flutter/models/laporan.dart';

/// Hasil satu percobaan pengiriman laporan ke server.
class HasilKirim {
  const HasilKirim.sukses(String this.serverId, {this.duplikat = false})
    : pesan = null,
      berhasil = true;

  const HasilKirim.gagal(String this.pesan)
    : serverId = null,
      duplikat = false,
      berhasil = false;

  final bool berhasil;
  final String? serverId;
  final String? pesan;
  final bool duplikat;
}

/// Kontrak pengiriman laporan fasilitas. Pelaksana produksi:
/// `SupabaseLaporan` (RPC `kirim_laporan`). Tes memakai implementasi palsu.
abstract class PengirimLaporan {
  Future<bool> sehat();

  Future<HasilKirim> kirim(Laporan laporan, {String? photoBase64});
}
