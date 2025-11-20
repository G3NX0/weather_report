import 'package:flutter/material.dart';

import '../models/weather.dart';
import '../widgets/common.dart';

class StatsPage extends StatelessWidget {
  const StatsPage({super.key, required this.weather});

  final WeatherData weather;

  @override
  Widget build(BuildContext context) {
    final List<HourlyWeather> allPoints = weather.hourly;
    final List<HourlyWeather> top5 = weather.topHotHours(5);

    final double? maxTemp = allPoints.isNotEmpty
        ? weather.topHotHours(1).first.temperature
        : null;

    final double? minTemp = allPoints.isNotEmpty
        ? allPoints
            .map((HourlyWeather e) => e.temperature)
            .reduce((double a, double b) => a < b ? a : b)
        : null;

    final double? avgTemp = allPoints.isNotEmpty
        ? allPoints
                .map((HourlyWeather e) => e.temperature)
                .reduce((double a, double b) => a + b) /
            allPoints.length
        : null;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: MaxWidthContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Statistik Suhu yang Memuncak',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.onBackground,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Lihat beberapa jam dengan suhu tertinggi berdasarkan data yang tersedia.',
              style: TextStyle(
                fontSize: 13,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            if (minTemp != null && maxTemp != null && avgTemp != null)
              LayoutBuilder(
                builder:
                    (BuildContext context, BoxConstraints constraints) {
                  final double maxWidth = constraints.maxWidth;
                  int columns;
                  if (maxWidth >= 900) {
                    columns = 3;
                  } else if (maxWidth >= 600) {
                    columns = 2;
                  } else {
                    columns = 1;
                  }

                  const double spacing = 12;
                  final double itemWidth = columns == 1
                      ? maxWidth
                      : (maxWidth - (spacing * (columns - 1))) / columns;

                  Widget buildChip(String label, String value) {
                    return SizedBox(
                      width: itemWidth,
                      child: HoverCard(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                label,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                value,
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onBackground,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }

                  final List<Widget> chips = <Widget>[
                    buildChip(
                        'Suhu minimum', '${minTemp.toStringAsFixed(1)}°C'),
                    buildChip(
                        'Suhu rata-rata', '${avgTemp.toStringAsFixed(1)}°C'),
                    buildChip(
                        'Suhu maksimum', '${maxTemp.toStringAsFixed(1)}°C'),
                  ];

                  return Wrap(
                    spacing: spacing,
                    runSpacing: 10,
                    children: chips,
                  );
                },
              ),
            if (minTemp != null && maxTemp != null && avgTemp != null)
              const SizedBox(height: 16),
            if (allPoints.isNotEmpty)
              HoverCard(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: TemperatureLineChart(data: allPoints),
                ),
              ),
            const SizedBox(height: 16),
            if (maxTemp != null)
              HoverCard(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.accentSoft,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.local_fire_department_outlined,
                          color: AppColors.accent,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Puncak Suhu Tertinggi',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onBackground,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${maxTemp.toStringAsFixed(1)}°C',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onBackground,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Suhu di atas 32°C perlu diwaspadai, terutama untuk aktivitas luar ruangan.',
                              style: TextStyle(
                                fontSize: 13,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),
            if (top5.isEmpty)
              Text(
                'Belum ada data statistik yang bisa ditampilkan.',
                style: TextStyle(
                  fontSize: 14,
                  color:
                      Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              )
            else
              Column(
                children: [
                  for (int index = 0; index < top5.length; index++)
                    Padding(
                      padding: EdgeInsets.only(
                        bottom: index == top5.length - 1 ? 24 : 12,
                      ),
                      child: _StatRow(
                        item: top5[index],
                        index: index,
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.item,
    required this.index,
  });

  final HourlyWeather item;
  final int index;

  @override
  Widget build(BuildContext context) {
    final String dateLabel =
        '${item.time.day.toString().padLeft(2, '0')}/'
        '${item.time.month.toString().padLeft(2, '0')} '
        '${item.time.hour.toString().padLeft(2, '0')}:00';

    final double tempValue = (item.temperature / 100).clamp(0, 1);
    final double humidityValue = (item.humidity / 100).clamp(0, 1);

    return HoverCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    color: AppColors.accentSoft,
                  ),
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.accent,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$dateLabel WIB',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context)
                              .colorScheme
                              .onBackground,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Kelembapan ${item.humidity}% • Hujan ${item.precipitation.toStringAsFixed(1)} mm',
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context)
                              .colorScheme
                              .onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${item.temperature.toStringAsFixed(1)}°C',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.onBackground,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                minHeight: 6,
                value: tempValue,
                backgroundColor: AppColors.accentSoft.withOpacity(0.6),
                valueColor: const AlwaysStoppedAnimation<Color>(
                  AppColors.accent,
                ),
              ),
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                minHeight: 4,
                value: humidityValue,
                backgroundColor: AppColors.accentSoft.withOpacity(0.4),
                valueColor: AlwaysStoppedAnimation<Color>(
                  Theme.of(context).colorScheme.primary.withOpacity(0.8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
