import 'package:flutter/material.dart';

import '../widgets/common.dart';

class HomeInfoPage extends StatelessWidget {
  const HomeInfoPage({super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: MaxWidthContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ringkasan Weather Report',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onBackground,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Weather Report merupakan aplikasi laporan cuaca yang '
                    'memanfaatkan API Open-Meteo. Open-Meteo adalah layanan '
                    'peramalan cuaca bebas kunci API yang menyediakan data '
                    'prakiraan berdasarkan model numerik cuaca modern.',
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Cara Kerja',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onBackground,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Open-Meteo menghitung prakiraan menggunakan beberapa model '
                    'cuaca global dan regional. Data yang ditampilkan di aplikasi '
                    'ini berasal dari data per jam untuk suhu udara (2m), '
                    'kelembapan relatif (RH), dan curah hujan (mm).',
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Fokus Aplikasi',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onBackground,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const BulletItem(
                    text:
                        'Memberikan gambaran cepat kondisi cuaca hari ini, termasuk suhu, kelembapan, dan potensi hujan.',
                  ),
                  const BulletItem(
                    text:
                        'Menyajikan ramalan per jam untuk esok hari sehingga pengguna bisa merencanakan aktivitas.',
                  ),
                  const BulletItem(
                    text:
                        'Menyoroti jam-jam dengan suhu tertinggi untuk membantu mengantisipasi cuaca panas.',
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Privasi & Akses',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onBackground,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'API Open-Meteo tidak memerlukan kunci API dan tidak '
                    'menggunakan data pribadi atau akun untuk mengakses prakiraan. '
                    'Weather Report hanya menampilkan data prakiraan berdasarkan '
                    'koordinat yang sudah ditentukan di aplikasi.',
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          decoration: BoxDecoration(
            color: colorScheme.surface.withOpacity(0.96),
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(24),
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 18,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: MaxWidthContainer(
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Weather Report',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: colorScheme.onBackground,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Laporan cuaca berbasis Open-Meteo, dirancang minimalis '
                        'dan ringan untuk pemantauan suhu, kelembapan, dan hujan.',
                        style: TextStyle(
                          fontSize: 11,
                          height: 1.4,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Text(
                      'Sumber Data',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onBackground,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Open-Meteo API\nZona waktu: Asia/Jakarta',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.4,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
