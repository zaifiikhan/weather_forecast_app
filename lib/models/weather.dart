/// Data models for the Weather Forecast app.

class CityResult {
  final String name;
  final String country;
  final String region;
  final double latitude;
  final double longitude;

  const CityResult({
    required this.name,
    required this.country,
    required this.region,
    required this.latitude,
    required this.longitude,
  });

  factory CityResult.fromJson(Map<String, dynamic> json) {
    return CityResult(
      name: (json['name'] ?? '') as String,
      country: (json['country'] ?? '') as String,
      region: (json['admin1'] ?? '') as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
    );
  }

  String get displayName =>
      region.isNotEmpty && region != name ? '$name, $region' : name;
}

class HourlyWeather {
  final DateTime time;
  final double temperature;
  final int weatherCode;

  const HourlyWeather({
    required this.time,
    required this.temperature,
    required this.weatherCode,
  });
}

class DailyWeather {
  final DateTime date;
  final int weatherCode;
  final double maxTemp;
  final double minTemp;

  const DailyWeather({
    required this.date,
    required this.weatherCode,
    required this.maxTemp,
    required this.minTemp,
  });
}

class WeatherData {
  final CityResult city;
  final double temperature;
  final double feelsLike;
  final int humidity;
  final double windSpeed;
  final int windDirection;
  final double pressure;
  final int weatherCode;
  final bool isDay;
  final DateTime updatedAt;
  final List<HourlyWeather> hourly;
  final List<DailyWeather> daily;

  const WeatherData({
    required this.city,
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.windDirection,
    required this.pressure,
    required this.weatherCode,
    required this.isDay,
    required this.updatedAt,
    required this.hourly,
    required this.daily,
  });

  factory WeatherData.fromJson(CityResult city, Map<String, dynamic> json) {
    final current = json['current'] as Map<String, dynamic>;
    final updatedAt =
        DateTime.parse(current['time'] as String);

    // Hourly forecast: next 24 hours starting from the current hour.
    final hourlyJson = json['hourly'] as Map<String, dynamic>;
    final hTimes = (hourlyJson['time'] as List).cast<String>();
    final hTemps = (hourlyJson['temperature_2m'] as List).cast<num>();
    final hCodes = (hourlyJson['weather_code'] as List).cast<num>();
    var startIndex = hTimes.indexWhere((t) {
      final dt = DateTime.parse(t);
      return !dt.isBefore(DateTime(updatedAt.year, updatedAt.month,
          updatedAt.day, updatedAt.hour));
    });
    if (startIndex < 0) startIndex = 0;
    final hourly = <HourlyWeather>[];
    for (var i = startIndex; i < hTimes.length && hourly.length < 24; i++) {
      hourly.add(HourlyWeather(
        time: DateTime.parse(hTimes[i]),
        temperature: hTemps[i].toDouble(),
        weatherCode: hCodes[i].toInt(),
      ));
    }

    // Daily forecast: 7 days.
    final dailyJson = json['daily'] as Map<String, dynamic>;
    final dTimes = (dailyJson['time'] as List).cast<String>();
    final dCodes = (dailyJson['weather_code'] as List).cast<num>();
    final dMax = (dailyJson['temperature_2m_max'] as List).cast<num>();
    final dMin = (dailyJson['temperature_2m_min'] as List).cast<num>();
    final daily = <DailyWeather>[
      for (var i = 0; i < dTimes.length; i++)
        DailyWeather(
          date: DateTime.parse(dTimes[i]),
          weatherCode: dCodes[i].toInt(),
          maxTemp: dMax[i].toDouble(),
          minTemp: dMin[i].toDouble(),
        ),
    ];

    return WeatherData(
      city: city,
      temperature: (current['temperature_2m'] as num).toDouble(),
      feelsLike: (current['apparent_temperature'] as num).toDouble(),
      humidity: (current['relative_humidity_2m'] as num).toInt(),
      windSpeed: (current['wind_speed_10m'] as num).toDouble(),
      windDirection: (current['wind_direction_10m'] as num).toInt(),
      pressure: (current['pressure_msl'] as num).toDouble(),
      weatherCode: (current['weather_code'] as num).toInt(),
      isDay: (current['is_day'] as num).toInt() == 1,
      updatedAt: updatedAt,
      hourly: hourly,
      daily: daily,
    );
  }
}
