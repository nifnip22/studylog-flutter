import 'package:flutter_test/flutter_test.dart';
import 'package:studylog_flutter/core/hasil.dart';
import 'package:studylog_flutter/data/siam_dummy_data.dart';
import 'package:studylog_flutter/main.dart';
import 'package:studylog_flutter/services/akademik_api.dart';
import 'package:studylog_flutter/ui/layar/akademik/krs/krs_view_model.dart';

/// Pelaksana [AkademikApi] palsu di memori untuk menguji pencerminan catatan
/// dan KRS tanpa menyentuh jaringan Supabase.
class AkademikPalsu implements AkademikApi {
  final List<Map<String, Object?>> catatan = [];
  final List<Map<String, Object?>> krsPut = [];
  Map<String, Object?> krs = {'status': 'draft', 'kode': <String>[]};

  @override
  Future<Map<String, Object?>?> ambilAkademik() async => null;

  @override
  Future<List<Map<String, Object?>>?> daftarCatatan() async =>
      List<Map<String, Object?>>.of(catatan);

  @override
  Future<bool> simpanCatatan(Map<String, Object?> c) async {
    catatan.add(c);
    return true;
  }

  @override
  Future<bool> hapusCatatan(String id) async {
    catatan.removeWhere((c) => c['id'] == id);
    return true;
  }

  @override
  Future<Map<String, Object?>?> ambilKrs(String nim) async => krs;

  @override
  Future<Map<String, Object?>?> simpanKrs(
    String nim, {
    required String status,
    required List<String> kode,
  }) async {
    final isi = <String, Object?>{'status': status, 'kode': kode};
    krsPut.add(isi);
    krs = isi;
    return <String, Object?>{'nim': nim, ...isi};
  }

  @override
  Future<Map<String, Object?>?> ajukanKrs(String nim) async {
    krs = {'status': 'diajukan', 'kode': krs['kode']};
    return <String, Object?>{'nim': nim, ...krs};
  }

  @override
  Future<String?> kirimBerkas({
    required String clientId,
    required String nim,
    required String jenis,
    required String nama,
    required String dataBase64,
    String mime = 'application/octet-stream',
    int ukuran = 0,
  }) async => 'BRK-1';

  @override
  Future<Map<String, Object?>?> masuk(String nim, String sandi) async => null;

  @override
  Future<Map<String, Object?>?> cekSesi(String token) async => null;

  @override
  Future<void> keluar(String token) async {}
}

Future<void> _tunggu() =>
    Future<void>.delayed(const Duration(milliseconds: 10));

void main() {
  test('CatatanStore memuat, menambah, dan menghapus lewat API', () async {
    final backend = AkademikPalsu();
    final store = CatatanStore(api: backend);

    await store.muat();
    expect(store.data, isEmpty);
    expect(store.tersambung, isTrue);

    await store.tambah(const CatatanMini('IF501', 'SQLite', 'Isi catatan uji'));
    expect(store.data, hasLength(1));
    expect(backend.catatan.single['judul'], 'SQLite');
    expect(backend.catatan.single['nim'], '2311102441054');
    expect((backend.catatan.single['id'] as String).isNotEmpty, isTrue);

    final id = store.data.single.id;
    await store.hapus(id);
    expect(store.data, isEmpty);
    expect(backend.catatan, isEmpty);

    await store.muat();
    expect(store.data, isEmpty);
  });

  test('CatatanStore tanpa api tidak menyentuh jaringan', () async {
    final store = CatatanStore();
    await store.muat();
    await store.tambah(const CatatanMini('IF502', 'RPL', 'tanpa jaringan'));
    expect(store.data, hasLength(1));
    expect(store.tersambung, isFalse);
  });

  test('KrsViewModel memuat draf dari API dan mempertahankan status', () async {
    final backend = AkademikPalsu();
    backend.krs = {
      'status': 'diajukan',
      'kode': ['IF501', 'IF505'],
    };
    final vm = KrsViewModel(api: backend, nim: '2311102441054');

    await vm.muat();
    expect(vm.dipilih.map((m) => m.kode), ['IF501', 'IF505']);
    expect(vm.status, StatusKrs.diajukan);
    expect(vm.tersambung, isTrue);
  });

  test('KrsViewModel mengirim PUT tiap draf berubah', () async {
    final backend = AkademikPalsu();
    final vm = KrsViewModel(api: backend, nim: '2311102441054');
    await vm.muat();

    // IF504 (Rabu 10:30) tidak bentrok dengan IF501/IF502/IF503.
    final if504 = SiamDummyData.penawaranKrs.firstWhere(
      (m) => m.kode == 'IF504',
    );
    final hasil = vm.tambah(if504);
    expect(hasil, isA<Berhasil<MataKuliahTawaran>>());
    await _tunggu();
    expect(backend.krsPut, isNotEmpty);
    expect(backend.krsPut.last['kode'], contains('IF504'));

    vm.ajukan();
    await _tunggu();
    expect(backend.krsPut.last['status'], 'diajukan');
  });

  test('kirimBerkas mengembalikan serverId', () async {
    final backend = AkademikPalsu();
    final id = await backend.kirimBerkas(
      clientId: 'c1',
      nim: '2311102441054',
      jenis: 'KKP',
      nama: 'laporan.pdf',
      dataBase64: 'aXY=',
    );
    expect(id, 'BRK-1');
  });
}
