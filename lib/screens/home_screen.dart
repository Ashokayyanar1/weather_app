import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/weather_provider.dart';
import '../theme/app_theme.dart';
import '../models/weather.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _searchVisible = false;

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<WeatherProvider>(context);

    if (prov.loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final weather = prov.weather;
    if (weather == null) {
      return _buildSearchScreen(prov);
    }

    final current = weather.current;
    final now = DateTime.now();
    final dateStr = DateFormat('EEEE d MMMM').format(now);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.cyanGradient),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              // 1. Header (Settings, Title, Search)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.settings, color: Colors.white),
                        onPressed: () {},
                      ),
                      Column(
                        children: [
                          Text(
                            prov.lastCity ?? 'Weather',
                            style: AppTheme.titleStyle.copyWith(fontSize: 28),
                          ),
                          Text(dateStr, style: AppTheme.bodyStyle),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.search, color: Colors.white),
                        onPressed: () {
                          setState(() {
                            _searchVisible = !_searchVisible;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),

              if (_searchVisible)
                SliverToBoxAdapter(child: _buildSearchBar(prov)),

              // 2. Main Weather Info & Details
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 180,
                      width: 180,
                      child: Image.asset(
                        _get3DIcon(current.weathercode),
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${current.temperature.toStringAsFixed(0)}°',
                      style: AppTheme.tempStyle.copyWith(fontSize: 100),
                    ),
                    Text(
                      _getWeatherLabel(current.weathercode),
                      style: AppTheme.bodyStyle.copyWith(fontSize: 20),
                    ),
                    const SizedBox(height: 40),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 40),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildDetailItem(
                            Icons.umbrella,
                            '40%', // Mock
                            'Precipitation',
                          ),
                          _buildDetailItem(
                            Icons.air,
                            '${current.windspeed.round()} km/h',
                            'Wind',
                          ),
                          _buildDetailItem(
                            Icons.water_drop,
                            '${weather.hourly.isNotEmpty ? weather.hourly[0].humidity.round() : 0}%',
                            'Humidity',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),

              // 3. Forecast List
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 20,
                ),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _buildForecastItem(weather.daily[index], index),
                      );
                    },
                    childCount: weather.daily.length > 7
                        ? 7
                        : weather.daily.length,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar(WeatherProvider prov) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(15),
        ),
        child: TextField(
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Search city...',
            hintStyle: TextStyle(color: Colors.white60),
            border: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(horizontal: 16),
          ),
          onSubmitted: (val) {
            if (val.isNotEmpty) {
              prov.loadByCity(val);
              setState(() => _searchVisible = false);
            }
          },
        ),
      ),
    );
  }

  Widget _buildDetailItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 28),
        const SizedBox(height: 8),
        Text(
          value,
          style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold),
        ),
        Text(label, style: AppTheme.bodyStyle.copyWith(fontSize: 12)),
      ],
    );
  }

  Widget _buildForecastItem(DailyForecast day, int index) {
    final date = DateTime.parse(day.date);
    final dayName = index == 0 ? 'Today' : DateFormat('EEEE').format(date);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              dayName,
              style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          SizedBox(
            height: 40,
            width: 40,
            child: Image.asset(_get3DIcon(day.weatherCode)),
          ),
          Row(
            children: [
              Text(
                '+${day.max.round()}°',
                style: AppTheme.titleStyle.copyWith(fontSize: 18),
              ),
              const SizedBox(width: 16),
              Text(
                '+${day.min.round()}°',
                style: AppTheme.bodyStyle.copyWith(
                  fontSize: 18,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchScreen(WeatherProvider prov) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.cyanGradient),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: TextField(
              onSubmitted: (val) => prov.loadByCity(val),
              style: const TextStyle(color: Colors.black87),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                hintText: 'Enter city name',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _get3DIcon(int code) {
    if (code == 0) return 'assets/3d_sun.png';
    if (code <= 3) return 'assets/3d_sun.png';
    if (code > 80) return 'assets/3d_lightning.png';
    return 'assets/3d_rain.png';
  }

  String _getWeatherLabel(int code) {
    if (code == 0) return 'Sunny';
    if (code <= 3) return 'Cloudy';
    if (code <= 48) return 'Fog';
    if (code <= 67) return 'Rainy';
    if (code <= 82) return 'Showers';
    if (code <= 99) return 'Storm';
    return 'Clear';
  }
}
