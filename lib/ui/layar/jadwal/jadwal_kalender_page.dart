import 'package:flutter/cupertino.dart';

import 'package:studylog_flutter/ui/komponen/layar_kerangka_modul.dart';

/// Modul milik Hanif (10%): Jadwal Kuliah, Jadwal Ujian, Kalender Akademik.
class JadwalKalenderPage extends StatelessWidget {
  const JadwalKalenderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const LayarKerangkaModul(
      judul: 'Jadwal & Kalender',
      subjudul: 'Jadwal kuliah mingguan, jadwal ujian, dan kalender akademik.',
      pemilik: 'Hanif',
      ikon: CupertinoIcons.calendar,
      rencanaFitur: [
        'Jadwal kuliah per hari dengan penanda kelas berjalan',
        'Jadwal UTS & UAS lengkap dengan ruang ujian',
        'Kalender akademik semester aktif',
      ],
    );
  }
}
