import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:studylog_flutter/core/aturan_akademik.dart';
import 'package:studylog_flutter/core/palet_dsc.dart';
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
///
/// Tata letak mengikuti referensi kartu bank: kepala profil, kartu ringkasan
/// bergradien, grid aksi cepat 4x2, banner informasi, dan daftar agenda —
/// seluruh warna diambil dari palet DSC ([WarnaDsc]).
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
    final w = WarnaDsc.of(context);
    final batasSks = AturanAkademik.batasSksDariIps(SiamDummyData.ipsTerakhir);

    void bukaHalaman(Widget halaman) {
      Navigator.push(context, CupertinoPageRoute(builder: (_) => halaman));
    }

    return LatarSiam(
      child: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            TemaSiam.tepiLayar,
            14,
            TemaSiam.tepiLayar,
            130,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _KepalaProfil(
                nama: mhs.nama,
                nim: mhs.nim,
                inisial: _inisial(mhs.nama),
                onNotifikasi: () => _bukaNotifikasi(context),
                onProfil: () => bukaHalaman(const PengaturanPage()),
              ),
              const SizedBox(height: 16),
              _KartuRingkasan(
                ipk: SiamDummyData.ipk.toStringAsFixed(2),
                sks: SiamDummyData.sksDitempuh,
                targetSks: AturanAkademik.targetSksLulus,
                jatahSks: batasSks,
                ips: SiamDummyData.ipsTerakhir.toStringAsFixed(2),
                onRiwayat: () => bukaHalaman(const NilaiKhsPage()),
                onAmbilKrs: () => bukaHalaman(const EntriKrsPage()),
              ),
              const SizedBox(height: 14),
              _KartuAksiCepat(
                aksi: [
                  _ItemAksi(
                    ikon: CupertinoIcons.add_circled_solid,
                    label: 'Entri KRS',
                    onTap: () => bukaHalaman(const EntriKrsPage()),
                  ),
                  _ItemAksi(
                    ikon: CupertinoIcons.doc_chart_fill,
                    label: 'KRS & KHS',
                    onTap: () => bukaHalaman(const NilaiKhsPage()),
                  ),
                  _ItemAksi(
                    ikon: CupertinoIcons.calendar,
                    label: 'Jadwal',
                    onTap: () => bukaHalaman(const JadwalKalenderPage()),
                  ),
                  _ItemAksi(
                    ikon: CupertinoIcons.collections_solid,
                    label: 'LMS',
                    onTap: () => bukaHalaman(const LmsPage()),
                  ),
                  _ItemAksi(
                    ikon: CupertinoIcons.book_solid,
                    label: 'KKP / Skripsi',
                    onTap: () => bukaHalaman(const TugasAkhirPage()),
                  ),
                  _ItemAksi(
                    ikon: CupertinoIcons.doc_text_fill,
                    label: 'Catatan',
                    onTap: onBukaCatatan,
                  ),
                  _ItemAksi(
                    ikon: CupertinoIcons.exclamationmark_triangle_fill,
                    label: 'Lapor',
                    onTap: onBukaLaporan,
                  ),
                  _ItemAksi(
                    ikon: CupertinoIcons.square_grid_2x2_fill,
                    label: 'Lihat Semua',
                    onTap: () => _bukaLihatSemua(context),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _BannerInformasi(
                judul: 'Perwalian & Pengisian KRS dibuka hingga 20 Des 2026',
                onPelajari: () => bukaHalaman(const EntriKrsPage()),
              ),
              const SizedBox(height: 14),
              _KartuKuliahTerdekat(
                jadwal: SiamDummyData.penawaranKrs.first,
                onTap: () => bukaHalaman(const JadwalKalenderPage()),
              ),
              const SizedBox(height: 14),
              _KartuAgenda(
                agenda: SiamDummyData.kalenderAkademik.take(3).toList(),
                onTap: () => bukaHalaman(const JadwalKalenderPage()),
              ),
              const SizedBox(height: 8),
              Center(
                child: Column(
                  children: [
                    _JejakDsc(onBuka: () => _bukaLencanaDsc(context)),
                    const SizedBox(height: 6),
                    Text(
                      'Terakhir sinkron · data contoh',
                      style: TextStyle(fontSize: 10.5, color: w.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _inisial(String nama) {
    final bagian = nama.trim().split(RegExp(r'\s+'));
    if (bagian.isEmpty) return '?';
    if (bagian.length == 1) return bagian.first.characters.first.toUpperCase();
    return (bagian.first.characters.first + bagian[1].characters.first)
        .toUpperCase();
  }

  void _bukaLihatSemua(BuildContext context) {
    final w = WarnaDsc.of(context);
    final modul = <(IconData, String, Widget)>[
      (CupertinoIcons.add_circled_solid, 'Entri KRS', const EntriKrsPage()),
      (CupertinoIcons.doc_chart_fill, 'KRS & KHS', const NilaiKhsPage()),
      (
        CupertinoIcons.calendar,
        'Jadwal & Kalender',
        const JadwalKalenderPage(),
      ),
      (CupertinoIcons.collections_solid, 'LMS', const LmsPage()),
      (CupertinoIcons.book_solid, 'KKP / Skripsi', const TugasAkhirPage()),
      (CupertinoIcons.settings_solid, 'Pengaturan', const PengaturanPage()),
    ];
    bukaLembarSiam(
      context: context,
      builder: (lembarContext) => Padding(
        padding: const EdgeInsets.all(TemaSiam.tepiLayar),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Semua Layanan',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: w.foreground,
              ),
            ),
            const SizedBox(height: 12),
            for (final m in modul) ...[
              KartuDaftarSiam(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                onTap: () {
                  Navigator.of(lembarContext).pop();
                  Navigator.push(
                    context,
                    CupertinoPageRoute<void>(builder: (_) => m.$3),
                  );
                },
                child: Row(
                  children: [
                    Icon(m.$1, size: 20, color: w.accent),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        m.$2,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: w.foreground,
                        ),
                      ),
                    ),
                    Icon(
                      CupertinoIcons.chevron_right,
                      size: 16,
                      color: w.muted,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }

  void _bukaLencanaDsc(BuildContext context) {
    final w = WarnaDsc.of(context);
    bukaLembarSiam(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(
          TemaSiam.tepiLayar,
          18,
          TemaSiam.tepiLayar,
          28,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 26),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(TemaSiam.radiusHero),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [w.accent, w.flame],
                ),
              ),
              child: Column(
                children: [
                  const Text(
                    'DSC',
                    style: TextStyle(
                      fontSize: 44,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 4,
                      height: 1.0,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: 46,
                    height: 2,
                    color: Colors.white.withValues(alpha: 0.55),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'POWERED BY DEVELOPER STUDENT CLUB',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.4,
                      height: 1.5,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Ketuk tiga kali tulisan Powered by DSC di beranda untuk membuka lencana ini.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, height: 1.4, color: w.muted),
            ),
          ],
        ),
      ),
    );
  }

  void _bukaNotifikasi(BuildContext context) {
    final w = WarnaDsc.of(context);
    final agenda = SiamDummyData.kalenderAkademik.take(3).toList();
    bukaLembarSiam(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(TemaSiam.tepiLayar),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Notifikasi Akademik',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: w.foreground,
              ),
            ),
            const SizedBox(height: 12),
            for (final item in agenda) ...[
              KartuDaftarSiam(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Icon(CupertinoIcons.bell_circle_fill, color: w.accent),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.judul,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: w.foreground,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.tanggal,
                            style: TextStyle(fontSize: 11.5, color: w.muted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Kepala profil ──────────────────────────────────────────────────────────

class _KepalaProfil extends StatelessWidget {
  final String nama;
  final String nim;
  final String inisial;
  final VoidCallback onNotifikasi;
  final VoidCallback onProfil;

  const _KepalaProfil({
    required this.nama,
    required this.nim,
    required this.inisial,
    required this.onNotifikasi,
    required this.onProfil,
  });

  @override
  Widget build(BuildContext context) {
    final w = WarnaDsc.of(context);
    return Row(
      children: [
        _TileSpring(
          onTap: onProfil,
          child: Container(
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [w.accent, w.flame],
              ),
            ),
            child: Text(
              inisial,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _TileSpring(
            onTap: onProfil,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SIAM Mobile',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                    color: w.brand,
                  ),
                ),
                const SizedBox(height: 1),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        nama,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                          color: w.foreground,
                        ),
                      ),
                    ),
                    const SizedBox(width: 3),
                    Icon(CupertinoIcons.chevron_down, size: 12, color: w.muted),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      'NIM $nim',
                      style: TextStyle(fontSize: 11, color: w.muted),
                    ),
                    const SizedBox(width: 5),
                    Icon(CupertinoIcons.doc_on_doc, size: 11, color: w.muted),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        _TileSpring(
          onTap: onNotifikasi,
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: w.surface,
              shape: BoxShape.circle,
              border: Border.all(color: w.border),
              boxShadow: [
                BoxShadow(
                  color: w.foreground.withValues(alpha: 0.06),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                  spreadRadius: -6,
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(CupertinoIcons.bell_fill, size: 19, color: w.foreground),
                Positioned(
                  right: 11,
                  top: 10,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: w.brand,
                      shape: BoxShape.circle,
                      border: Border.all(color: w.surface, width: 1.5),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ── Kartu ringkasan bergradien ─────────────────────────────────────────────

class _KartuRingkasan extends StatelessWidget {
  final String ipk;
  final int sks;
  final int targetSks;
  final int jatahSks;
  final String ips;
  final VoidCallback onRiwayat;
  final VoidCallback onAmbilKrs;

  const _KartuRingkasan({
    required this.ipk,
    required this.sks,
    required this.targetSks,
    required this.jatahSks,
    required this.ips,
    required this.onRiwayat,
    required this.onAmbilKrs,
  });

  @override
  Widget build(BuildContext context) {
    final w = WarnaDsc.of(context);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(TemaSiam.radiusHero),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [w.accent, w.flame],
        ),
        boxShadow: [
          BoxShadow(
            color: w.flame.withValues(alpha: 0.30),
            blurRadius: 28,
            offset: const Offset(0, 16),
            spreadRadius: -16,
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -46,
            top: -54,
            child: Container(
              width: 176,
              height: 176,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.10),
              ),
            ),
          ),
          Positioned(
            right: 34,
            bottom: -72,
            child: Container(
              width: 148,
              height: 148,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(
                              'Indeks Prestasi',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.white.withValues(alpha: 0.90),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Icon(
                            CupertinoIcons.eye,
                            size: 14,
                            color: Colors.white.withValues(alpha: 0.80),
                          ),
                        ],
                      ),
                    ),
                    _TombolTransparan(label: 'Riwayat', onTap: onRiwayat),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      ipk,
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.05,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '/ 4.00',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withValues(alpha: 0.78),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  height: 1,
                  color: Colors.white.withValues(alpha: 0.26),
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _KolomRingkasan(
                        label: 'SKS Lulus',
                        nilai: '$sks/$targetSks',
                        sub: 'Target $targetSks SKS',
                        onTap: onRiwayat,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _KolomRingkasan(
                        label: 'Jatah KRS',
                        nilai: '$jatahSks SKS',
                        sub: 'Dari IPS $ips',
                        aksi: _TombolKecil(
                          label: 'Ambil KRS',
                          onTap: onAmbilKrs,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _KolomRingkasan extends StatelessWidget {
  final String label;
  final String nilai;
  final String sub;
  final VoidCallback? onTap;
  final Widget? aksi;

  const _KolomRingkasan({
    required this.label,
    required this.nilai,
    required this.sub,
    this.onTap,
    this.aksi,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Row(
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withValues(alpha: 0.90),
                ),
              ),
              const SizedBox(width: 3),
              Icon(
                CupertinoIcons.chevron_right,
                size: 11,
                color: Colors.white.withValues(alpha: 0.80),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              nilai,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            if (aksi != null) aksi!,
          ],
        ),
        const SizedBox(height: 3),
        Text(
          sub,
          style: TextStyle(
            fontSize: 10.5,
            color: Colors.white.withValues(alpha: 0.74),
          ),
        ),
      ],
    );
  }
}

class _TombolTransparan extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _TombolTransparan({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.22),
          borderRadius: BorderRadius.circular(TemaSiam.radiusKecil),
        ),
        child: Row(
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 3),
            const Icon(
              CupertinoIcons.chevron_right,
              size: 10,
              color: Colors.white,
            ),
          ],
        ),
      ),
    );
  }
}

class _TombolKecil extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _TombolKecil({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: PaletDsc.accentSoft,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: PaletDsc.tintaDiAtasAccent,
          ),
        ),
      ),
    );
  }
}

// ── Kartu aksi cepat 4x2 ───────────────────────────────────────────────────

class _ItemAksi {
  final IconData ikon;
  final String label;
  final VoidCallback onTap;

  const _ItemAksi({
    required this.ikon,
    required this.label,
    required this.onTap,
  });
}

class _KartuAksiCepat extends StatelessWidget {
  final List<_ItemAksi> aksi;

  const _KartuAksiCepat({required this.aksi});

  @override
  Widget build(BuildContext context) {
    final w = WarnaDsc.of(context);
    Widget baris(List<_ItemAksi> isi) => Row(
      children: [for (final a in isi) Expanded(child: _TombolAksi(item: a))],
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(6, 14, 6, 8),
      decoration: BoxDecoration(
        color: w.surface,
        borderRadius: BorderRadius.circular(TemaSiam.radiusBesar),
        border: Border.all(color: w.border),
        boxShadow: [
          BoxShadow(
            color: w.foreground.withValues(alpha: 0.05),
            blurRadius: 18,
            offset: const Offset(0, 10),
            spreadRadius: -12,
          ),
        ],
      ),
      child: Column(
        children: [
          baris(aksi.sublist(0, 4)),
          const SizedBox(height: 12),
          baris(aksi.sublist(4, 8)),
        ],
      ),
    );
  }
}

class _TombolAksi extends StatelessWidget {
  final _ItemAksi item;

  const _TombolAksi({required this.item});

  @override
  Widget build(BuildContext context) {
    final w = WarnaDsc.of(context);
    return _TileSpring(
      onTap: item.onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        child: Column(
          children: [
            Icon(item.ikon, size: 26, color: w.accent),
            const SizedBox(height: 7),
            Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10.5,
                height: 1.1,
                fontWeight: FontWeight.w600,
                color: w.foreground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Banner informasi ───────────────────────────────────────────────────────

class _BannerInformasi extends StatelessWidget {
  final String judul;
  final VoidCallback onPelajari;

  const _BannerInformasi({required this.judul, required this.onPelajari});

  @override
  Widget build(BuildContext context) {
    final w = WarnaDsc.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: w.surface,
        borderRadius: BorderRadius.circular(TemaSiam.radiusBesar),
        border: Border.all(color: w.border),
        boxShadow: [
          BoxShadow(
            color: w.foreground.withValues(alpha: 0.05),
            blurRadius: 18,
            offset: const Offset(0, 10),
            spreadRadius: -12,
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  judul,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    height: 1.32,
                    color: w.brand,
                  ),
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onPelajari,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: w.accent,
                      borderRadius: BorderRadius.circular(TemaSiam.radiusKecil),
                    ),
                    child: const Text(
                      'Pelajari Lebih Lanjut',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: PaletDsc.tintaDiAtasAccent,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    for (var i = 0; i < 5; i++) ...[
                      Container(
                        width: 16,
                        height: 3.5,
                        decoration: BoxDecoration(
                          color: i == 0
                              ? w.foreground.withValues(alpha: 0.75)
                              : w.border,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      if (i < 4) const SizedBox(width: 5),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          _IlustrasiBanner(warna: w),
        ],
      ),
    );
  }
}

class _IlustrasiBanner extends StatelessWidget {
  final WarnaDsc warna;

  const _IlustrasiBanner({required this.warna});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 92,
      height: 128,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Positioned(
            right: -8,
            top: 22,
            child: Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: warna.peach,
              ),
            ),
          ),
          Container(
            width: 66,
            height: 112,
            decoration: BoxDecoration(
              color: warna.surface2,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: warna.border, width: 1.5),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  CupertinoIcons.doc_text_fill,
                  size: 24,
                  color: warna.brand,
                ),
                const SizedBox(height: 8),
                Container(
                  width: 30,
                  height: 4,
                  decoration: BoxDecoration(
                    color: warna.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 5),
                Container(
                  width: 20,
                  height: 4,
                  decoration: BoxDecoration(
                    color: warna.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 2,
            right: 0,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: warna.surface,
                shape: BoxShape.circle,
                border: Border.all(color: warna.border),
                boxShadow: [
                  BoxShadow(
                    color: warna.foreground.withValues(alpha: 0.10),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                    spreadRadius: -6,
                  ),
                ],
              ),
              child: Icon(
                CupertinoIcons.checkmark_seal_fill,
                size: 19,
                color: warna.accent,
              ),
            ),
          ),
          Positioned(
            bottom: 6,
            left: 0,
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: warna.accentSoft,
                shape: BoxShape.circle,
              ),
              child: Icon(
                CupertinoIcons.calendar,
                size: 14,
                color: warna.accent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Kartu kuliah terdekat ──────────────────────────────────────────────────

class _KartuKuliahTerdekat extends StatelessWidget {
  final MataKuliahTawaran jadwal;
  final VoidCallback onTap;

  const _KartuKuliahTerdekat({required this.jadwal, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final w = WarnaDsc.of(context);
    return _TileSpring(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: w.surface,
          borderRadius: BorderRadius.circular(TemaSiam.radiusBesar),
          border: Border.all(color: w.border),
          boxShadow: [
            BoxShadow(
              color: w.foreground.withValues(alpha: 0.05),
              blurRadius: 18,
              offset: const Offset(0, 10),
              spreadRadius: -12,
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: w.accentSoft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(CupertinoIcons.clock_fill, size: 20, color: w.accent),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Kuliah terdekat',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3,
                      color: w.muted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    jadwal.nama,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: w.foreground,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${jadwal.hari}, ${jadwal.jam} · ${jadwal.ruang}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11.5, color: w.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(CupertinoIcons.chevron_right, size: 16, color: w.muted),
          ],
        ),
      ),
    );
  }
}

// ── Kartu agenda ───────────────────────────────────────────────────────────

class _KartuAgenda extends StatelessWidget {
  final List<AgendaKalender> agenda;
  final VoidCallback onTap;

  const _KartuAgenda({required this.agenda, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final w = WarnaDsc.of(context);
    return Container(
      decoration: BoxDecoration(
        color: w.surface,
        borderRadius: BorderRadius.circular(TemaSiam.radiusBesar),
        border: Border.all(color: w.border),
        boxShadow: [
          BoxShadow(
            color: w.foreground.withValues(alpha: 0.05),
            blurRadius: 18,
            offset: const Offset(0, 10),
            spreadRadius: -12,
          ),
        ],
      ),
      child: Column(
        children: [
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(TemaSiam.radiusBesar),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Agenda Terbaru',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: w.foreground,
                      ),
                    ),
                  ),
                  Icon(CupertinoIcons.chevron_right, size: 16, color: w.muted),
                ],
              ),
            ),
          ),
          Container(height: 1, color: w.border),
          for (var i = 0; i < agenda.length; i++) ...[
            _BarisAgenda(item: agenda[i]),
            if (i < agenda.length - 1)
              Padding(
                padding: const EdgeInsets.only(left: 64),
                child: Container(height: 1, color: w.border),
              ),
          ],
        ],
      ),
    );
  }
}

class _BarisAgenda extends StatelessWidget {
  final AgendaKalender item;

  const _BarisAgenda({required this.item});

  @override
  Widget build(BuildContext context) {
    final w = WarnaDsc.of(context);
    final (IconData ikon, Color warna) = switch (item.kategori) {
      'KRS' => (CupertinoIcons.doc_text_fill, w.accent),
      'Ujian' => (CupertinoIcons.pencil_ellipsis_rectangle, w.brand),
      'Libur' => (CupertinoIcons.sun_max_fill, w.success),
      _ => (CupertinoIcons.bell_fill, w.flame),
    };

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: warna.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(ikon, size: 18, color: warna),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.judul,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                    color: w.foreground,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${item.kategori} · ${item.tanggal}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11, color: w.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Jejak DSC (easter egg) ─────────────────────────────────────────────────

/// Chip kecil "Powered by DSC" di kaki beranda. Ketuk tiga kali atau tekan
/// lama untuk membuka lencana penuh "POWERED BY DEVELOPER STUDENT CLUB".
class _JejakDsc extends StatefulWidget {
  final VoidCallback onBuka;

  const _JejakDsc({required this.onBuka});

  @override
  State<_JejakDsc> createState() => _JejakDscState();
}

class _JejakDscState extends State<_JejakDsc> {
  static const int _ketukanRahasia = 3;
  int _ketukan = 0;

  void _ketuk() {
    _ketukan++;
    if (_ketukan >= _ketukanRahasia) {
      _ketukan = 0;
      widget.onBuka();
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = WarnaDsc.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _ketuk,
      onLongPress: widget.onBuka,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 20,
              height: 20,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [w.accent, w.flame],
                ),
              ),
              child: const Text(
                'DSC',
                style: TextStyle(
                  fontSize: 7,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.2,
                  height: 1.0,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              'Powered by DSC',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.2,
                color: w.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Efek tekan pegas ───────────────────────────────────────────────────────

class _TileSpring extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;

  const _TileSpring({required this.child, required this.onTap});

  @override
  State<_TileSpring> createState() => _TileSpringState();
}

class _TileSpringState extends State<_TileSpring> {
  bool _ditekan = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _ditekan = true),
      onTapUp: (_) {
        setState(() => _ditekan = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _ditekan = false),
      child: AnimatedScale(
        scale: _ditekan ? 0.94 : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutBack,
        child: widget.child,
      ),
    );
  }
}
