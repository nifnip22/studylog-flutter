import 'package:supabase_flutter/supabase_flutter.dart';

/// Konfigurasi proyek Supabase SIAM Mobile.
///
/// Publishable key boleh ada di aplikasi (memang untuk klien); secret key
/// TIDAK pernah ditulis di kode aplikasi.
class SupabaseKonfig {
  SupabaseKonfig._();

  static const String url = 'https://ladwfdubomlixdhvybhg.supabase.co';
  static const String publishableKey =
      'sb_publishable_gT4WtE2gZjqAp75U3bk9nQ_m5CE0TsL';

  static Future<void> inisialisasi() async {
    await Supabase.initialize(url: url, publishableKey: publishableKey);
  }
}
