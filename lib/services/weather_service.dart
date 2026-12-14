import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/weather.dart';

/// Thrown when the searched city does not exist.
class CityNotFoundException implements Exception {
  final String city;
  const CityNotFoundException(this.city);

  @override
  String toString() =>
      'City "$city" not found. Please check the spelling and try again.';
}

/// Thrown for network / server problems.
class WeatherException implements Exception {
  final String message;
  const WeatherException(this.message);

  @override
  String toString() => message;
}

/// Talks to the free Open-Meteo APIs (no API key required):
/// 1. Geocoding API  -> city name to latitude/longitude
/// 2. Forecast API   -> current weather + hourly + 7-day forecast
class WeatherService {
  static const _geocodingHost = 'geocoding-api.open-meteo.com';
  static const _forecastHost = 'api.open-meteo.com';
  static const _timeout = Duration(seconds: 15);

  Future<WeatherData> fetchWeather(String cityName) async {
    final city = await _searchCity(cityName.trim());
    final uri = Uri.https(_forecastHost, '/v1/forecast', {
      'latitude': city.latitude.toString(),
      'longitude': city.longitude.toString(),
      'current': 'temperature_2m,relative_humidity_2m,apparent_temperature,'
          'is_day,weather_code,wind_speed_10m,wind_direction_10m,pressure_msl',
      'hourly': 'temperature_2m,weather_code',
      'daily': 'weather_code,temperature_2m_max,temperature_2m_min',
      'timezone': 'auto',
      'forecast_days': '7',
    });

    final json = await _getJson(uri);
    try {
      return WeatherData.fromJson(city, json);
    } catch (_) {
      throw const WeatherException(
          'Could not read the weather data. Please try again.');
    }
  }

  Future<CityResult> _searchCity(String name) async {
    if (name.isEmpty) {
      throw const WeatherException('Please enter a city name.');
    }
    final uri = Uri.https(_geocodingHost, '/v1/search', {
      'name': name,
      'count': '1',
      'language': 'en',
      'format': 'json',
    });

    final json = await _getJson(uri);
    final results = json['results'] as List?;
    if (results == null || results.isEmpty) {
      throw CityNotFoundException(name);
    }
    return CityResult.fromJson(results.first as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> _getJson(Uri uri) async {
    final http.Response response;
    try {
      response = await http.get(uri).timeout(_timeout);
    } on SocketException {
      throw const WeatherException(
          'No internet connection. Please check your network and try again.');
    } on TimeoutException {
      throw const WeatherException(
          'The request timed out. Please try again.');
    } on http.ClientException {
      throw const WeatherException(
          'Network error. Please check your connection and try again.');
    }

    if (response.statusCode != 200) {
      throw WeatherException(
          'Weather service error (${response.statusCode}). Please try again later.');
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}
