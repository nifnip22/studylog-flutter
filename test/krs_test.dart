import 'package:flutter_test/flutter_test.dart';
import 'package:studylog_flutter/core/aturan_akademik.dart';
import 'package:studylog_flutter/core/hasil.dart';
import 'package:studylog_flutter/data/siam_dummy_data.dart';
import 'package:studylog_flutter/ui/layar/akademik/krs/krs_view_model.dart';

void main() {
  group('AturanAkademik', () {
    test('batas SKS mengikuti IPS terakhir', () {
      expect(AturanAkademik.batasSksDariIps(3.76), 24);
      expect(AturanAkademik.batasSksDariIps(2.80), 21);
      expect(AturanAkademik.batasSksDariIps(2.10), 18);
      expect(AturanAkademik.batasSksDariIps(1.60), 15);
      expect(AturanAkademik.batasSksDariIps(1.20), 12);
    });

    test('bobot nilai huruf sesuai skala 4.00', () {
      expect(AturanAkademik.bobotDariHuruf('A'), 4.00);
      expect(AturanAkademik.bobotDariHuruf('A-'), 3.75);
      expect(AturanAkademik.bobotDariHuruf('B+'), 3.50);
      expect(AturanAkademik.bobotDariHuruf('E'), 0.00);
    });
  });

  group('KrsViewModel', () {
    test('menolak mata kuliah yang bentrok jadwal dengan MK terpilih', () {
      final vm = KrsViewModel();
      // IF501 sudah terpilih default (Senin 08:00-10:30); IF508 Senin 09:00-11:30.
      final mkBentrok = SiamDummyData.penawaranKrs.firstWhere((m) => m.kode == 'IF508');
      final res = vm.tambah(mkBentrok);

      expect(res.gagal, isTrue);
      expect(res.galat?.jenis, JenisGalat.bentrokJadwal);
    });

    test('menambah dan menghapus MK non-bentrok memperbarui total SKS', () {
      final vm = KrsViewModel();
      final awal = vm.totalSks;
      final mkBaru = SiamDummyData.penawaranKrs.firstWhere((m) => m.kode == 'IF504');

      final resTambah = vm.tambah(mkBaru);
      expect(resTambah.berhasil, isTrue);
      expect(vm.totalSks, awal + mkBaru.sks);

      final resHapus = vm.hapus(mkBaru.kode);
      expect(resHapus.berhasil, isTrue);
      expect(vm.totalSks, awal);
    });

    test('setelah diajukan, perubahan ditolak sampai dikembalikan ke draft', () {
      final vm = KrsViewModel();
      expect(vm.ajukan().berhasil, isTrue);
      expect(vm.status, StatusKrs.diajukan);

      final mkBaru = SiamDummyData.penawaranKrs.firstWhere((m) => m.kode == 'IF505');
      expect(vm.tambah(mkBaru).gagal, isTrue);

      vm.bukaKembaliDraft();
      expect(vm.tambah(mkBaru).berhasil, isTrue);
    });
  });
}
