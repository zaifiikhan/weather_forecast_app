import 'package:shared_preferences/shared_preferences.dart';

/// Bonus feature: saves recently searched cities on the device
/// using Shared Preferences (local storage).
class RecentCitiesService {
  static const _key = 'recent_cities';
  static const _maxCities = 6;

  Future<List<String>> load() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_key) ?? [];
  }

  /// Adds [city] to the front of the list (no duplicates, max 6 kept)
  /// and returns the updated list.
  Future<List<String>> add(String city) async {
    final prefs = await SharedPreferences.getInstance();
    final cities = prefs.getStringList(_key) ?? [];
    cities.removeWhere((c) => c.toLowerCase() == city.toLowerCase());
    cities.insert(0, city);
    final trimmed = cities.take(_maxCities).toList();
    await prefs.setStringList(_key, trimmed);
    return trimmed;
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
