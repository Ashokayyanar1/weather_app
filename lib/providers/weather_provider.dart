import 'package:flutter/material.dart';
import '../models/weather.dart';
import '../services/weather_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class WeatherProvider extends ChangeNotifier {
  final WeatherService _service = WeatherService();
  WeatherData? weather;
  bool loading = false;
  String? lastCity;

  Future<void> loadByLocation(double lat, double lon) async {
    loading = true;
    notifyListeners();
    try {
      weather = await _service.fetchWeatherByCoords(lat, lon);
      await _cacheWeather();
    } catch (e) {
      // ignore - keep old data if present
    }
    loading = false;
    notifyListeners();
  }

  Future<void> loadByCity(String city) async {
    loading = true;
    notifyListeners();
    try {
      weather = await _service.fetchWeatherByCity(city);
      lastCity = city;
      await _cacheWeather();
    } catch (e) {
      rethrow;
    }
    loading = false;
    notifyListeners();
  }

  Future<void> loadFromCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('cached_weather');
      if (raw != null) {
        final map = json.decode(raw);
        weather = WeatherData.fromJson(map);
        notifyListeners();
      }
    } catch (e) {
      // invalid cache, ignore
    }
  }

  Future<void> _cacheWeather() async {
    if (weather == null) return;
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('cached_weather', json.encode(weather!.toJson()));
    if (lastCity != null) prefs.setString('last_city', lastCity!);
  }
}
