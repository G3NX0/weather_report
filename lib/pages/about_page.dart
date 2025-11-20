import 'package:flutter/material.dart';

import '../widgets/common.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: MaxWidthContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tentang Weather Report',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.onBackground,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Weather Report adalah aplikasi laporan cuaca yang dirancang '
              'minimalis, modern, dan profesional. Aplikasi ini menampilkan '
              'ringkasan cuaca hari ini, ramalan cuaca besok, serta statistik '
              'suhu yang memuncak berdasarkan data aktual.',
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Sumber Data',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onBackground,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Data cuaca diambil secara langsung dari Open-Meteo API dengan '
              'parameter lokasi (-6.71, 108.56) dan zona waktu Asia/Jakarta. '
              'Aplikasi memanfaatkan data per jam untuk menghitung ringkasan, '
              'ramalan besok, hingga suhu tertinggi yang tercatat.',
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Fitur Utama',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onBackground,
              ),
            ),
            const SizedBox(height: 8),
            const BulletItem(
              text:
                  'Halaman ringkasan cuaca hari ini dengan informasi suhu, kelembapan, dan potensi hujan.',
            ),
            const BulletItem(
              text:
                  'Halaman ramalan besok yang menampilkan detail cuaca per jam.',
            ),
            const BulletItem(
              text:
                  'Halaman statistik suhu yang memuncak untuk memantau jam-jam terpanas.',
            ),
            const BulletItem(
              text:
                  'Desain responsif dengan navbar di web dan bottom navigation bar di Android.',
            ),
            const SizedBox(height: 20),
            Text(
              'Istilah & Satuan',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onBackground,
              ),
            ),
            const SizedBox(height: 8),
            const BulletItem(
              text:
                  '°C (derajat Celsius): satuan suhu udara yang digunakan di semua grafik dan kartu.',
            ),
            const BulletItem(
              text:
                  'RH (Relative Humidity): persentase kelembapan relatif udara, ditampilkan sebagai nilai kelembapan.',
            ),
            const BulletItem(
              text:
                  'Kelembapan: nilai RH dalam persen (%), semakin tinggi nilainya udara terasa lebih lembab.',
            ),
            const BulletItem(
              text:
                  'mm (milimeter): satuan tinggi curah hujan per jam, semakin besar angkanya potensi hujan semakin besar.',
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white.withOpacity(0.06)
                    : AppColors.accentSoft,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.light_mode_outlined,
                    color: AppColors.accent,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Aplikasi ini dirancang agar nyaman digunakan baik di layar kecil '
                      'seperti Android maupun di layar besar melalui web, dengan layout '
                      'yang rapi dan menghindari overflow.',
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.5,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
