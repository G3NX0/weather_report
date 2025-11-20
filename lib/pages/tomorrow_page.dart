import 'package:flutter/material.dart';

import '../models/weather.dart';
import '../widgets/common.dart';

class TomorrowPage extends StatelessWidget {
  const TomorrowPage({super.key, required this.weather});

  final WeatherData weather;

  @override
  Widget build(BuildContext context) {
    final List<HourlyWeather> tomorrow = weather.tomorrow;

    return MaxWidthContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
            child: Text(
              'Ramalan Cuaca Besok',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.onBackground,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Detail perubahan suhu, kelembapan, dan curah hujan per jam untuk besok.',
              style: TextStyle(
                fontSize: 13,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: tomorrow.isEmpty
                ? Center(
                    child: Text(
                      'Data ramalan besok belum tersedia.',
                      style: TextStyle(
                        fontSize: 14,
                        color:
                            Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    itemBuilder: (BuildContext context, int index) {
                      final HourlyWeather h = tomorrow[index];
                      final String timeLabel =
                          '${h.time.hour.toString().padLeft(2, '0')}:00';
                      final ColorScheme cs =
                          Theme.of(context).colorScheme;
                      final bool isRainy = h.precipitation >= 1;
                      final bool isDrizzle =
                          !isRainy && h.precipitation > 0;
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

                      return HoverCard(
                        baseColor: baseColor,
                        hoverColor: hoverColor,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.accentSoft,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: Image.asset(
                                    WeatherIcons.forPrecipitation(
                                      h.precipitation,
                                    ),
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      timeLabel,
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
                                      'Suhu ${h.temperature.toStringAsFixed(1)}°C • Kelembapan ${h.humidity}%',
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
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    'Hujan',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                    ),
                                  ),
                                  Text(
                                    '${h.precipitation.toStringAsFixed(1)} mm',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onBackground,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    separatorBuilder:
                        (BuildContext context, int index) =>
                            const SizedBox(height: 12),
                    itemCount: tomorrow.length,
                  ),
          ),
        ],
      ),
    );
  }
}
