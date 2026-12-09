import 'package:flutter/cupertino.dart';

import '../../komponen/layar_kerangka_modul.dart';

/// Modul milik Rengga (60%): LMS.
class LmsPage extends StatelessWidget {
  const LmsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const LayarKerangkaModul(
      judul: 'LMS',
      subjudul: 'Materi perkuliahan, tugas, dan unduhan lokal.',
      pemilik: 'Rengga',
      ikon: CupertinoIcons.collections_solid,
      rencanaFitur: [
        'Daftar mata kuliah aktif dan materi pertemuan',
        'Pengumpulan tugas & tenggat waktu',
        'Unduhan materi agar dapat dibaca tanpa jaringan',
      ],
    );
  }
}
