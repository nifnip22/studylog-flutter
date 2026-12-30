import 'package:flutter/material.dart';

/// Token warna mentah DSC — disalin langsung dari `dsc/src/app/globals.css`
/// (blok `:root` untuk terang, blok `prefers-color-scheme: dark` untuk gelap).
///
/// Semua `static const` supaya bisa dipakai di konstanta lain (mis.
/// `TemaSiam`) tanpa kehilangan sifat `const`.
abstract final class PaletDsc {
  // ── Terang (:root) ──────────────────────────────────────────────────────
  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surface2 = Color(0xFFF6F3F0);
  static const Color foreground = Color(0xFF1A1412);
  static const Color muted = Color(0xFF6B625E);
  static const Color border = Color(0xFFE8E2DC);

  static const Color brand = Color(0xFFA80C0C);
  static const Color brandStrong = Color(0xFF8A0A0A);
  static const Color brandSoft = Color(0xFFFCE9E4);

  static const Color accent = Color(0xFFFF990B);
  static const Color accentStrong = Color(0xFFE88500);
  static const Color accentSoft = Color(0xFFFFF1D9);
  static const Color flame = Color(0xFFF25525);
  static const Color peach = Color(0xFFFDE3D3);

  static const Color success = Color(0xFF177A4A);
  static const Color danger = Color(0xFFB3261E);

  // ── Gelap (prefers-color-scheme: dark) ──────────────────────────────────
  static const Color gelapBackground = Color(0xFF120D0C);
  static const Color gelapSurface = Color(0xFF1A1312);
  static const Color gelapSurface2 = Color(0xFF241B19);
  static const Color gelapForeground = Color(0xFFF7F1EC);
  static const Color gelapMuted = Color(0xFFB9A9A2);
  static const Color gelapBorder = Color(0xFF2E2321);

  static const Color gelapBrand = Color(0xFFFF5B4A);
  static const Color gelapBrandStrong = Color(0xFFFF7A63);
  static const Color gelapBrandSoft = Color(0xFF3A1712);

  static const Color gelapAccent = Color(0xFFFFB03A);
  static const Color gelapAccentStrong = Color(0xFFFFC466);
  static const Color gelapAccentSoft = Color(0xFF3B2A0E);
  static const Color gelapFlame = Color(0xFFFF7043);
  static const Color gelapPeach = Color(0xFF3A241C);

  static const Color gelapSuccess = Color(0xFF52D08C);
  static const Color gelapDanger = Color(0xFFFF6B60);

  /// Warna teks di atas permukaan `accent` (kontras tinggi di kedua mode).
  static const Color tintaDiAtasAccent = Color(0xFF472200);
}

/// Sekumpulan token DSC yang sudah dipilih sesuai kecerahan tema aktif.
///
/// Dipakai widget yang harus ikut berubah saat mode gelap dinyalakan:
///
/// ```dart
/// final w = WarnaDsc.of(context);
/// Container(color: w.surface, child: Text('x', style: TextStyle(color: w.foreground)));
/// ```
class WarnaDsc {
  final Color background;
  final Color surface;
  final Color surface2;
  final Color foreground;
  final Color muted;
  final Color border;
  final Color brand;
  final Color brandStrong;
  final Color brandSoft;
  final Color accent;
  final Color accentStrong;
  final Color accentSoft;
  final Color flame;
  final Color peach;
  final Color success;
  final Color danger;

  const WarnaDsc({
    required this.background,
    required this.surface,
    required this.surface2,
    required this.foreground,
    required this.muted,
    required this.border,
    required this.brand,
    required this.brandStrong,
    required this.brandSoft,
    required this.accent,
    required this.accentStrong,
    required this.accentSoft,
    required this.flame,
    required this.peach,
    required this.success,
    required this.danger,
  });

  static const WarnaDsc terang = WarnaDsc(
    background: PaletDsc.background,
    surface: PaletDsc.surface,
    surface2: PaletDsc.surface2,
    foreground: PaletDsc.foreground,
    muted: PaletDsc.muted,
    border: PaletDsc.border,
    brand: PaletDsc.brand,
    brandStrong: PaletDsc.brandStrong,
    brandSoft: PaletDsc.brandSoft,
    accent: PaletDsc.accent,
    accentStrong: PaletDsc.accentStrong,
    accentSoft: PaletDsc.accentSoft,
    flame: PaletDsc.flame,
    peach: PaletDsc.peach,
    success: PaletDsc.success,
    danger: PaletDsc.danger,
  );

  static const WarnaDsc gelap = WarnaDsc(
    background: PaletDsc.gelapBackground,
    surface: PaletDsc.gelapSurface,
    surface2: PaletDsc.gelapSurface2,
    foreground: PaletDsc.gelapForeground,
    muted: PaletDsc.gelapMuted,
    border: PaletDsc.gelapBorder,
    brand: PaletDsc.gelapBrand,
    brandStrong: PaletDsc.gelapBrandStrong,
    brandSoft: PaletDsc.gelapBrandSoft,
    accent: PaletDsc.gelapAccent,
    accentStrong: PaletDsc.gelapAccentStrong,
    accentSoft: PaletDsc.gelapAccentSoft,
    flame: PaletDsc.gelapFlame,
    peach: PaletDsc.gelapPeach,
    success: PaletDsc.gelapSuccess,
    danger: PaletDsc.gelapDanger,
  );

  static WarnaDsc of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? gelap : terang;
}
