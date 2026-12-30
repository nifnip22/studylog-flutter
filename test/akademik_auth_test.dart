import 'package:flutter_test/flutter_test.dart';
import 'package:studylog_flutter/data/siam_dummy_data.dart';
import 'package:studylog_flutter/services/akademik_api.dart';
import 'package:studylog_flutter/services/penyimpan_sesi.dart';
import 'package:studylog_flutter/viewmodels/auth_store.dart';

class _SesiMemori implements PenyimpanSesi {
  SesiTersimpan? sesi;

  String? get token => sesi?.token;

  @override
  Future<SesiTersimpan?> baca() async => sesi;

  @override
  Future<void> simpan(SesiTersimpan nilai) async => sesi = nilai;

  @override
  Future<void> hapus() async => sesi = null;
}

/// Auth palsu: hanya menerima NIM demo + sandi benar, sisanya ditolak.
class _AuthPalsu implements AkademikApi {
  static const String nimDemo = '2311102441054';
  static const String sandiDemo = 'siam123';

  /// True = server tidak terjangkau (luring).
  bool luring = false;

  @override
  Future<Map<String, Object?>?> masuk(String nim, String sandi) async {
    if ((nim == nimDemo || nim == 'demo') && sandi == sandiDemo) {
      return <String, Object?>{
        'token': 'tok-uji',
        'nim': nimDemo,
        'nama': 'Rengga Pratama',
      };
    }
    return null;
  }

  @override
  Future<Map<String, Object?>?> cekSesi(String token) async {
    if (luring) return <String, Object?>{'jaringanGagal': true};
    if (token == 'tok-uji') {
      return <String, Object?>{'nim': nimDemo, 'nama': 'Rengga Pratama'};
    }
    return null;
  }

  @override
  Future<void> keluar(String token) async {}

  @override
  Future<Map<String, Object?>?> ambilAkademik() async => null;

  @override
  Future<List<Map<String, Object?>>?> daftarCatatan() async => null;

  @override
  Future<bool> simpanCatatan(Map<String, Object?> c) async => false;

  @override
  Future<bool> hapusCatatan(String id) async => false;

  @override
  Future<Map<String, Object?>?> ambilKrs(String nim) async => null;

  @override
  Future<Map<String, Object?>?> simpanKrs(
    String nim, {
    required String status,
    required List<String> kode,
  }) async => null;

  @override
  Future<Map<String, Object?>?> ajukanKrs(String nim) async => null;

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
}

void main() {
  group('SiamDummyData.gantiDari', () {
    test('mengganti data contoh dengan payload /akademik', () {
      SiamDummyData.gantiDari({
        'mahasiswa': {
          'nim': '999',
          'nama': 'Nama Server',
          'prodi': 'S1 Informatika',
          'fakultas': 'FIKOM',
          'angkatan': 2024,
          'kelas': 'IFC1',
          'semesterAktif': 3,
          'dosenWali': 'Pak Wali',
          'statusAktif': 'Aktif',
        },
        'penawaranKrs': [
          {
            'kode': 'IF999',
            'nama': 'MK Server',
            'sks': 2,
            'kelas': 'IFC1',
            'hari': 'Selasa',
            'jam': '08:00 - 10:00',
            'ruang': 'R.1',
            'dosen': 'D',
            'kuota': 30,
            'terisi': 10,
          },
        ],
        'nilai': [
          {
            'semester': 1,
            'kode': 'IF999',
            'nama': 'MK Server',
            'sks': 2,
            'huruf': 'A',
            'bobot': 4.0,
          },
        ],
        'sksDitempuh': 2,
        'ipsTerakhir': 4.0,
      }, waktu: '2026-12-30T10:00:00.000');

      expect(SiamDummyData.mahasiswa.nim, '999');
      expect(SiamDummyData.mahasiswa.nama, 'Nama Server');
      expect(SiamDummyData.penawaranKrs.single.kode, 'IF999');
      expect(SiamDummyData.riwayatNilai.single.bobot, 4.0);
      expect(SiamDummyData.sksDitempuh, 2);
      expect(SiamDummyData.ipsTerakhir, 4.0);
      expect(SiamDummyData.dariServer, isTrue);
      expect(SiamDummyData.terakhirSinkron, '2026-12-30T10:00:00.000');
      // ipk dihitung ulang dari riwayat yang baru
      expect(SiamDummyData.ipk, 4.0);
      // kunci yang tidak dikirim tetap memakai data contoh (tidak kosong)
      expect(SiamDummyData.tugasAkhir, isNotEmpty);
    });
  });

  group('AuthStore', () {
    test('masuk menyimpan token dan menandai sesi aktif', () async {
      final penyimpan = _SesiMemori();
      final store = AuthStore(api: _AuthPalsu(), penyimpan: penyimpan);

      await store.muat();
      expect(store.sudahMasuk, isFalse);

      final galat = await store.masuk('demo', 'siam123');
      expect(galat, isNull);
      expect(store.sudahMasuk, isTrue);
      expect(penyimpan.token, 'tok-uji');

      await store.keluar();
      expect(store.sudahMasuk, isFalse);
      expect(penyimpan.token, isNull);
    });

    test('sandi salah mengembalikan pesan galat', () async {
      final store = AuthStore(api: _AuthPalsu(), penyimpan: _SesiMemori());
      await store.muat();
      final galat = await store.masuk('demo', 'salah');
      expect(galat, isNotNull);
      expect(store.sudahMasuk, isFalse);
    });

    test('muat memakai token tersimpan yang masih sah', () async {
      final penyimpan = _SesiMemori()
        ..sesi = const SesiTersimpan(
          token: 'tok-uji',
          nim: '2311102441054',
          nama: 'Rengga Pratama',
        );
      final store = AuthStore(api: _AuthPalsu(), penyimpan: penyimpan);

      await store.muat();
      expect(store.sudahMasuk, isTrue);
      expect(store.nama, 'Rengga Pratama');
    });

    test('token kedaluwarsa dibuang saat muat', () async {
      final penyimpan = _SesiMemori()
        ..sesi = const SesiTersimpan(token: 'tok-basi');
      final store = AuthStore(api: _AuthPalsu(), penyimpan: penyimpan);

      await store.muat();
      expect(store.sudahMasuk, isFalse);
      expect(penyimpan.token, isNull);
    });

    test(
      'luring: sesi tersimpan tetap dipakai saat server tak terjangkau',
      () async {
        final penyimpan = _SesiMemori()
          ..sesi = const SesiTersimpan(
            token: 'tok-uji',
            nim: '2311102441054',
            nama: 'Rengga Pratama',
          );
        final api = _AuthPalsu()..luring = true;
        final store = AuthStore(api: api, penyimpan: penyimpan);

        await store.muat();
        expect(store.sudahMasuk, isTrue);
        expect(store.nim, '2311102441054');
        expect(penyimpan.token, 'tok-uji');
      },
    );

    test(
      'tanpa api, store langsung siap supaya tes tidak butuh jaringan',
      () async {
        final store = AuthStore();
        await store.muat();
        expect(store.siap, isTrue);
        expect(store.sudahMasuk, isTrue);
      },
    );
  });
}
