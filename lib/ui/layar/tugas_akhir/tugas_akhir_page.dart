import 'package:flutter/cupertino.dart';

import 'package:studylog_flutter/ui/komponen/layar_kerangka_modul.dart';

/// Modul milik Syanof (10%): KKP, KKN, dan Skripsi.
class TugasAkhirPage extends StatelessWidget {
  const TugasAkhirPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const LayarKerangkaModul(
      judul: 'KKP, KKN & Skripsi',
      subjudul: 'Pendaftaran, progres bimbingan, dan status berkas akhir.',
      pemilik: 'Syanof',
      ikon: CupertinoIcons.book_solid,
      rencanaFitur: [
        'Kuliah Kerja Praktik (KKP) — syarat min. 90 SKS',
        'Kuliah Kerja Nyata (KKN) — syarat min. 100 SKS',
        'Skripsi — judul, pembimbing, dan log bimbingan',
      ],
    );
  }
}
