import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/weather.dart';

class WeatherRepository {
  static const double latitude = -6.71;
  static const double longitude = 108.56;

  Future<WeatherData> fetchWeather() async {
    final uri = Uri.parse(
      'https://api.open-meteo.com/v1/forecast'
      '?latitude=$latitude'
      '&longitude=$longitude'
      '&hourly=temperature_2m,relative_humidity_2m,precipitation'
      '&timezone=Asia%2FJakarta',
    );

    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Kode status: ${response.statusCode}');
    }

    final Map<String, dynamic> json =
        jsonDecode(response.body) as Map<String, dynamic>;
    final Map<String, dynamic> hourly =
        json['hourly'] as Map<String, dynamic>? ?? <String, dynamic>{};

    final List<dynamic> times = hourly['time'] as List<dynamic>? ?? [];
    final List<dynamic> temps =
        hourly['temperature_2m'] as List<dynamic>? ?? [];
    final List<dynamic> hums =
        hourly['relative_humidity_2m'] as List<dynamic>? ?? [];
    final List<dynamic> precs =
        hourly['precipitation'] as List<dynamic>? ?? [];

    final int length = [
      times.length,
      temps.length,
      hums.length,
      precs.length,
    ].reduce((value, element) => value < element ? value : element);

    final List<HourlyWeather> hourlyData = <HourlyWeather>[];
    for (int i = 0; i < length; i++) {
      hourlyData.add(
        HourlyWeather(
          time: DateTime.parse(times[i] as String),
          temperature: (temps[i] as num).toDouble(),
          humidity: (hums[i] as num).toInt(),
          precipitation: (precs[i] as num).toDouble(),
        ),
      );
    }

    return WeatherData(hourly: hourlyData);
  }
}

