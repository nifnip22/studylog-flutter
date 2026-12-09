/// Konfigurasi aturan akademik (mengacu OD-02 & referensi SmartKampus).
/// Semua angka aturan dipusatkan di sini agar mudah disesuaikan bila BAAK
/// mengeluarkan kebijakan baru.
class AturanAkademik {
  AturanAkademik._();

  /// Target total SKS kelulusan S1 Informatika.
  static const int targetSksLulus = 144;

  /// Jumlah tatap muka rencana per mata kuliah dalam satu semester.
  static const int rencanaTatapMuka = 16;

  /// Batas maksimum SKS yang boleh diambil berdasarkan IPS semester lalu.
  static int batasSksDariIps(double ips) {
    if (ips >= 3.00) return 24;
    if (ips >= 2.50) return 21;
    if (ips >= 2.00) return 18;
    if (ips >= 1.50) return 15;
    return 12;
  }

  /// Pemetaan nilai huruf ke bobot angka (skala 4.00).
  static const Map<String, double> bobotNilai = <String, double>{
    'A': 4.00,
    'A-': 3.75,
    'B+': 3.50,
    'B': 3.00,
    'B-': 2.75,
    'C+': 2.50,
    'C': 2.00,
    'D': 1.00,
    'E': 0.00,
  };

  static double bobotDariHuruf(String huruf) =>
      bobotNilai[huruf.trim().toUpperCase()] ?? 0.0;

  /// Syarat minimum SKS untuk mengambil program akhir.
  static const int minSksKkp = 90;
  static const int minSksKkn = 100;
  static const int minSksSkripsi = 110;
}
