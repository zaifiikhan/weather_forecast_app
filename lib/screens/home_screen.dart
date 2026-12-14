import 'package:flutter/material.dart';

import '../models/weather.dart';
import '../services/recent_cities_service.dart';
import '../services/weather_service.dart';
import '../utils/weather_codes.dart';
import '../widgets/daily_list.dart';
import '../widgets/hourly_strip.dart';
import '../widgets/stat_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  final _weatherService = WeatherService();
  final _recentService = RecentCitiesService();

  WeatherData? _weather;
  List<String> _recentCities = [];
  bool _isLoading = true;
  String? _errorMessage;
  String _lastSearchedCity = 'Islamabad';

  @override
  void initState() {
    super.initState();
    _loadRecentCities();
    _search('Islamabad'); // default city on app start
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadRecentCities() async {
    final cities = await _recentService.load();
    if (mounted) setState(() => _recentCities = cities);
  }

  Future<void> _search(String city) async {
    final query = city.trim();
    if (query.isEmpty) {
      setState(() => _errorMessage = 'Please enter a city name.');
      return;
    }
    _lastSearchedCity = query;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final data = await _weatherService.fetchWeather(query);
      final recent = await _recentService.add(data.city.name);
      if (!mounted) return;
      setState(() {
        _weather = data;
        _recentCities = recent;
        _isLoading = false;
      });
    } on CityNotFoundException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    } on WeatherException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Something went wrong. Please try again.';
        _isLoading = false;
      });
    }
  }

  List<Color> get _backgroundColors {
    final w = _weather;
    if (w == null) {
      return const [Color(0xFF1E88E5), Color(0xFF42A5F5), Color(0xFF90CAF9)];
    }
    return WeatherCodes.gradient(w.weatherCode, isDay: w.isDay);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 700),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: _backgroundColors,
          ),
        ),
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: () => _search(_lastSearchedCity),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              children: [
                _buildHeader(),
                const SizedBox(height: 20),
                _buildSearchBar(),
                if (_recentCities.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  _buildRecentCities(),
                ],
                const SizedBox(height: 24),
                if (_isLoading)
                  _buildLoading()
                else if (_errorMessage != null)
                  _buildError()
                else if (_weather != null)
                  _buildWeather(_weather!),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return const Row(
      children: [
        Icon(Icons.cloud, color: Colors.white, size: 30),
        SizedBox(width: 10),
        Text(
          'Weather Forecast',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const SizedBox(width: 18),
          const Icon(Icons.search, color: Colors.grey),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                hintText: 'Search city... e.g. Lahore',
                border: InputBorder.none,
              ),
              onSubmitted: _search,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(5),
            child: ElevatedButton(
              onPressed: () => _search(_searchController.text),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E88E5),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              child: const Text('Search'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentCities() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.history,
                color: Colors.white.withValues(alpha: 0.9), size: 16),
            const SizedBox(width: 6),
            Text(
              'Recent searches',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.9),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () async {
                await _recentService.clear();
                if (mounted) setState(() => _recentCities = []);
              },
              child: Text(
                'Clear',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: 13,
                  decoration: TextDecoration.underline,
                  decorationColor: Colors.white.withValues(alpha: 0.9),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final city in _recentCities)
              ActionChip(
                avatar: const Icon(Icons.location_on,
                    size: 16, color: Color(0xFF1E88E5)),
                label: Text(city),
                backgroundColor: Colors.white.withValues(alpha: 0.9),
                onPressed: () {
                  _searchController.text = city;
                  _search(city);
                },
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildLoading() {
    return const Padding(
      padding: EdgeInsets.only(top: 90),
      child: Column(
        children: [
          CircularProgressIndicator(color: Colors.white),
          SizedBox(height: 18),
          Text(
            'Fetching weather...',
            style: TextStyle(color: Colors.white, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Container(
      margin: const EdgeInsets.only(top: 40),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
      ),
      child: Column(
        children: [
          const Icon(Icons.error_outline, color: Colors.white, size: 52),
          const SizedBox(height: 14),
          Text(
            _errorMessage!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: () => _search(_lastSearchedCity),
            icon: const Icon(Icons.refresh),
            label: const Text('Try Again'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF1E88E5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeather(WeatherData w) {
    return Column(
      children: [
        // City + country
        Text(
          w.city.displayName,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 30,
            fontWeight: FontWeight.bold,
          ),
        ),
        if (w.city.country.isNotEmpty)
          Text(
            w.city.country,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 16,
            ),
          ),
        const SizedBox(height: 10),

        // Weather icon + temperature + condition
        Icon(
          WeatherCodes.icon(w.weatherCode, isDay: w.isDay),
          color: Colors.white,
          size: 92,
        ),
        Text(
          '${w.temperature.round()}°C',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 76,
            fontWeight: FontWeight.w300,
            height: 1.1,
          ),
        ),
        Text(
          WeatherCodes.label(w.weatherCode),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Feels like ${w.feelsLike.round()}°C',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.9),
            fontSize: 15,
          ),
        ),
        const SizedBox(height: 26),

        // Stats grid: humidity, wind, feels like, pressure
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          childAspectRatio: 1.30,
          children: [
            StatCard(
              icon: Icons.water_drop,
              label: 'Humidity',
              value: '${w.humidity}%',
            ),
            StatCard(
              icon: Icons.air,
              label:
                  'Wind (${WeatherCodes.windDirection(w.windDirection)})',
              value: '${w.windSpeed.round()} km/h',
            ),
            StatCard(
              icon: Icons.thermostat,
              label: 'Feels Like',
              value: '${w.feelsLike.round()}°C',
            ),
            StatCard(
              icon: Icons.speed,
              label: 'Pressure',
              value: '${w.pressure.round()} hPa',
            ),
          ],
        ),
        const SizedBox(height: 18),

        HourlyStrip(hourly: w.hourly),
        const SizedBox(height: 18),
        DailyList(daily: w.daily),
        const SizedBox(height: 18),
        Text(
          'Data: Open-Meteo API • Pull down to refresh',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.8),
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
