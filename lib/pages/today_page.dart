import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models/weather.dart';
import '../widgets/common.dart';

class TodayPage extends StatefulWidget {
  const TodayPage({super.key, required this.weather});

  final WeatherData weather;

  @override
  State<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends State<TodayPage> {
  late final ScrollController _hourScrollController;

  @override
  void initState() {
    super.initState();
    _hourScrollController = ScrollController();
  }

  @override
  void dispose() {
    _hourScrollController.dispose();
    super.dispose();
  }

  String _describeTemperature(double temp) {
    if (temp >= 32) return 'Sangat panas';
    if (temp >= 28) return 'Cukup panas';
    if (temp >= 24) return 'Hangat';
    if (temp >= 20) return 'Sejuk';
    return 'Dingin';
  }

  @override
  Widget build(BuildContext context) {
    final HourlyWeather? current = widget.weather.currentHour;
    final List<HourlyWeather> today = widget.weather.today;

    final double? avgTemp = today.isNotEmpty
        ? today.map((HourlyWeather e) => e.temperature).reduce(
              (double a, double b) => a + b,
            ) /
            today.length
        : null;

    final DateTime now = DateTime.now();
    final String timeLabel =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} WIB';

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: MaxWidthContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ringkasan Cuaca Hari Ini',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color:
                                Theme.of(context).colorScheme.onBackground,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Cirebon, Jawa Barat  •  $timeLabel',
                          style: TextStyle(
                            fontSize: 13,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    if (avgTemp != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.accentSoft,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.thermostat_rounded,
                              size: 18,
                              color: AppColors.accent,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Rata-rata ${avgTemp.toStringAsFixed(1)}°C',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: AppColors.accent,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                if (current != null)
                  HoverCard(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: AppColors.accentSoft,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: Image.asset(
                                WeatherIcons.forPrecipitation(
                                  current.precipitation,
                                ),
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                          const SizedBox(width: 18),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${current.temperature.toStringAsFixed(1)}°C',
                                  style: TextStyle(
                                    fontSize: 30,
                                    fontWeight: FontWeight.w700,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onBackground,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _describeTemperature(current.temperature),
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Kelembapan ${current.humidity}%  •  Hujan ${current.precipitation.toStringAsFixed(1)} mm',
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
                  )
                else
                  Text(
                    'Data cuaca tidak tersedia untuk saat ini.',
                    style: TextStyle(
                      fontSize: 14,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurfaceVariant,
                    ),
                  ),
                const SizedBox(height: 24),
                const SizedBox(height: 24),
                LayoutBuilder(
                  builder:
                      (BuildContext context, BoxConstraints innerConstraints) {
                    final bool twoColumn = innerConstraints.maxWidth >= 640;
                    final Widget humidityCard = HoverCard(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.accentSoft,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.water_drop_outlined,
                              color: AppColors.accent,
                            ),
                          ),
                                const SizedBox(width: 10),
                                Text(
                                  'Kelembapan Saat Ini',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onBackground,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              current != null ? '${current.humidity}%' : '-',
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w700,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onBackground,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Semakin tinggi nilai kelembapan, udara terasa lebih lembab.',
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
                    );

                    final Widget rainCard = HoverCard(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: AppColors.accentSoft,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      Icons.umbrella_outlined,
                                      color: AppColors.accent,
                                    ),
                                  ),
                                const SizedBox(width: 10),
                                Text(
                                  'Potensi Curah Hujan',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onBackground,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              current != null
                                  ? '${current.precipitation.toStringAsFixed(1)} mm'
                                  : '-',
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w700,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onBackground,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Nilai lebih tinggi menandakan potensi hujan yang lebih besar.',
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
                    );

                    if (twoColumn) {
                      return Row(
                        children: [
                          Expanded(child: humidityCard),
                          const SizedBox(width: 16),
                          Expanded(child: rainCard),
                        ],
                      );
                    } else {
                      return Column(
                        children: [
                          humidityCard,
                          const SizedBox(height: 16),
                          rainCard,
                        ],
                      );
                    }
                  },
                ),
                const SizedBox(height: 24),
                Text(
                  'Perubahan suhu hari ini',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onBackground,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 120,
                  child: today.isEmpty
                      ? Center(
                          child: Text(
                            'Belum ada data untuk hari ini.',
                            style: TextStyle(
                              fontSize: 13,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                          ),
                        )
                      : Scrollbar(
                          controller: _hourScrollController,
                          thumbVisibility: kIsWeb,
                          interactive: true,
                          child: ListView.separated(
                            controller: _hourScrollController,
                            scrollDirection: Axis.horizontal,
                            itemBuilder:
                                (BuildContext context, int index) {
                              final HourlyWeather h = today[index];
                              final String hourLabel =
                                  '${h.time.hour.toString().padLeft(2, '0')}:00';
                              final ColorScheme cs =
                                  Theme.of(context).colorScheme;
                              final bool isRainy = h.precipitation >= 1;
                              final bool isDrizzle = !isRainy && h.precipitation > 0;
                              final Color baseColor = cs.surface;
                              final Color hoverColor = isRainy
                                  ? cs.primary.withOpacity(
                                      cs.brightness == Brightness.dark
                                          ? 0.26
                                          : 0.18,
                                    )
                                  : isDrizzle
                                      ? cs.primary.withOpacity(0.12)
                                      : cs.primary.withOpacity(0.08);
                              return SizedBox(
                                width: 90,
                                child: HoverCard(
                                  baseColor: baseColor,
                                  hoverColor: hoverColor,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 12,
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          hourLabel,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
                                        ),
                                        Text(
                                          '${h.temperature.toStringAsFixed(1)}°',
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w600,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onBackground,
                                          ),
                                        ),
                                        Text(
                                          '${h.humidity}% RH',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                            separatorBuilder:
                                (BuildContext context, int index) =>
                                    const SizedBox(width: 10),
                            itemCount: today.length,
                          ),
                        ),
                ),
          ],
        ),
      ),
    );
  }
}
