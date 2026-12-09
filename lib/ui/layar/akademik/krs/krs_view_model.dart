import 'package:flutter/foundation.dart';
import 'package:studylog_flutter/core/aturan_akademik.dart';
import 'package:studylog_flutter/core/hasil.dart';
import 'package:studylog_flutter/data/siam_dummy_data.dart';

/// Status siklus KRS mengikuti Blueprint Bab 3 (AK-01).
enum StatusKrs {
  draft('Draft'),
  diajukan('Menunggu Persetujuan PA'),
  disetujui('Disetujui Dosen Wali');

  final String label;
  const StatusKrs(this.label);
}

/// State & aturan bisnis Entri KRS (BR-KRS-02 s/d BR-KRS-05).
class KrsViewModel extends ChangeNotifier {
  final List<MataKuliahTawaran> _dipilih = <MataKuliahTawaran>[
    SiamDummyData.penawaranKrs[0],
    SiamDummyData.penawaranKrs[1],
    SiamDummyData.penawaranKrs[2],
  ];

  StatusKrs _status = StatusKrs.draft;
  String _kataKunci = '';

  List<MataKuliahTawaran> get dipilih => List.unmodifiable(_dipilih);
  StatusKrs get status => _status;
  String get kataKunci => _kataKunci;

  int get batasSks => AturanAkademik.batasSksDariIps(SiamDummyData.ipsTerakhir);

  int get totalSks => _dipilih.fold(0, (s, mk) => s + mk.sks);

  int get sisaSks => (batasSks - totalSks).clamp(0, batasSks);

  bool sudahDipilih(String kode) => _dipilih.any((m) => m.kode == kode);

  /// Mengembalikan mata kuliah terpilih yang jadwalnya bentrok dengan [mk],
  /// atau `null` jika tidak ada bentrok (atau jika [mk] sendiri sudah dipilih).
  MataKuliahTawaran? bentrokDenganPilihan(MataKuliahTawaran mk) {
    if (sudahDipilih(mk.kode)) return null;
    for (final eksisting in _dipilih) {
      if (eksisting.bentrokDengan(mk)) return eksisting;
    }
    return null;
  }

  List<MataKuliahTawaran> get penawaranTersaring {
    final q = _kataKunci.trim().toLowerCase();
    if (q.isEmpty) return SiamDummyData.penawaranKrs;
    return SiamDummyData.penawaranKrs.where((m) {
      return m.kode.toLowerCase().contains(q) ||
          m.nama.toLowerCase().contains(q) ||
          m.dosen.toLowerCase().contains(q) ||
          m.hari.toLowerCase().contains(q);
    }).toList();
  }

  void setKataKunci(String nilai) {
    _kataKunci = nilai;
    notifyListeners();
  }

  /// Menambah mata kuliah dengan validasi BR-KRS:
  /// - tidak bisa ubah jika sudah diajukan/disetujui
  /// - tidak duplikat
  /// - tidak melebihi batas SKS dari IPS
  /// - tidak bentrok hari & jam dengan MK yang sudah dipilih
  Hasil<MataKuliahTawaran> tambah(MataKuliahTawaran mk) {
    if (_status != StatusKrs.draft) {
      return const Gagal(
        Galat(
          jenis: JenisGalat.validasi,
          pesan: 'KRS sudah diajukan. Batalkan pengajuan dulu untuk mengubah.',
        ),
      );
    }
    if (sudahDipilih(mk.kode)) {
      return Gagal(
        Galat(
          jenis: JenisGalat.validasi,
          pesan: '${mk.kode} sudah ada di keranjang KRS.',
        ),
      );
    }
    if (totalSks + mk.sks > batasSks) {
      return Gagal(
        Galat(
          jenis: JenisGalat.batasSks,
          pesan: 'Melebihi jatah $batasSks SKS (tersisa $sisaSks SKS).',
        ),
      );
    }
    for (final eksisting in _dipilih) {
      if (eksisting.bentrokDengan(mk)) {
        return Gagal(
          Galat(
            jenis: JenisGalat.bentrokJadwal,
            pesan: 'Bentrok jadwal dengan ${eksisting.kode} (${eksisting.hari}, ${eksisting.jam}).',
          ),
        );
      }
    }
    _dipilih.add(mk);
    notifyListeners();
    return Berhasil(mk);
  }

  Hasil<void> hapus(String kode) {
    if (_status != StatusKrs.draft) {
      return const Gagal(
        Galat(
          jenis: JenisGalat.validasi,
          pesan: 'KRS sudah diajukan. Batalkan pengajuan dulu untuk menghapus.',
        ),
      );
    }
    _dipilih.removeWhere((m) => m.kode == kode);
    notifyListeners();
    return const Berhasil(null);
  }

  Hasil<StatusKrs> ajukan() {
    if (_dipilih.isEmpty) {
      return const Gagal(
        Galat(
          jenis: JenisGalat.validasi,
          pesan: 'Pilih minimal satu mata kuliah sebelum mengajukan KRS.',
        ),
      );
    }
    _status = StatusKrs.diajukan;
    notifyListeners();
    return Berhasil(_status);
  }

  void bukaKembaliDraft() {
    _status = StatusKrs.draft;
    notifyListeners();
  }
}
