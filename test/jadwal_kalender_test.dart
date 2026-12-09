import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:provider/provider.dart';
import 'package:studylog_flutter/core/tema_siam.dart';
import 'package:studylog_flutter/data/siam_dummy_data.dart';
import 'package:studylog_flutter/ui/komponen/komponen_siam.dart';
import 'package:studylog_flutter/ui/layar/akademik/krs/krs_view_model.dart';
import 'package:studylog_flutter/ui/layar/jadwal/jadwal_kalender_page.dart';

Widget _bungkusUji({KrsViewModel? krsVm}) {
  final app = MaterialApp(
    theme: TemaSiam.terang(),
    home: const JadwalKalenderPage(),
  );

  return LiquidGlassWidgets.wrap(
    child: krsVm != null
        ? ChangeNotifierProvider<KrsViewModel>.value(value: krsVm, child: app)
        : app,
  );
}

void main() {
  group('JadwalKalenderPage', () {
    testWidgets(
      'menampilkan 3 tab, maksimal 1 KartuKacaSiam, dan jadwal kuliah per hari',
      (tester) async {
        final vm = KrsViewModel();
        await tester.pumpWidget(_bungkusUji(krsVm: vm));
        await tester.pumpAndSettle();

        expect(find.text('Jadwal & Kalender'), findsOneWidget);
        expect(find.text('Jadwal Kuliah'), findsOneWidget);
        expect(find.text('Jadwal Ujian'), findsOneWidget);
        expect(find.text('Kalender'), findsOneWidget);
        expect(find.byType(KartuKacaSiam), findsOneWidget);

        // Kelompok hari Senin-Jumat dan item default dari KrsViewModel.dipilih
        expect(find.text('Senin'), findsOneWidget);
        expect(find.text('Selasa'), findsOneWidget);
        expect(find.text('Pemrograman Mobile Lanjut'), findsOneWidget);
        expect(find.text('08:00 - 10:30 · Lab Mobile 2'), findsOneWidget);
        expect(find.text('M. Arifin, M.Kom.'), findsOneWidget);
        expect(find.text('Rekayasa Perangkat Lunak'), findsOneWidget);

        // Urutan waktu Senin: 08:00 muncul di atas 13:00
        final yPagi = tester.getTopLeft(
          find.text('Pemrograman Mobile Lanjut'),
        ).dy;
        final ySiang = tester.getTopLeft(
          find.text('Rekayasa Perangkat Lunak'),
        ).dy;
        expect(yPagi, lessThan(ySiang));

        // Klik item jadwal kuliah membuka lembar detail
        await tester.tap(find.text('Pemrograman Mobile Lanjut'));
        await tester.pumpAndSettle();

        expect(
          find.text('Detail jadwal perkuliahan semester aktif'),
          findsOneWidget,
        );
        expect(find.text('Senin, 08:00 - 10:30'), findsOneWidget);
        expect(find.text('Lab Mobile 2'), findsOneWidget);

        await tester.tap(find.text('Tutup'));
        await tester.pumpAndSettle();
        expect(
          find.text('Detail jadwal perkuliahan semester aktif'),
          findsNothing,
        );
      },
    );

    testWidgets(
      'tab Jadwal Ujian menampilkan daftar ujian lengkap dan membuka detail',
      (tester) async {
        final vm = KrsViewModel();
        await tester.pumpWidget(_bungkusUji(krsVm: vm));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Jadwal Ujian'));
        await tester.pumpAndSettle();

        expect(find.byType(KartuKacaSiam), findsOneWidget);

        final ujianPertama = SiamDummyData.jadwalUjian.first;
        expect(find.text(ujianPertama.nama), findsOneWidget);
        expect(
          find.text('${ujianPertama.tanggal} · ${ujianPertama.jam}'),
          findsOneWidget,
        );
        expect(find.text(ujianPertama.ruang), findsOneWidget);
        expect(find.text('Pengawas: ${ujianPertama.pengawas}'), findsOneWidget);

        await tester.tap(find.text(ujianPertama.nama));
        await tester.pumpAndSettle();

        expect(find.text('Detail jadwal pelaksanaan ujian'), findsOneWidget);
        expect(find.text(ujianPertama.pengawas), findsOneWidget);
      },
    );

    testWidgets(
      'tab Kalender menampilkan agenda beserta kategori dan membuka detail',
      (tester) async {
        final vm = KrsViewModel();
        await tester.pumpWidget(_bungkusUji(krsVm: vm));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Kalender'));
        await tester.pumpAndSettle();

        expect(find.byType(KartuKacaSiam), findsOneWidget);

        for (final agenda in SiamDummyData.kalenderAkademik) {
          await tester.scrollUntilVisible(
            find.text(agenda.judul),
            200,
            scrollable: find.byType(Scrollable).first,
          );
          expect(find.text(agenda.judul), findsOneWidget);
          expect(find.text(agenda.tanggal), findsOneWidget);
        }

        final agendaPertama = SiamDummyData.kalenderAkademik.first;
        await tester.scrollUntilVisible(
          find.text(agendaPertama.judul),
          -200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.text(agendaPertama.judul));
        await tester.pumpAndSettle();

        expect(find.text('Detail agenda kalender akademik'), findsOneWidget);
        expect(find.text(agendaPertama.tanggal), findsAtLeastNWidgets(1));
      },
    );

    testWidgets(
      'menampilkan empty state saat KRS kosong dan fallback saat tanpa Provider',
      (tester) async {
        final vmKosong = KrsViewModel();
        for (final mk in List<MataKuliahTawaran>.from(vmKosong.dipilih)) {
          vmKosong.hapus(mk.kode);
        }

        await tester.pumpWidget(_bungkusUji(krsVm: vmKosong));
        await tester.pumpAndSettle();
        expect(find.text('Belum Ada Jadwal Kuliah'), findsOneWidget);

        // Tanpa KrsViewModel provider -> fallback ke SiamDummyData.penawaranKrs
        await tester.pumpWidget(_bungkusUji());
        await tester.pumpAndSettle();
        expect(find.text('Pemrograman Mobile Lanjut'), findsOneWidget);
      },
    );
  });
}
