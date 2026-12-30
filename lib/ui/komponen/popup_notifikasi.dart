import 'dart:async';

import 'package:flutter/cupertino.dart';

import 'package:studylog_flutter/core/palet_dsc.dart';
import 'package:studylog_flutter/core/tema_siam.dart';
import 'package:studylog_flutter/services/notifikasi_service.dart';

/// Menampilkan popup notifikasi ala pesan baru WhatsApp di tepi atas layar.
///
/// Popup hidup di Overlay, meluncur dari atas, hilang sendiri setelah 4,5 detik,
/// dan bisa ditutup dengan sekali ketuk atau geser ke atas.
void tampilkanNotifikasiMasuk(BuildContext context, NotifikasiItem item) {
  // Overlay dipakai agar banner bisa muncul di atas rute mana pun tanpa perlu navigator global.
  final overlay = Overlay.maybeOf(context);
  if (overlay == null) return;

  late OverlayEntry entri;
  entri = OverlayEntry(
    builder: (_) => _PopupNotifikasi(
      item: item,
      onTutup: () {
        if (entri.mounted) entri.remove();
      },
    ),
  );
  overlay.insert(entri);
}

class _PopupNotifikasi extends StatefulWidget {
  final NotifikasiItem item;
  final VoidCallback onTutup;

  const _PopupNotifikasi({required this.item, required this.onTutup});

  @override
  State<_PopupNotifikasi> createState() => _PopupNotifikasiState();
}

class _PopupNotifikasiState extends State<_PopupNotifikasi>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pengendali;
  late final Animation<Offset> _geser;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _pengendali = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
    _geser = Tween<Offset>(
      begin: const Offset(0, -1.4),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _pengendali, curve: Curves.easeOutBack));
    _pengendali.forward();
    _timer = Timer(const Duration(milliseconds: 4500), _tutup);
  }

  void _tutup() {
    _timer?.cancel();
    if (!mounted) return;
    _pengendali.reverse().whenComplete(() {
      if (mounted) widget.onTutup();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pengendali.dispose();
    super.dispose();
  }

  (IconData, Color) _ikonKategori(WarnaDsc w) {
    switch (widget.item.kategori) {
      case 'catatan':
        return (CupertinoIcons.doc_text_fill, w.accent);
      case 'krs':
        return (CupertinoIcons.doc_chart_fill, w.brand);
      case 'berkas':
        return (CupertinoIcons.paperclip, w.flame);
      default:
        return (CupertinoIcons.bell_fill, w.brand);
    }
  }

  String _waktu() {
    final dibuat = widget.item.dibuat;
    if (dibuat == null) return 'baru saja';
    final beda = DateTime.now().difference(dibuat);
    if (beda.inMinutes < 1) return 'baru saja';
    if (beda.inMinutes < 60) return '${beda.inMinutes} mnt lalu';
    if (beda.inHours < 24) return '${beda.inHours} jam lalu';
    return '${beda.inDays} hari lalu';
  }

  @override
  Widget build(BuildContext context) {
    final w = WarnaDsc.of(context);
    final (ikon, warna) = _ikonKategori(w);

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        bottom: false,
        child: SlideTransition(
          position: _geser,
          child: FadeTransition(
            // easeOutBack memberi hentakan kecil seperti notifikasi sistem saat tiba.
            opacity: _pengendali,
            child: GestureDetector(
              onTap: _tutup,
              onVerticalDragEnd: (d) {
                if ((d.primaryVelocity ?? 0) < -80) _tutup();
              },
              child: Container(
                margin: const EdgeInsets.fromLTRB(10, 6, 10, 0),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: w.surface,
                  borderRadius: BorderRadius.circular(TemaSiam.radiusSedang),
                  border: Border.all(color: w.border),
                  boxShadow: [
                    BoxShadow(
                      color: w.foreground.withValues(alpha: 0.18),
                      blurRadius: 22,
                      offset: const Offset(0, 10),
                      spreadRadius: -8,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: warna.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(ikon, size: 19, color: warna),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  widget.item.judul,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: w.foreground,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                _waktu(),
                                style: TextStyle(fontSize: 10, color: w.muted),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.item.isi,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              height: 1.25,
                              color: w.muted,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'SIAM Mobile · ketuk untuk tutup',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                              color: warna,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pembungkus layar yang mendengarkan notifikasi Realtime untuk [nim] lalu
/// memunculkan popup setiap ada baris baru di tabel `notifikasi`.
class PendengarNotifikasi extends StatefulWidget {
  final String nim;
  final Widget child;

  const PendengarNotifikasi({
    super.key,
    required this.nim,
    required this.child,
  });

  @override
  State<PendengarNotifikasi> createState() => _PendengarNotifikasiState();
}

class _PendengarNotifikasiState extends State<PendengarNotifikasi> {
  StreamSubscription<NotifikasiItem>? _langganan;

  @override
  void initState() {
    super.initState();
    _mulai();
  }

  Future<void> _mulai() async {
    await NotifikasiService.instans.tampilkanBelumDibaca(widget.nim);
    await NotifikasiService.instans.mulai(widget.nim);
    _langganan = NotifikasiService.instans.aliran.listen((item) {
      if (mounted) tampilkanNotifikasiMasuk(context, item);
    });
  }

  @override
  void didUpdateWidget(covariant PendengarNotifikasi oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.nim != widget.nim) {
      _langganan?.cancel();
      _mulai();
    }
  }

  @override
  void dispose() {
    _langganan?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
