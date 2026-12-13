import 'package:flutter/material.dart';

import '../../../data/siam_dummy_data.dart';
import '../../komponen/komponen_siam.dart';

class TugasAkhirPage extends StatelessWidget {
  const TugasAkhirPage({super.key});

  @override
  Widget build(BuildContext context) {
    final daftarTugas = SiamDummyData.tugasAkhir;
    final sksSekarang = SiamDummyData.sksDitempuh;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('KKP, KKN & Skripsi'),
        backgroundColor: Colors.transparent,
      ),
      body: LatarSiam(
        child: SafeArea(
          // PERBAIKAN 1: kartu tidak tertimpa AppBar
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              KartuKacaSiam(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Capaian SKS',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('SKS yang telah ditempuh: $sksSekarang'),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              for (final tugas in daftarTugas)
                KartuDaftarSiam(
                  onTap: () {
                    final memenuhiSyarat = sksSekarang >= tugas.syaratSks;

                    bukaLembarSiam<void>(
                      context: context,
                      builder: (lembarContext) {
                        // PERBAIKAN 2: Material menghilangkan teks merah
                        return Align(
                          alignment: Alignment.bottomCenter,
                          child: Material(
                            color: Theme.of(lembarContext).colorScheme.surface,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(24),
                            ),
                            child: SafeArea(
                              top: false,
                              child: SingleChildScrollView(
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      tugas.jenis,
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    Text('Status: ${tugas.status}'),
                                    Text('Syarat SKS: ${tugas.syaratSks} SKS'),
                                    Text('SKS saat ini: $sksSekarang SKS'),
                                    const SizedBox(height: 8),
                                    Text('Judul: ${tugas.judul}'),
                                    Text('Pembimbing: ${tugas.pembimbing}'),
                                    Text(
                                      'Jumlah bimbingan: ${tugas.jumlahBimbingan} kali',
                                    ),
                                    const SizedBox(height: 20),
                                    if (memenuhiSyarat)
                                      SizedBox(
                                        width: double.infinity,
                                        child: ElevatedButton(
                                          onPressed: () {
                                            // PERBAIKAN 3: tutup lembar dulu
                                            Navigator.pop(lembarContext);
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  'Simulasi pengajuan berhasil.',
                                                ),
                                              ),
                                            );
                                          },
                                          child: const Text(
                                            'Simulasi Pengajuan',
                                          ),
                                        ),
                                      )
                                    else
                                      const Text(
                                        'SKS belum mencukupi untuk pengajuan.',
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                  child: ListTile(
                    title: Text(tugas.jenis),
                    subtitle: Text(tugas.status),
                    trailing: Icon(
                      sksSekarang >= tugas.syaratSks
                          ? Icons.check_circle
                          : Icons.lock_outline,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
