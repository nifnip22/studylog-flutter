import 'package:flutter/material.dart';

import 'package:studylog_flutter/core/palet_dsc.dart';

/// Palet warna resmi SIAM Mobile — sekarang memakai palet DSC
/// (`dsc/src/app/globals.css`) beserta skala radius squircle dan jarak lega
/// sesuai Spesifikasi UI Remake.
class TemaSiam {
  TemaSiam._();

  // Palet utama (token terang DSC)
  static const Color mariner = PaletDsc.brand;
  static const Color marinerTua = PaletDsc.brandStrong;
  static const Color tinta = PaletDsc.foreground;
  static const Color tintaKartu = PaletDsc.gelapSurface;
  static const Color emas = PaletDsc.accent;
  static const Color merah = PaletDsc.danger;
  static const Color hijau = PaletDsc.success;
  static const Color jingga = PaletDsc.flame;
  static const Color abu = PaletDsc.muted;

  // Permukaan solid / semi-transparan untuk item daftar (dilarang kaca bertumpuk kaca)
  static const Color permukaanTerang = PaletDsc.surface2;
  static const Color kartuSolidTerang = PaletDsc.surface;
  static const Color kartuSolidGelap = PaletDsc.gelapSurface;

  // Skala sudut squircle konsisten (NF-UI-02)
  static const double radiusKecil = 12;
  static const double radiusSedang = 16;
  static const double radiusBesar = 24;
  static const double radiusHero = 32;

  // Jarak lega (NF-UI-05)
  static const double tepiLayar = 20;
  static const double antarKartu = 12;

  /// Tinggi bilah atas kaca (`GlassAppBar` bawaan paket memakai 44, bukan
  /// `kToolbarHeight` Material 56). Dipakai untuk menghitung jarak isi layar
  /// dan tinggi yang dilaporkan ke `Scaffold` (NF-UI-10).
  static const double tinggiBilahKaca = 44;

  /// Jarak isi layar di bawah bilah atas kaca yang transparan.
  ///
  /// Angkanya = inset status bar + tinggi bilah kaca + jeda. Sebelumnya dipakai
  /// `kToolbarHeight` (56) sehingga `Scaffold` menyediakan tinggi yang salah
  /// untuk bilah 44 dan isi bilah terpotong ke atas (NF-UI-10).
  static EdgeInsets paddingIsi(BuildContext context, {double bawah = 120}) {
    return EdgeInsets.fromLTRB(
      tepiLayar,
      MediaQuery.of(context).padding.top + tinggiBilahKaca + 16,
      tepiLayar,
      bawah,
    );
  }

  static ThemeData terang() {
    final skema = ColorScheme.fromSeed(
      seedColor: mariner,
      primary: mariner,
      secondary: emas,
      surface: permukaanTerang,
      error: merah,
      brightness: Brightness.light,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: skema,
      scaffoldBackgroundColor: permukaanTerang,
      cardTheme: CardThemeData(
        color: kartuSolidTerang,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusBesar),
          side: BorderSide(color: mariner.withValues(alpha: 0.10)),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: tinta,
        elevation: 0,
        centerTitle: false,
      ),
    );
  }

  static ThemeData gelap() {
    final skema = ColorScheme.fromSeed(
      seedColor: PaletDsc.gelapBrand,
      primary: PaletDsc.gelapBrand,
      secondary: PaletDsc.gelapAccent,
      surface: PaletDsc.gelapBackground,
      error: PaletDsc.gelapDanger,
      brightness: Brightness.dark,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: skema,
      scaffoldBackgroundColor: PaletDsc.gelapBackground,
      cardTheme: CardThemeData(
        color: kartuSolidGelap,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusBesar),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
    );
  }

  /// Latar gradien lembut (NF-UI-04: latar tidak pernah polos).
  static BoxDecoration latarGradien(BuildContext context) {
    final gelap = Theme.of(context).brightness == Brightness.dark;
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: gelap
            ? const [
                PaletDsc.gelapBackground,
                PaletDsc.gelapSurface2,
                PaletDsc.gelapSurface,
              ]
            : const [PaletDsc.peach, PaletDsc.background, PaletDsc.accentSoft],
      ),
    );
  }
}
