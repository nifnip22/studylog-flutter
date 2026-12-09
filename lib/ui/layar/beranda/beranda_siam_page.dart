import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:studylog_flutter/core/aturan_akademik.dart';
import 'package:studylog_flutter/core/tema_siam.dart';
import 'package:studylog_flutter/data/siam_dummy_data.dart';
import 'package:studylog_flutter/ui/komponen/komponen_siam.dart';
import 'package:studylog_flutter/ui/layar/akademik/krs/entri_krs_page.dart';
import 'package:studylog_flutter/ui/layar/jadwal/jadwal_kalender_page.dart';
import 'package:studylog_flutter/ui/layar/lms/lms_page.dart';
import 'package:studylog_flutter/ui/layar/nilai/nilai_khs_page.dart';
import 'package:studylog_flutter/ui/layar/pengaturan/pengaturan_page.dart';
import 'package:studylog_flutter/ui/layar/tugas_akhir/tugas_akhir_page.dart';

/// Beranda utama SIAM Mobile (milik Rengga — 60%).
/// Menampilkan ringkasan mahasiswa, kartu Liquid Glass hero, pintasan 12 fitur
/// baru + 2 fitur lama (Catatan Kuliah & Laporan Fasilitas).
class BerandaSiamPage extends StatelessWidget {
  final VoidCallback onBukaCatatan;
  final VoidCallback onBukaLaporan;

  const BerandaSiamPage({
    super.key,
    required this.onBukaCatatan,
    required this.onBukaLaporan,
  });

  @override
  Widget build(BuildContext context) {
    final mhs = SiamDummyData.mahasiswa;
    final teks = Theme.of(context).textTheme;
    final batasSks = AturanAkademik.batasSksDariIps(SiamDummyData.ipsTerakhir);

    final daftarModul = <_ItemModul>[
      _ItemModul('Entri KRS', 'Pilih MK & cek bentrok', CupertinoIcons.add_circled_solid, () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => const EntriKrsPage()));
      }),
      _ItemModul('KRS, KHS & Nilai', 'Transkrip & IPK', CupertinoIcons.doc_chart_fill, () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => const NilaiKhsPage()));
      }),
      _ItemModul('Jadwal & Kalender', 'Kuliah, UAS & agenda', CupertinoIcons.calendar, () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => const JadwalKalenderPage()));
      }),
      _ItemModul('LMS', 'Materi & tugas kuliah', CupertinoIcons.collections_solid, () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => const LmsPage()));
      }),
      _ItemModul('KKP, KKN & Skripsi', 'Syarat & bimbingan', CupertinoIcons.book_solid, () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => const TugasAkhirPage()));
      }),
      _ItemModul('Pengaturan', 'Tema, cache & info', CupertinoIcons.settings_solid, () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => const PengaturanPage()));
      }),
    ];

    return LatarSiam(
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            TemaSiam.tepiLayar,
            TemaSiam.tepiLayar,
            TemaSiam.tepiLayar,
            120,
          ),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'SIAM Mobile',
                        style: teks.labelLarge?.copyWith(
                          color: TemaSiam.mariner,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        mhs.nama,
                        style: teks.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '${mhs.nim} · ${mhs.prodi} (${mhs.kelas})',
                        style: teks.bodySmall,
                      ),
                    ],
                  ),
                ),
                CircleAvatar(
                  radius: 22,
                  backgroundColor: TemaSiam.mariner,
                  child: Text(
                    mhs.nama.substring(0, 1),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            // Satu-satunya lapisan Liquid Glass di layar ini (NF-UI-01).
            KartuKacaSiam(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    mhs.statusAktif,
                    style: teks.labelMedium?.copyWith(
                      color: TemaSiam.marinerTua,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _StatMini(label: 'IPK', nilai: SiamDummyData.ipk.toStringAsFixed(2)),
                      _StatMini(label: 'SKS Lulus', nilai: '${SiamDummyData.sksDitempuh}/${AturanAkademik.targetSksLulus}'),
                      _StatMini(label: 'Jatah KRS', nilai: '$batasSks SKS'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Text(
              'Layanan Akademik',
              style: teks.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: TemaSiam.antarKartu),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: daftarModul.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: TemaSiam.antarKartu,
                crossAxisSpacing: TemaSiam.antarKartu,
                childAspectRatio: 1.45,
              ),
              itemBuilder: (context, index) {
                final m = daftarModul[index];
                return KartuDaftarSiam(
                  onTap: m.onTap,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Icon(m.ikon, color: TemaSiam.mariner, size: 24),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            m.judul,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: teks.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            m.subjudul,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: teks.bodySmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 22),
            Text(
              'Fitur StudyLog (Dipertahankan)',
              style: teks.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: TemaSiam.antarKartu),
            KartuDaftarSiam(
              onTap: onBukaCatatan,
              child: const Row(
                children: [
                  Icon(CupertinoIcons.doc_text_fill, color: TemaSiam.mariner),
                  SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Catatan Perkuliahan', style: TextStyle(fontWeight: FontWeight.w700)),
                        Text('Simpan ringkasan materi tiap mata kuliah'),
                      ],
                    ),
                  ),
                  Icon(CupertinoIcons.chevron_right, size: 18),
                ],
              ),
            ),
            const SizedBox(height: TemaSiam.antarKartu),
            KartuDaftarSiam(
              onTap: onBukaLaporan,
              child: const Row(
                children: [
                  Icon(CupertinoIcons.exclamationmark_triangle_fill, color: TemaSiam.merah),
                  SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Laporan Fasilitas (Campus Report)', style: TextStyle(fontWeight: FontWeight.w700)),
                        Text('Lapor kerusakan ruang & fasilitas kampus offline-first'),
                      ],
                    ),
                  ),
                  Icon(CupertinoIcons.chevron_right, size: 18),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatMini extends StatelessWidget {
  final String label;
  final String nilai;
  const _StatMini({required this.label, required this.nilai});

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: teks.labelSmall),
          const SizedBox(height: 2),
          Text(
            nilai,
            style: teks.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _ItemModul {
  final String judul;
  final String subjudul;
  final IconData ikon;
  final VoidCallback onTap;
  const _ItemModul(this.judul, this.subjudul, this.ikon, this.onTap);
}
