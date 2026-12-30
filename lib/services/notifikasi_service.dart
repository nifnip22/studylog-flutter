import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Satu notifikasi masuk untuk mahasiswa.
class NotifikasiItem {
  final int id;
  final String nim;
  final String judul;
  final String isi;
  final String kategori;
  final DateTime? dibuat;

  const NotifikasiItem({
    required this.id,
    required this.nim,
    required this.judul,
    required this.isi,
    required this.kategori,
    this.dibuat,
  });

  factory NotifikasiItem.dariBaris(Map<String, dynamic> b) => NotifikasiItem(
    id: (b['id'] as num?)?.toInt() ?? 0,
    nim: '${b['nim']}',
    judul: '${b['judul']}',
    isi: '${b['isi']}',
    kategori: '${b['kategori'] ?? 'info'}',
    dibuat: DateTime.tryParse('${b['dibuat']}'),
  );
}

/// Mendengarkan tabel `notifikasi` Supabase lewat Realtime (postgres_changes).
///
/// Setiap baris baru milik NIM yang sedang masuk dikirim ke [aliran] untuk
/// ditampilkan sebagai popup ala pesan baru WhatsApp.
class NotifikasiService {
  NotifikasiService._();

  static final NotifikasiService instans = NotifikasiService._();

  final StreamController<NotifikasiItem> _pengendali =
      StreamController<NotifikasiItem>.broadcast();

  Stream<NotifikasiItem> get aliran => _pengendali.stream;

  RealtimeChannel? _kanal;
  String? _nim;
  int _idTerakhir = 0;

  String? get nimAktif => _nim;

  /// Mulai mendengarkan notifikasi untuk [nim]. Aman dipanggil berulang.
  Future<void> mulai(String nim) async {
    // Id tertinggi dicatat lebih dulu supaya riwayat notifikasi lama tidak ikut dipop-up.
    if (_nim == nim && _kanal != null) return;
    await berhenti();
    _nim = nim;

    final klien = Supabase.instance.client;

    // Catat id tertinggi saat ini supaya notifikasi lama tidak ikut muncul.
    try {
      final baris = await klien
          .from('notifikasi')
          .select('id')
          .eq('nim', nim)
          .order('id', ascending: false)
          .limit(1)
          .maybeSingle();
      _idTerakhir = (baris?['id'] as num?)?.toInt() ?? 0;
    } catch (_) {
      _idTerakhir = 0;
    }

    _kanal = klien
        .channel('notifikasi-$nim')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'notifikasi',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'nim',
            value: nim,
          ),
          callback: (payload) {
            // Realtime mengirim ulang baris yang sudah lewat saat reconnect; saring dengan id.
            final baris = payload.newRecord;
            final id = (baris['id'] as num?)?.toInt() ?? 0;
            if (id <= _idTerakhir) return;
            _idTerakhir = id;
            _pengendali.add(NotifikasiItem.dariBaris(baris));
          },
        )
        .subscribe();
  }

  Future<void> berhenti() async {
    final kanal = _kanal;
    _kanal = null;
    _nim = null;
    if (kanal != null) {
      try {
        await Supabase.instance.client.removeChannel(kanal);
      } catch (_) {
        // Kanal mungkin sudah tertutup saat keluar akun.
      }
    }
  }
}
