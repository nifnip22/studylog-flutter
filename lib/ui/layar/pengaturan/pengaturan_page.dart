import 'package:flutter/cupertino.dart';

import 'package:studylog_flutter/ui/komponen/layar_kerangka_modul.dart';

/// Modul milik Einstain (10%): Pengaturan in-app & pemeliharaan modul lama.
class PengaturanPage extends StatelessWidget {
  const PengaturanPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const LayarKerangkaModul(
      judul: 'Pengaturan',
      subjudul: 'Preferensi tampilan, penyimpanan lokal, dan info aplikasi.',
      pemilik: 'Einstain',
      ikon: CupertinoIcons.settings_solid,
      rencanaFitur: [
        'Tema terang / gelap & bahasa',
        'Ringkasan penyimpanan lokal & bersihkan cache',
        'Informasi versi SIAM Mobile & tim pengembang',
      ],
    );
  }
}
