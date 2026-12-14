import 'package:flutter/material.dart';

import '../models/weather.dart';
import '../theme/app_theme.dart';
import '../utils/weather_codes.dart';

/// 7-day forecast list.
class DailyList extends StatelessWidget {
  final List<DailyWeather> daily;

  const DailyList({super.key, required this.daily});

  String _dayLabel(DateTime date, int index) {
    if (index == 0) return 'Today';
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[date.weekday - 1];
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      decoration: AppTheme.glassCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '7-Day Forecast',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < daily.length; i++) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: Row(
                children: [
                  SizedBox(
                    width: 64,
                    child: Text(
                      _dayLabel(daily[i].date, i),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight:
                            i == 0 ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                  Icon(
                    WeatherCodes.icon(daily[i].weatherCode),
                    color: Colors.white,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      WeatherCodes.label(daily[i].weatherCode),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 13.5,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    '${daily[i].minTemp.round()}°',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.75),
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '${daily[i].maxTemp.round()}°',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            if (i < daily.length - 1)
              Divider(color: Colors.white.withValues(alpha: 0.25), height: 1),
          ],
        ],
      ),
    );
  }
}
