import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:studylog_flutter/models/laporan.dart';
import 'package:studylog_flutter/services/laporan_api.dart';

/// Pengiriman laporan fasilitas lewat Supabase.
///
/// Idempoten: `localId` dikirim sebagai `client_report_id`; RPC `kirim_laporan`
/// mengembalikan baris lama bila id itu sudah ada, jadi kirim ulang tidak
/// pernah membuat entri ganda di server.
class SupabaseLaporan implements PengirimLaporan {
  SupabaseLaporan({SupabaseClient? klien}) : _klien = klien;

  final SupabaseClient? _klien;

  SupabaseClient get _c => _klien ?? Supabase.instance.client;

  @override
  Future<bool> sehat() async {
    try {
      await _c.from('laporan_fasilitas').select('id').limit(1);
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<HasilKirim> kirim(Laporan laporan, {String? photoBase64}) async {
    try {
      final hasil = await _c.rpc(
        'kirim_laporan',
        params: <String, Object?>{
          'p_client_id': laporan.localId,
          'p_title': laporan.title,
          'p_category': laporan.category,
          'p_description': laporan.description,
          'p_priority': laporan.priority,
          'p_created_at': laporan.createdAt.toIso8601String(),
          'p_latitude': laporan.latitude,
          'p_longitude': laporan.longitude,
          'p_punya_foto': photoBase64 != null,
          'p_foto': photoBase64,
        },
      );
      if (hasil is! Map || hasil['ok'] != true) {
        return const HasilKirim.gagal('Server menolak laporan.');
      }
      return HasilKirim.sukses(
        '${hasil['server_id']}',
        duplikat: hasil['duplikat'] == true,
      );
    } catch (galat) {
      return HasilKirim.gagal(
        'Koneksi gagal: $galat. Laporan tetap tersimpan dan bisa dikirim ulang.',
      );
    }
  }
}
