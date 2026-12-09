import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:stupid_simple_sheet/stupid_simple_sheet.dart';

import 'package:studylog_flutter/core/tema_siam.dart';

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
    this.radius = TemaSiam.radiusBesar,
  });

  @override
  Widget build(BuildContext context) {
    final gelap = Theme.of(context).brightness == Brightness.dark;
    return GlassContainer.card(
      shape: LiquidRoundedSuperellipse(borderRadius: radius),
      padding: padding,
      settings: LiquidGlassSettings(
        thickness: 18,
        blur: 14,
        glassColor: gelap
            ? const Color(0xFF1A2A42).withValues(alpha: 0.42)
            : Colors.white.withValues(alpha: 0.58),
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
        ? TemaSiam.kartuSolidGelap.withValues(alpha: 0.92)
        : TemaSiam.kartuSolidTerang.withValues(alpha: 0.94);

    return Material(
      color: warna,
      borderRadius: BorderRadius.circular(TemaSiam.radiusSedang),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(TemaSiam.radiusSedang),
            border: Border.all(
              color: gelap
                  ? Colors.white.withValues(alpha: 0.08)
                  : TemaSiam.mariner.withValues(alpha: 0.12),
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
