import 'package:flutter/material.dart';
import '../models/weather.dart';
import '../theme/app_theme.dart';

class WeatherCard extends StatelessWidget {
  final WeatherData weather;
  const WeatherCard({required this.weather, super.key});

  @override
  Widget build(BuildContext context) {
    final cur = weather.current;

    return Card(
      color: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.glassWhite,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        padding: const EdgeInsets.all(24),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${cur.temperature.toStringAsFixed(0)}°',
                  style: AppTheme.tempStyle,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.air, color: Colors.white70, size: 20),
                    const SizedBox(width: 8),
                    Text('${cur.windspeed} m/s', style: AppTheme.bodyStyle),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.access_time,
                      color: Colors.white70,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(cur.time.split('T').last, style: AppTheme.bodyStyle),
                  ],
                ),
              ],
            ),
            Column(
              children: [
                Icon(
                  _mapCodeToIcon(cur.weathercode),
                  size: 64,
                  color: Colors.white,
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    weather.timezone,
                    style: AppTheme.bodyStyle.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _mapCodeToIcon(int code) {
    if (code == 0) return Icons.wb_sunny_rounded;
    if (code <= 3) return Icons.cloud_rounded;
    if (code <= 48) return Icons.foggy;
    if (code <= 67) return Icons.grain_rounded;
    if (code <= 82) return Icons.beach_access_rounded;
    return Icons.ac_unit_rounded;
  }
}
