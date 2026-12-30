/// Kontrak operasi data akademik, catatan, KRS, berkas, dan sesi.
///
/// Pelaksana produksi: `SupabaseAkademik` (PostgreSQL + RPC). Tes memakai
/// pelaksana palsu di memori (`AkademikPalsu`, `_AuthPalsu`).
abstract class AkademikApi {
  Future<Map<String, Object?>?> ambilAkademik();

  Future<List<Map<String, Object?>>?> daftarCatatan();

  Future<bool> simpanCatatan(Map<String, Object?> catatan);

  Future<bool> hapusCatatan(String id);

  Future<Map<String, Object?>?> ambilKrs(String nim);

  Future<Map<String, Object?>?> simpanKrs(
    String nim, {
    required String status,
    required List<String> kode,
  });

  Future<Map<String, Object?>?> ajukanKrs(String nim);

  Future<String?> kirimBerkas({
    required String clientId,
    required String nim,
    required String jenis,
    required String nama,
    required String dataBase64,
    String mime,
    int ukuran,
  });

  Future<Map<String, Object?>?> masuk(String nim, String sandi);

  Future<Map<String, Object?>?> cekSesi(String token);

  Future<void> keluar(String token);
}
