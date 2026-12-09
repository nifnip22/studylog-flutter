import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:stupid_simple_sheet/stupid_simple_sheet.dart';

import 'package:studylog_flutter/core/tema_siam.dart';

/// Latar gradien + orb lembut khas iOS 26 agar efek refraksi Liquid Glass
/// terlihat hidup saat konten digulir di belakang bar kaca.
class LatarSiam extends StatelessWidget {
  final Widget child;
  const LatarSiam({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final gelap = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(decoration: TemaSiam.latarGradien(context)),
        Positioned(
          top: -90,
          right: -60,
          child: _OrbCahaya(
            ukuran: 260,
            warna: (gelap ? TemaSiam.mariner : const Color(0xFF4CA1F5))
                .withValues(alpha: gelap ? 0.34 : 0.28),
          ),
        ),
        Positioned(
          top: 260,
          left: -80,
          child: _OrbCahaya(
            ukuran: 230,
            warna: (gelap ? const Color(0xFF6C5CE7) : const Color(0xFF81C7FF))
                .withValues(alpha: gelap ? 0.24 : 0.26),
          ),
        ),
        Positioned(
          bottom: -70,
          right: -40,
          child: _OrbCahaya(
            ukuran: 240,
            warna: (gelap ? TemaSiam.emas : const Color(0xFF3DD598))
                .withValues(alpha: gelap ? 0.14 : 0.18),
          ),
        ),
        child,
      ],
    );
  }
}

class _OrbCahaya extends StatelessWidget {
  final double ukuran;
  final Color warna;
  const _OrbCahaya({required this.ukuran, required this.warna});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: 55, sigmaY: 55),
        child: Container(
          width: ukuran,
          height: ukuran,
          decoration: BoxDecoration(shape: BoxShape.circle, color: warna),
        ),
      ),
    );
  }
}

/// Kartu Liquid Glass untuk elemen hero/utama (NF-UI-01: pakai hemat,
/// maksimum satu lapisan kaca per layar, jangan tumpuk kaca di atas kaca).
class KartuKacaSiam extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  const KartuKacaSiam({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.radius = TemaSiam.radiusHero,
  });

  @override
  Widget build(BuildContext context) {
    final gelap = Theme.of(context).brightness == Brightness.dark;
    return GlassContainer.card(
      useOwnLayer: true,
      shape: LiquidRoundedSuperellipse(borderRadius: radius),
      padding: padding,
      settings: LiquidGlassSettings(
        thickness: 24,
        blur: 14,
        refractiveIndex: 1.52,
        glassColor: gelap
            ? const Color(0xFF1A2A42).withValues(alpha: 0.36)
            : Colors.white.withValues(alpha: 0.50),
      ),
      child: child,
    );
  }
}

/// Kartu solid/semi-transparan untuk item daftar (NF-UI-03: hindari kaca bertumpuk kaca).
class KartuDaftarSiam extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  const KartuDaftarSiam({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final gelap = Theme.of(context).brightness == Brightness.dark;
    final warna = gelap
        ? TemaSiam.kartuSolidGelap.withValues(alpha: 0.88)
        : TemaSiam.kartuSolidTerang.withValues(alpha: 0.88);

    return Material(
      color: warna,
      borderRadius: BorderRadius.circular(TemaSiam.radiusBesar),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(TemaSiam.radiusBesar),
            border: Border.all(
              color: gelap
                  ? Colors.white.withValues(alpha: 0.09)
                  : Colors.white.withValues(alpha: 0.75),
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Helper untuk membuka Bottom Sheet gaya iOS 26 via `stupid_simple_sheet`.
Future<T?> bukaLembarSiam<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  return Navigator.of(context).push<T>(
    StupidSimpleSheetRoute<T>(
      child: Builder(builder: builder),
    ),
  );
}
