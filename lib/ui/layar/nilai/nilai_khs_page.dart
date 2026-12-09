import 'package:flutter/cupertino.dart';

import 'package:studylog_flutter/ui/komponen/layar_kerangka_modul.dart';

/// Modul milik Andi (10%): Lihat KRS, Lihat KHS, Rekap Nilai.
class NilaiKhsPage extends StatelessWidget {
  const NilaiKhsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const LayarKerangkaModul(
      judul: 'KRS, KHS & Rekap Nilai',
      subjudul: 'Ringkasan KRS aktif, KHS per semester, dan transkrip IPK.',
      pemilik: 'Andi',
      ikon: CupertinoIcons.doc_chart_fill,
      rencanaFitur: [
        'Lihat KRS aktif beserta status persetujuan dosen wali',
        'Lihat KHS per semester dan IPS',
        'Rekap nilai kumulatif & progres SKS lulus (144 SKS)',
      ],
    );
  }
}
