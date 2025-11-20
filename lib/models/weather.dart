class HourlyWeather {
  HourlyWeather({
    required this.time,
    required this.temperature,
    required this.humidity,
    required this.precipitation,
  });

  final DateTime time;
  final double temperature;
  final int humidity;
  final double precipitation;
}

class WeatherData {
  WeatherData({required this.hourly});

  final List<HourlyWeather> hourly;

  List<HourlyWeather> get today => _filterByDay(DateTime.now());

  List<HourlyWeather> get tomorrow =>
      _filterByDay(DateTime.now().add(const Duration(days: 1)));

  List<HourlyWeather> _filterByDay(DateTime date) {
    final int y = date.year;
    final int m = date.month;
    final int d = date.day;

    return hourly
        .where(
          (h) =>
              h.time.year == y && h.time.month == m && h.time.day == d,
        )
        .toList();
  }

  HourlyWeather? get currentHour {
    if (hourly.isEmpty) return null;
    final DateTime now = DateTime.now();

    HourlyWeather closest = hourly.first;
    Duration minDiff = hourly.first.time.difference(now).abs();

    for (final HourlyWeather h in hourly.skip(1)) {
      final Duration diff = h.time.difference(now).abs();
      if (diff < minDiff) {
        minDiff = diff;
        closest = h;
      }
    }
    return closest;
  }

  List<HourlyWeather> topHotHours(int count) {
    final List<HourlyWeather> sorted = List<HourlyWeather>.from(hourly)
      ..sort(
        (a, b) => b.temperature.compareTo(a.temperature),
      );
    if (sorted.length <= count) return sorted;
    return sorted.take(count).toList();
  }
}

