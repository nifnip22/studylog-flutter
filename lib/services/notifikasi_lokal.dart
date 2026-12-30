import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'package:studylog_flutter/data/siam_dummy_data.dart';

/// Notifikasi sistem Android (tray) — tetap muncul walau aplikasi ditutup.
///
/// Dua peran:
///   1. [tampilkan] — meneruskan notifikasi Supabase yang belum dibaca menjadi
///      notifikasi tray (dipanggil saat aplikasi dibuka kembali).
///   2. [jadwalkanPengingat] — menjadwalkan pengingat deadline dari data
///      akademik (tenggat materi LMS, jadwal ujian, agenda kalender) memakai
///      penjadwal lokal, jadi alarm tetap berbunyi saat aplikasi mati.
class NotifikasiLokal {
  NotifikasiLokal._();

  static final NotifikasiLokal instans = NotifikasiLokal._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _siap = false;

  static const String _kanalId = 'siam_umum';
  static const String _kanalReminder = 'siam_pengingat';

  Future<void> inisialisasi() async {
    if (_siap) return;
    tzdata.initializeTimeZones();
    try {
      final zona = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zona.identifier));
    } catch (_) {
      // Zona gagal dibaca: pakai UTC (pengingat meleset bila perangkat bukan UTC).
    }

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    await _plugin.initialize(
      settings: const InitializationSettings(android: android, iOS: ios),
    );
    _siap = true;
    await _mintaIzin();
  }

  Future<void> _mintaIzin() async {
    try {
      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
    } catch (_) {
      // Penolakan izin tidak boleh mematikan aplikasi.
    }
  }

  NotificationDetails _detail(String kanal) => NotificationDetails(
    android: AndroidNotificationDetails(
      kanal,
      kanal == _kanalReminder ? 'Pengingat Akademik' : 'Notifikasi SIAM',
      channelDescription: kanal == _kanalReminder
          ? 'Pengingat deadline tugas dan jadwal ujian'
          : 'Pengumuman dan aktivitas akademik',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: const DarwinNotificationDetails(),
  );

  /// Menampilkan notifikasi tray seketika.
  Future<void> tampilkan({
    required int id,
    required String judul,
    required String isi,
    String kanal = _kanalId,
  }) async {
    if (!_siap) await inisialisasi();
    try {
      await _plugin.show(
        id: id,
        title: judul,
        body: isi,
        notificationDetails: _detail(kanal),
      );
    } catch (_) {
      // Tray tidak tersedia (mis. izin ditolak).
    }
  }

  Future<void> _jadwalkan({
    required int id,
    required DateTime waktu,
    required String judul,
    required String isi,
  }) async {
    if (waktu.isBefore(DateTime.now())) return;
    try {
      await _plugin.zonedSchedule(
        id: id,
        title: judul,
        body: isi,
        scheduledDate: tz.TZDateTime.from(waktu, tz.local),
        notificationDetails: _detail(_kanalReminder),
        // Inexact: tidak butuh izin SCHEDULE_EXACT_ALARM, meleset beberapa menit.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (_) {
      // Penjadwalan gagal (izin/OS): abaikan, jangan ganggu alur aplikasi.
    }
  }

  /// Menjadwalkan ulang seluruh pengingat dari data akademik terkini.
  Future<void> jadwalkanPengingat() async {
    if (!_siap) await inisialisasi();
    try {
      await _plugin.cancelAll();
    } catch (_) {
      return;
    }

    // Tenggat materi LMS: pengingat H-1 pukul 09.00.
    final lms = SiamDummyData.materiLms;
    for (var i = 0; i < lms.length; i++) {
      final tanggal = bacaTanggal(lms[i].tenggat);
      if (tanggal == null) continue;
      final saat = DateTime(tanggal.year, tanggal.month, tanggal.day - 1, 9);
      await _jadwalkan(
        id: 1000 + i,
        waktu: saat,
        judul: 'Tenggat besok: ${lms[i].judul}',
        isi: '${lms[i].namaMk} (${lms[i].tipe}) · ${lms[i].tenggat}',
      );
    }

    // Jadwal ujian: pengingat H-1 pukul 19.00 dan pagi hari-H pukul 06.30.
    final ujian = SiamDummyData.jadwalUjian;
    for (var i = 0; i < ujian.length; i++) {
      final tanggal = bacaTanggal(ujian[i].tanggal);
      if (tanggal == null) continue;
      await _jadwalkan(
        id: 2000 + i * 2,
        waktu: DateTime(tanggal.year, tanggal.month, tanggal.day - 1, 19),
        judul: '${ujian[i].jenis} besok: ${ujian[i].nama}',
        isi: '${ujian[i].jam} · ${ujian[i].ruang}',
      );
      await _jadwalkan(
        id: 2001 + i * 2,
        waktu: DateTime(tanggal.year, tanggal.month, tanggal.day, 6, 30),
        judul: '${ujian[i].jenis} hari ini: ${ujian[i].nama}',
        isi: '${ujian[i].jam} · ${ujian[i].ruang}',
      );
    }

    // Agenda kalender: pengingat H-1 pukul 08.00.
    final agenda = SiamDummyData.kalenderAkademik;
    for (var i = 0; i < agenda.length; i++) {
      final tanggal = bacaTanggal(agenda[i].tanggal);
      if (tanggal == null) continue;
      await _jadwalkan(
        id: 3000 + i,
        waktu: DateTime(tanggal.year, tanggal.month, tanggal.day - 1, 8),
        judul: agenda[i].judul,
        isi: '${agenda[i].kategori} · ${agenda[i].tanggal}',
      );
    }
  }

  static const Map<String, int> _bulan = <String, int>{
    'jan': 1,
    'feb': 2,
    'mar': 3,
    'apr': 4,
    'mei': 5,
    'may': 5,
    'jun': 6,
    'jul': 7,
    'agu': 8,
    'agt': 8,
    'aug': 8,
    'sep': 9,
    'okt': 10,
    'oct': 10,
    'nov': 11,
    'des': 12,
    'dec': 12,
  };

  /// Membaca "15 Des 2026", "Senin, 12 Jan 2027", atau "14 - 20 Des 2026".
  static DateTime? bacaTanggal(String teks) {
    final cocok = RegExp(
      r'(\d{1,2})\s*[-\u2013]?\s*\d{0,2}\s*([A-Za-z]{3,})\s+(\d{4})',
    ).firstMatch(teks);
    if (cocok == null) return null;
    final hari = int.tryParse(cocok.group(1) ?? '');
    final bulan = _bulan[cocok.group(2)!.toLowerCase().substring(0, 3)];
    final tahun = int.tryParse(cocok.group(3) ?? '');
    if (hari == null || bulan == null || tahun == null) return null;
    return DateTime(tahun, bulan, hari);
  }
}
