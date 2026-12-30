import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import 'package:studylog_flutter/core/aturan_akademik.dart';
import 'package:studylog_flutter/core/tema_siam.dart';
import 'package:studylog_flutter/data/berkas_repository.dart';
import 'package:studylog_flutter/data/siam_dummy_data.dart';
import 'package:studylog_flutter/ui/komponen/komponen_siam.dart';

/// Modul milik Syanof (10%): KKP, KKN, dan Skripsi.
class TugasAkhirPage extends StatelessWidget {
  const TugasAkhirPage({super.key});

  @override
  Widget build(BuildContext context) {
    final daftarTugas = SiamDummyData.tugasAkhir;
    final sksSekarang = SiamDummyData.sksDitempuh;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: bilahKacaSiam(context, judul: 'KKP, KKN & Skripsi'),
      body: LatarSiam(
        child: ListView(
          padding: TemaSiam.paddingIsi(context),
          children: <Widget>[
            KartuKacaSiam(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Capaian SKS',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Text(
                        '$sksSekarang',
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: TemaSiam.mariner,
                            ),
                      ),
                      const SizedBox(width: 6),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          '/ ${AturanAkademik.targetSksLulus} SKS',
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  GlassProgressIndicator.linear(
                    value: (sksSekarang / AturanAkademik.targetSksLulus).clamp(
                      0.0,
                      1.0,
                    ),
                    color: TemaSiam.mariner,
                    height: 6,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            for (final tugas in daftarTugas) ...<Widget>[
              _KartuTugas(tugas: tugas, sksSekarang: sksSekarang),
              const SizedBox(height: TemaSiam.antarKartu),
            ],
          ],
        ),
      ),
    );
  }
}

class _KartuTugas extends StatelessWidget {
  final StatusTugasAkhir tugas;
  final int sksSekarang;

  const _KartuTugas({required this.tugas, required this.sksSekarang});

  bool get _memenuhi => sksSekarang >= tugas.syaratSks;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final warna = _memenuhi ? TemaSiam.hijau : TemaSiam.abu;

    return KartuDaftarSiam(
      onTap: () => _bukaDetail(context),
      child: Row(
        children: <Widget>[
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: warna.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(TemaSiam.radiusSedang),
            ),
            child: Icon(
              _memenuhi
                  ? CupertinoIcons.checkmark_seal_fill
                  : CupertinoIcons.lock_fill,
              color: warna,
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  tugas.jenis,
                  style: teks.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  tugas.status,
                  style: teks.labelSmall?.copyWith(
                    color: warna,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text('Syarat ${tugas.syaratSks} SKS', style: teks.labelSmall),
              ],
            ),
          ),
          const Icon(CupertinoIcons.chevron_right, size: 18),
        ],
      ),
    );
  }

  void _bukaDetail(BuildContext context) {
    final sisa = tugas.syaratSks - sksSekarang;

    bukaLembarSiam<void>(
      context: context,
      builder: (lembarContext) {
        final teks = Theme.of(lembarContext).textTheme;
        return Material(
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(TemaSiam.radiusHero),
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(TemaSiam.tepiLayar),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    tugas.jenis,
                    style: teks.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text('Status: ${tugas.status}', style: teks.bodySmall),
                  const SizedBox(height: 16),
                  _BagianBerkas(jenis: tugas.jenis),
                  const SizedBox(height: 18),
                  _baris(lembarContext, 'Judul', tugas.judul),
                  _baris(lembarContext, 'Pembimbing', tugas.pembimbing),
                  _baris(
                    lembarContext,
                    'Bimbingan',
                    '${tugas.jumlahBimbingan} kali',
                  ),
                  _baris(lembarContext, 'Syarat SKS', '${tugas.syaratSks} SKS'),
                  _baris(lembarContext, 'SKS saat ini', '$sksSekarang SKS'),
                  const SizedBox(height: 18),
                  if (_memenuhi)
                    GlassButton.custom(
                      height: 48,
                      width: double.infinity,
                      style: GlassButtonStyle.prominent,
                      tintColor: TemaSiam.mariner,
                      shape: BentukSiam.kontrol,
                      onTap: () {
                        Navigator.pop(lembarContext);
                        ToastSiam.tampilkan(
                          context,
                          'Simulasi pengajuan ${tugas.jenis} berhasil.',
                        );
                      },
                      child: const Text(
                        'Simulasi Pengajuan',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    )
                  else
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: TemaSiam.abu.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(
                          TemaSiam.radiusBesar,
                        ),
                      ),
                      child: Text(
                        'SKS belum mencukupi. Kurang $sisa SKS lagi untuk '
                        'mendaftar ${tugas.jenis}.',
                        style: teks.labelSmall,
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _baris(BuildContext context, String label, String nilai) {
    final teks = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(width: 104, child: Text(label, style: teks.labelSmall)),
          Expanded(
            child: Text(
              nilai,
              style: teks.bodySmall?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bagian unggah berkas pada lembar detail Tugas Akhir.
///
/// Berkas dipilih lewat galeri (image_picker), disalin ke folder aplikasi,
/// masuk antrean SQLite lebih dulu, lalu dikirim ke MySQL lewat `POST /berkas`.
/// Saat jaringan mati berkas tetap di antrean dan bisa dikirim ulang.
class _BagianBerkas extends StatefulWidget {
  final String jenis;

  const _BagianBerkas({required this.jenis});

  @override
  State<_BagianBerkas> createState() => _BagianBerkasState();
}

class _BagianBerkasState extends State<_BagianBerkas> {
  final BerkasRepository _repo = BerkasRepository();
  List<BerkasTugas> _daftar = const <BerkasTugas>[];
  bool _sibuk = false;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    try {
      final daftar = await _repo.daftar(jenis: widget.jenis);
      if (mounted) setState(() => _daftar = daftar);
    } catch (_) {
      // Tabel belum siap: biarkan daftar kosong.
    }
  }

  Future<void> _pilih() async {
    if (_sibuk) return;
    setState(() => _sibuk = true);
    try {
      final xfile = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (xfile == null) return;
      final item = await _repo.antrekan(
        nim: SiamDummyData.mahasiswa.nim,
        jenis: widget.jenis,
        nama: xfile.name,
        pathSumber: xfile.path,
      );
      await _muat();
      final ok = await _repo.kirim(item.localId);
      await _muat();
      if (!mounted) return;
      ToastSiam.tampilkan(
        context,
        ok
            ? 'Berkas ${widget.jenis} terkirim ke server.'
            : 'Berkas masuk antrean lokal, menunggu jaringan.',
      );
    } catch (galat) {
      if (mounted) {
        ToastSiam.tampilkan(
          context,
          'Gagal menambah berkas: $galat',
          gagal: true,
        );
      }
    } finally {
      if (mounted) setState(() => _sibuk = false);
    }
  }

  Future<void> _kirimUlang() async {
    if (_sibuk) return;
    setState(() => _sibuk = true);
    try {
      final jumlah = await _repo.kirimSemua();
      await _muat();
      if (!mounted) return;
      ToastSiam.tampilkan(
        context,
        jumlah == 0
            ? 'Belum ada berkas yang bisa dikirim (server tak terjangkau).'
            : '$jumlah berkas terkirim.',
        gagal: jumlah == 0,
      );
    } finally {
      if (mounted) setState(() => _sibuk = false);
    }
  }

  String _ukuran(int byte) {
    if (byte < 1024) return '$byte B';
    if (byte < 1024 * 1024) return '${(byte / 1024).toStringAsFixed(1)} KB';
    return '${(byte / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final adaTertunda = _daftar.any((b) => !b.terkirim);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                'Berkas ${widget.jenis}',
                style: teks.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            if (adaTertunda)
              GestureDetector(
                onTap: _kirimUlang,
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  child: Text(
                    'Kirim ulang',
                    style: teks.labelSmall?.copyWith(
                      color: TemaSiam.mariner,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (_daftar.isEmpty)
          Text(
            'Belum ada berkas. Tambahkan berkas (foto dokumen) untuk '
            '${widget.jenis}.',
            style: teks.bodySmall,
          )
        else
          for (final b in _daftar) ...<Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: <Widget>[
                  Icon(
                    b.terkirim
                        ? CupertinoIcons.checkmark_circle_fill
                        : CupertinoIcons.clock_fill,
                    size: 18,
                    color: b.terkirim ? TemaSiam.hijau : TemaSiam.abu,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          b.nama,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: teks.bodySmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${_ukuran(b.ukuran)} · '
                          '${b.terkirim ? 'Tersimpan di server' : 'Menunggu jaringan'}',
                          style: teks.labelSmall,
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () async {
                      await _repo.hapus(b.localId);
                      await _muat();
                    },
                    behavior: HitTestBehavior.opaque,
                    child: const Padding(
                      padding: EdgeInsets.all(6),
                      child: Icon(
                        CupertinoIcons.trash,
                        size: 16,
                        color: TemaSiam.abu,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        const SizedBox(height: 12),
        GlassButton.custom(
          height: 46,
          width: double.infinity,
          style: GlassButtonStyle.prominent,
          tintColor: TemaSiam.mariner,
          shape: BentukSiam.kontrol,
          onTap: _sibuk ? () {} : _pilih,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(CupertinoIcons.paperclip, size: 18),
              const SizedBox(width: 8),
              Text(
                _sibuk ? 'Memproses...' : 'Tambah Berkas',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
