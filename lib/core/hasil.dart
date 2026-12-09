/// Tipe hasil generik untuk operasi yang dapat gagal tanpa melempar exception.
/// Mengikuti prinsip P-5 (Galat adalah nilai) pada Blueprint Bab 4.
sealed class Hasil<T> {
  const Hasil();

  bool get berhasil => this is Berhasil<T>;
  bool get gagal => this is Gagal<T>;

  T? get nilai => switch (this) {
    Berhasil<T>(:final data) => data,
    Gagal<T>() => null,
  };

  Galat? get galat => switch (this) {
    Berhasil<T>() => null,
    Gagal<T>(:final kesalahan) => kesalahan,
  };

  R lipat<R>({
    required R Function(T data) jikaBerhasil,
    required R Function(Galat kesalahan) jikaGagal,
  }) {
    return switch (this) {
      Berhasil<T>(:final data) => jikaBerhasil(data),
      Gagal<T>(:final kesalahan) => jikaGagal(kesalahan),
    };
  }
}

final class Berhasil<T> extends Hasil<T> {
  final T data;
  const Berhasil(this.data);
}

final class Gagal<T> extends Hasil<T> {
  final Galat kesalahan;
  const Gagal(this.kesalahan);
}

enum JenisGalat {
  validasi,
  bentrokJadwal,
  batasSks,
  tidakDitemukan,
  jaringan,
  penyimpanan,
  tidakDiketahui,
}

class Galat {
  final JenisGalat jenis;
  final String pesan;
  final String? detail;

  const Galat({
    required this.jenis,
    required this.pesan,
    this.detail,
  });

  @override
  String toString() => detail == null ? pesan : '$pesan ($detail)';
}
