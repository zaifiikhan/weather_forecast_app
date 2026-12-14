import 'package:flutter/material.dart';

/// Maps WMO weather codes (returned by the Open-Meteo API) to a
/// human-readable condition, an icon and a background gradient.
class WeatherCodes {
  static String label(int code) {
    switch (code) {
      case 0:
        return 'Clear Sky';
      case 1:
        return 'Mainly Clear';
      case 2:
        return 'Partly Cloudy';
      case 3:
        return 'Overcast';
      case 45:
      case 48:
        return 'Foggy';
      case 51:
      case 53:
      case 55:
        return 'Drizzle';
      case 56:
      case 57:
        return 'Freezing Drizzle';
      case 61:
      case 63:
      case 65:
        return 'Rain';
      case 66:
      case 67:
        return 'Freezing Rain';
      case 71:
      case 73:
      case 75:
      case 77:
        return 'Snow';
      case 80:
      case 81:
      case 82:
        return 'Rain Showers';
      case 85:
      case 86:
        return 'Snow Showers';
      case 95:
        return 'Thunderstorm';
      case 96:
      case 99:
        return 'Thunderstorm with Hail';
      default:
        return 'Unknown';
    }
  }

  static IconData icon(int code, {bool isDay = true}) {
    switch (code) {
      case 0:
      case 1:
        return isDay ? Icons.wb_sunny : Icons.nightlight_round;
      case 2:
        return isDay ? Icons.wb_cloudy : Icons.cloud;
      case 3:
        return Icons.cloud;
      case 45:
      case 48:
        return Icons.foggy;
      case 51:
      case 53:
      case 55:
      case 56:
      case 57:
        return Icons.grain;
      case 61:
      case 63:
      case 65:
      case 66:
      case 67:
      case 80:
      case 81:
      case 82:
        return Icons.umbrella;
      case 71:
      case 73:
      case 75:
      case 77:
      case 85:
      case 86:
        return Icons.ac_unit;
      case 95:
      case 96:
      case 99:
        return Icons.thunderstorm;
      default:
        return Icons.cloud_queue;
    }
  }

  /// Background gradient that changes with the weather / time of day.
  static List<Color> gradient(int code, {bool isDay = true}) {
    if (!isDay) {
      return const [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)];
    }
    if (code == 0 || code == 1) {
      return const [Color(0xFF2196F3), Color(0xFF64B5F6), Color(0xFFFFB74D)];
    }
    if (code >= 95) {
      return const [Color(0xFF232526), Color(0xFF414345)];
    }
    if ((code >= 51 && code <= 67) || (code >= 80 && code <= 82)) {
      return const [Color(0xFF37474F), Color(0xFF546E7A), Color(0xFF78909C)];
    }
    if ((code >= 71 && code <= 77) || code == 85 || code == 86) {
      return const [Color(0xFF90A4AE), Color(0xFFCFD8DC), Color(0xFFECEFF1)];
    }
    return const [Color(0xFF1E88E5), Color(0xFF42A5F5), Color(0xFF90CAF9)];
  }

  static String windDirection(int degrees) {
    const directions = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
    final index = ((degrees % 360) / 45).round() % 8;
    return directions[index];
  }
}
