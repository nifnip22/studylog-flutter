import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import 'core/tema_siam.dart';
import 'data/report_repository.dart';
import 'data/siam_dummy_data.dart';
import 'data/siam_repository.dart';
import 'screens/laporan/laporan_fasilitas_page.dart';
import 'services/akademik_api.dart';
import 'services/supabase_akademik.dart';
import 'services/supabase_konfig.dart';
import 'services/notifikasi_lokal.dart';
import 'services/penyimpan_sesi.dart';
import 'services/penyimpan_tema.dart';
import 'ui/komponen/komponen_siam.dart';
import 'ui/komponen/popup_notifikasi.dart';
import 'ui/layar/akademik/krs/entri_krs_page.dart';
import 'ui/layar/akademik/krs/krs_view_model.dart';
import 'ui/layar/beranda/beranda_siam_page.dart';
import 'ui/layar/jadwal/jadwal_kalender_page.dart';
import 'ui/layar/lms/lms_page.dart';
import 'ui/layar/masuk/masuk_page.dart';
import 'ui/layar/pengaturan/pengaturan_page.dart';
import 'ui/layar/pengaturan/pengaturan_view_model.dart';
import 'viewmodels/auth_store.dart';
import 'viewmodels/laporan_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseKonfig.inisialisasi();
  await LiquidGlassWidgets.initialize();
  // Data akademik diambil dari Supabase sebelum frame pertama; bila jaringan
  // mati, entri cache SQLite terakhir yang dipakai.
  try {
    await SiamRepository().segarkan().timeout(const Duration(seconds: 8));
  } catch (_) {
    // Tanpa jaringan dan tanpa cache: layar memakai data contoh bawaan.
  }
  // Notifikasi tray + penjadwalan pengingat deadline (tetap bunyi walau app mati).
  try {
    await NotifikasiLokal.instans.inisialisasi();
    await NotifikasiLokal.instans.jadwalkanPengingat();
  } catch (_) {
    // Izin notifikasi ditolak / perangkat tidak mendukung: lanjut saja.
  }
  runApp(
    LiquidGlassWidgets.wrap(
      adaptiveQuality: true,
      // Kaca shader berat (premium) membuat raster frame lewat 16 ms di GPU
      // kelas menengah; `standard` tetap ber-gradien tapi jauh lebih ringan.
      theme: GlassThemeData.simple(quality: GlassQuality.standard),
      // Wajib untuk MaterialApp: tanpa ini mesin kaca tidak tahu aplikasi
      // sedang di mode terang, sehingga label bilah dan tepi kontrol dirender
      // untuk latar gelap — di mode terang hasilnya teks putih di atas latar
      // terang dan tidak terbaca (NF-UI-11).
      brightnessResolver: Theme.maybeBrightnessOf,
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => CatatanStore(api: SupabaseAkademik())..muat(),
          ),
          ChangeNotifierProvider(
            create: (_) => LaporanViewModel(ReportRepository()),
          ),
          ChangeNotifierProvider(
            create: (_) => KrsViewModel(
              api: SupabaseAkademik(),
              nim: SiamDummyData.mahasiswa.nim,
            )..muat(),
          ),
          ChangeNotifierProvider(
            create: (_) =>
                PengaturanViewModel(penyimpan: const PenyimpanTema())..muat(),
          ),
          ChangeNotifierProvider(
            create: (_) => AuthStore(
              api: SupabaseAkademik(),
              penyimpan: const PenyimpanSesi(),
            )..muat(),
          ),
        ],
        child: const GerbangAuth(),
      ),
    ),
  );
}

class CatatanMini {
  final String id;
  final String mataKuliah;
  final String judul;
  final String isi;
  const CatatanMini(this.mataKuliah, this.judul, this.isi, {this.id = ''});
}

/// Penyimpan catatan kuliah. Daftar disimpan di memori untuk tampilan cepat
/// dan dicerminkan ke MySQL lewat backend (`POST/GET/DELETE /catatan`).
///
/// Bila backend tidak terjangkau, catatan tetap hidup di memori sesi ini dan
/// `tersambung` bernilai false supaya layar bisa jujur soal sumber data.
class CatatanStore extends ChangeNotifier {
  CatatanStore({AkademikApi? api}) : _api = api;

  final AkademikApi? _api;
  final List<CatatanMini> _data = [];
  bool _tersambung = false;

  List<CatatanMini> get data => List.unmodifiable(_data);

  bool get tersambung => _tersambung;

  /// Memuat catatan dari backend. Dipanggil sekali saat aplikasi dibuka.
  Future<void> muat() async {
    final api = _api;
    if (api == null) return;
    final daftar = await api.daftarCatatan();
    if (daftar == null) {
      _tersambung = false;
      notifyListeners();
      return;
    }
    _data
      ..clear()
      ..addAll(
        daftar.map(
          (c) => CatatanMini(
            (c['mataKuliah'] ?? '').toString(),
            (c['judul'] ?? '').toString(),
            (c['isi'] ?? '').toString(),
            id: (c['id'] ?? '').toString(),
          ),
        ),
      );
    _tersambung = true;
    notifyListeners();
  }

  Future<void> tambah(CatatanMini catatan) async {
    final item = CatatanMini(
      catatan.mataKuliah,
      catatan.judul,
      catatan.isi,
      id: catatan.id.isEmpty ? const Uuid().v4() : catatan.id,
    );
    _data.add(item);
    notifyListeners();
    final api = _api;
    if (api == null) return;
    final ok = await api.simpanCatatan(<String, Object?>{
      'id': item.id,
      'nim': SiamDummyData.mahasiswa.nim,
      'mataKuliah': item.mataKuliah,
      'judul': item.judul,
      'isi': item.isi,
    });
    _tersambung = ok;
    notifyListeners();
  }

  Future<void> hapus(String id) async {
    _data.removeWhere((c) => c.id == id);
    notifyListeners();
    final api = _api;
    if (api == null) return;
    final ok = await api.hapusCatatan(id);
    _tersambung = ok;
    notifyListeners();
  }
}

class StudyLogApp extends StatelessWidget {
  final Widget? home;
  const StudyLogApp({super.key, this.home});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'SIAM Mobile | Universitas Mulia',
    theme: TemaSiam.terang(),
    darkTheme: TemaSiam.gelap(),
    themeMode: context.watch<PengaturanViewModel>().modeTema,
    home: home ?? const BerandaPage(),
  );
}

/// Gerbang rute: menampilkan layar masuk sampai [AuthStore] menyatakan sesi sah.
class GerbangAuth extends StatelessWidget {
  const GerbangAuth({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthStore>();
    final modeTema = context.watch<PengaturanViewModel>().modeTema;
    if (!auth.siap) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: TemaSiam.terang(),
        darkTheme: TemaSiam.gelap(),
        themeMode: modeTema,
        home: Scaffold(
          body: LatarSiam(
            child: Center(
              child: SizedBox(
                width: 26,
                height: 26,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: TemaSiam.mariner,
                ),
              ),
            ),
          ),
        ),
      );
    }
    return StudyLogApp(
      home: auth.sudahMasuk
          ? PendengarNotifikasi(
              nim: auth.nim ?? SiamDummyData.mahasiswa.nim,
              child: const BerandaPage(),
            )
          : const MasukPage(),
    );
  }
}

class BerandaPage extends StatefulWidget {
  const BerandaPage({super.key});
  @override
  State<BerandaPage> createState() => _BerandaPageState();
}

class _BerandaPageState extends State<BerandaPage> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final halaman = <Widget>[
      BerandaSiamPage(
        onBukaCatatan: () => Navigator.push(
          context,
          CupertinoPageRoute(builder: (_) => const DaftarPage()),
        ),
        onBukaLaporan: () => Navigator.push(
          context,
          CupertinoPageRoute(builder: (_) => const LaporanFasilitasPage()),
        ),
      ),
      const EntriKrsPage(),
      const JadwalKalenderPage(),
      const LmsPage(),
      const PengaturanPage(),
    ];

    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: _tab, children: halaman),
      bottomNavigationBar: GlassTabBar.bottom(
        selectedIndex: _tab,
        onTabSelected: (i) => setState(() => _tab = i),
        selectedIconColor: TemaSiam.mariner,
        selectedLabelColor: TemaSiam.mariner,
        tabs: const [
          GlassTab(
            icon: Icon(CupertinoIcons.house),
            activeIcon: Icon(CupertinoIcons.house_fill),
            label: 'Beranda',
          ),
          GlassTab(
            icon: Icon(CupertinoIcons.add_circled),
            activeIcon: Icon(CupertinoIcons.add_circled_solid),
            label: 'KRS',
          ),
          GlassTab(
            icon: Icon(CupertinoIcons.calendar),
            activeIcon: Icon(CupertinoIcons.calendar_today),
            label: 'Jadwal',
          ),
          GlassTab(
            icon: Icon(CupertinoIcons.collections),
            activeIcon: Icon(CupertinoIcons.collections_solid),
            label: 'LMS',
          ),
          GlassTab(
            icon: Icon(CupertinoIcons.settings),
            activeIcon: Icon(CupertinoIcons.settings_solid),
            label: 'Setting',
          ),
        ],
      ),
    );
  }
}

class DaftarPage extends StatelessWidget {
  const DaftarPage({super.key});

  void _bukaForm(BuildContext context) {
    Navigator.push(
      context,
      CupertinoPageRoute<void>(builder: (_) => const FormPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: bilahKacaSiam(context, judul: 'Catatan Kuliah'),
      body: LatarSiam(
        child: Consumer<CatatanStore>(
          builder: (context, store, _) {
            if (store.data.isEmpty) {
              return Padding(
                padding: EdgeInsets.only(
                  top:
                      MediaQuery.paddingOf(context).top +
                      TemaSiam.tinggiBilahKaca,
                ),
                child: KeadaanKosongSiam(
                  ikon: CupertinoIcons.doc_text,
                  judul: 'Belum ada catatan',
                  pesan:
                      'Simpan ringkasan kuliah supaya bisa dibaca lagi kapan saja.',
                  labelAksi: 'Tambah Catatan',
                  onAksi: () => _bukaForm(context),
                ),
              );
            }

            return ListView.separated(
              padding: TemaSiam.paddingIsi(context),
              itemCount: store.data.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(height: TemaSiam.antarKartu),
              itemBuilder: (context, index) {
                final item = store.data[index];
                return KartuDaftarSiam(
                  onTap: () => Navigator.push(
                    context,
                    CupertinoPageRoute<void>(
                      builder: (_) => DetailPage(catatan: item),
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: TemaSiam.mariner.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(
                            TemaSiam.radiusSedang,
                          ),
                        ),
                        child: const Icon(
                          CupertinoIcons.doc_text_fill,
                          size: 19,
                          color: TemaSiam.mariner,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              item.judul,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: teks.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(item.mataKuliah, style: teks.labelSmall),
                          ],
                        ),
                      ),
                      const Icon(CupertinoIcons.chevron_right, size: 18),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: GlassButton.custom(
        height: 52,
        style: GlassButtonStyle.prominent,
        tintColor: TemaSiam.mariner,
        shape: BentukSiam.kontrol,
        onTap: () => _bukaForm(context),
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(CupertinoIcons.add, size: 18),
              SizedBox(width: 8),
              Text(
                'Catatan Baru',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DetailPage extends StatelessWidget {
  final CatatanMini catatan;
  const DetailPage({super.key, required this.catatan});

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: bilahKacaSiam(context, judul: 'Detail Catatan'),
      body: LatarSiam(
        child: ListView(
          padding: TemaSiam.paddingIsi(context),
          children: <Widget>[
            KartuKacaSiam(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(catatan.mataKuliah, style: teks.labelMedium),
                  const SizedBox(height: 6),
                  Text(
                    catatan.judul,
                    style: teks.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            KartuDaftarSiam(child: Text(catatan.isi, style: teks.bodyMedium)),
          ],
        ),
      ),
    );
  }
}

class FormPage extends StatefulWidget {
  const FormPage({super.key});
  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  final _mk = TextEditingController();
  final _judul = TextEditingController();
  final _isi = TextEditingController();
  String? _galat;

  @override
  void dispose() {
    _mk.dispose();
    _judul.dispose();
    _isi.dispose();
    super.dispose();
  }

  void _simpan() {
    if (_mk.text.trim().isEmpty ||
        _judul.text.trim().isEmpty ||
        _isi.text.trim().isEmpty) {
      setState(() => _galat = 'Mata kuliah, judul, dan isi wajib diisi.');
      return;
    }
    context.read<CatatanStore>().tambah(
      CatatanMini(_mk.text.trim(), _judul.text.trim(), _isi.text.trim()),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: bilahKacaSiam(context, judul: 'Catatan Baru'),
      body: LatarSiam(
        child: ListView(
          padding: TemaSiam.paddingIsi(context),
          children: <Widget>[
            KartuDaftarSiam(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  GlassTextField(
                    controller: _mk,
                    placeholder: 'Mata kuliah',
                    surfaceStyle: GlassSurfaceStyle.solid,
                    shape: BentukSiam.kecil,
                    textCapitalization: TextCapitalization.sentences,
                  ),
                  const SizedBox(height: 12),
                  GlassTextField(
                    controller: _judul,
                    placeholder: 'Judul catatan',
                    surfaceStyle: GlassSurfaceStyle.solid,
                    shape: BentukSiam.kecil,
                    textCapitalization: TextCapitalization.sentences,
                  ),
                  const SizedBox(height: 12),
                  GlassTextArea(
                    controller: _isi,
                    placeholder: 'Isi catatan',
                    surfaceStyle: GlassSurfaceStyle.solid,
                    shape: BentukSiam.kecil,
                    minLines: 5,
                    maxLines: 10,
                  ),
                ],
              ),
            ),
            if (_galat != null) ...<Widget>[
              const SizedBox(height: 10),
              Text(
                _galat!,
                style: teks.labelSmall?.copyWith(color: TemaSiam.merah),
              ),
            ],
            const SizedBox(height: 20),
            GlassButton.custom(
              height: 50,
              width: double.infinity,
              style: GlassButtonStyle.prominent,
              tintColor: TemaSiam.mariner,
              shape: BentukSiam.kontrol,
              onTap: _simpan,
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(CupertinoIcons.tray_arrow_down_fill, size: 18),
                  SizedBox(width: 8),
                  Text(
                    'Simpan Catatan',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
