import 'package:flutter/cupertino.dart';

import '../../../komponen/layar_kerangka_modul.dart';

/// Modul milik Rengga (60%): Entri KRS.
class EntriKrsPage extends StatelessWidget {
  const EntriKrsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const LayarKerangkaModul(
      judul: 'Entri KRS',
      subjudul: 'Pilih mata kuliah, cek batas SKS & bentrok jadwal.',
      pemilik: 'Rengga',
      ikon: CupertinoIcons.add_circled_solid,
      rencanaFitur: [
        'Daftar penawaran mata kuliah semester aktif',
        'Penghitung SKS otomatis sesuai IPS terakhir',
        'Validasi bentrok jadwal sebelum diajukan',
      ],
    );
  }
}
