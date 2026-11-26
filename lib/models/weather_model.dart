/// Model data untuk cuaca terkini dari field `current` Open-Meteo API.
class CurrentWeather {
  final String time;
  final double temperature2m;
  final int relativeHumidity2m;
  final double apparentTemperature;
  final double precipitation;
  final int weatherCode;
  final double windSpeed10m;

  const CurrentWeather({
    required this.time,
    required this.temperature2m,
    required this.relativeHumidity2m,
    required this.apparentTemperature,
    required this.precipitation,
    required this.weatherCode,
    required this.windSpeed10m,
  });

  factory CurrentWeather.fromJson(Map<String, dynamic> json) {
    return CurrentWeather(
      time: (json['time'] as String?) ?? '',
      temperature2m: (json['temperature_2m'] as num?)?.toDouble() ?? 0.0,
      relativeHumidity2m: (json['relative_humidity_2m'] as num?)?.toInt() ?? 0,
      apparentTemperature:
          (json['apparent_temperature'] as num?)?.toDouble() ?? 0.0,
      precipitation: (json['precipitation'] as num?)?.toDouble() ?? 0.0,
      weatherCode: (json['weather_code'] as num?)?.toInt() ?? 0,
      windSpeed10m: (json['wind_speed_10m'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

/// Model data untuk prakiraan cuaca harian dari field `daily` Open-Meteo API.
class DailyForecast {
  final DateTime date;
  final int weatherCode;
  final double temperature2mMax;
  final double temperature2mMin;
  final int precipitationProbabilityMax;

  const DailyForecast({
    required this.date,
    required this.weatherCode,
    required this.temperature2mMax,
    required this.temperature2mMin,
    required this.precipitationProbabilityMax,
  });
}

/// Model respons lengkap dari Open-Meteo Weather Forecast API.
class WeatherData {
  final double latitude;
  final double longitude;
  final String timezone;
  final CurrentWeather current;
  final List<DailyForecast> daily;

  const WeatherData({
    required this.latitude,
    required this.longitude,
    required this.timezone,
    required this.current,
    required this.daily,
  });

  /// Peluang hujan maksimum hari ini (diambil dari hari pertama `daily`).
  int get todayPrecipitationProbability =>
      daily.isNotEmpty ? daily.first.precipitationProbabilityMax : 0;

  factory WeatherData.fromJson(Map<String, dynamic> json) {
    final currentMap = json['current'] as Map<String, dynamic>?;
    if (currentMap == null) {
      throw const FormatException('Data cuaca terkini tidak ditemukan.');
    }

    final dailyMap = json['daily'] as Map<String, dynamic>?;
    final dailyList = <DailyForecast>[];

    if (dailyMap != null) {
      final times = (dailyMap['time'] as List<dynamic>?) ?? [];
      final weatherCodes = (dailyMap['weather_code'] as List<dynamic>?) ?? [];
      final maxTemps = (dailyMap['temperature_2m_max'] as List<dynamic>?) ?? [];
      final minTemps = (dailyMap['temperature_2m_min'] as List<dynamic>?) ?? [];
      final precipProbs =
          (dailyMap['precipitation_probability_max'] as List<dynamic>?) ?? [];

      for (int i = 0; i < times.length; i++) {
        final parsedDate = DateTime.tryParse(times[i].toString());
        if (parsedDate == null) continue;

        dailyList.add(
          DailyForecast(
            date: parsedDate,
            weatherCode: i < weatherCodes.length
                ? (weatherCodes[i] as num?)?.toInt() ?? 0
                : 0,
            temperature2mMax: i < maxTemps.length
                ? (maxTemps[i] as num?)?.toDouble() ?? 0.0
                : 0.0,
            temperature2mMin: i < minTemps.length
                ? (minTemps[i] as num?)?.toDouble() ?? 0.0
                : 0.0,
            precipitationProbabilityMax: i < precipProbs.length
                ? (precipProbs[i] as num?)?.toInt() ?? 0
                : 0,
          ),
        );
      }
    }

    return WeatherData(
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      timezone: (json['timezone'] as String?) ?? 'auto',
      current: CurrentWeather.fromJson(currentMap),
      daily: dailyList,
    );
  }
}
