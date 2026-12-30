import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:provider/provider.dart';

import 'package:studylog_flutter/core/tema_siam.dart';
import 'package:studylog_flutter/ui/komponen/komponen_siam.dart';
import 'package:studylog_flutter/viewmodels/auth_store.dart';

/// Layar masuk (NIM + sandi). Sesi dikelola [AuthStore] lewat
/// `POST /auth/login` di backend; token disimpan supaya tidak perlu login ulang.
class MasukPage extends StatefulWidget {
  const MasukPage({super.key});

  @override
  State<MasukPage> createState() => _MasukPageState();
}

class _MasukPageState extends State<MasukPage> {
  final _nim = TextEditingController();
  final _sandi = TextEditingController();
  bool _proses = false;
  String? _galat;

  @override
  void dispose() {
    _nim.dispose();
    _sandi.dispose();
    super.dispose();
  }

  Future<void> _masuk() async {
    if (_proses) return;
    final nim = _nim.text.trim();
    final sandi = _sandi.text;
    if (nim.isEmpty || sandi.isEmpty) {
      setState(() => _galat = 'NIM dan sandi wajib diisi.');
      return;
    }
    setState(() {
      _proses = true;
      _galat = null;
    });
    final pesan = await context.read<AuthStore>().masuk(nim, sandi);
    if (!mounted) return;
    setState(() {
      _proses = false;
      _galat = pesan;
    });
  }

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Scaffold(
      body: LatarSiam(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(TemaSiam.tepiLayar),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Center(
                    child: Container(
                      width: 64,
                      height: 64,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(
                          TemaSiam.radiusBesar,
                        ),
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [TemaSiam.emas, TemaSiam.jingga],
                        ),
                      ),
                      child: const Icon(
                        CupertinoIcons.chart_bar_alt_fill,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'SIAM Mobile',
                    textAlign: TextAlign.center,
                    style: teks.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Masuk dengan NIM untuk melihat KRS, KHS, dan jadwal.',
                    textAlign: TextAlign.center,
                    style: teks.bodySmall,
                  ),
                  const SizedBox(height: 24),
                  KartuDaftarSiam(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: <Widget>[
                        GlassTextField(
                          controller: _nim,
                          placeholder: 'NIM atau nama pengguna',
                          keyboardType: TextInputType.text,
                          surfaceStyle: GlassSurfaceStyle.solid,
                          shape: BentukSiam.kecil,
                        ),
                        const SizedBox(height: 12),
                        GlassTextField(
                          controller: _sandi,
                          placeholder: 'Sandi',
                          obscureText: true,
                          surfaceStyle: GlassSurfaceStyle.solid,
                          shape: BentukSiam.kecil,
                        ),
                        if (_galat != null) ...<Widget>[
                          const SizedBox(height: 10),
                          Text(
                            _galat!,
                            style: teks.labelSmall?.copyWith(
                              color: TemaSiam.merah,
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        GlassButton.custom(
                          height: 48,
                          width: double.infinity,
                          style: GlassButtonStyle.prominent,
                          tintColor: TemaSiam.mariner,
                          shape: BentukSiam.kontrol,
                          onTap: _proses ? () {} : _masuk,
                          child: Text(
                            _proses ? 'Memeriksa...' : 'Masuk',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Akun demo: demo · sandi 123',
                    textAlign: TextAlign.center,
                    style: teks.labelSmall,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
