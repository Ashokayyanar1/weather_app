import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather.dart';

class WeatherService {
  // Using Open-Meteo (no API key required)
  static const String _base = 'https://api.open-meteo.com/v1/forecast';

  Future<WeatherData> fetchWeatherByCoords(double lat, double lon) async {
    final url = Uri.parse(
      '$_base?latitude=$lat&longitude=$lon&current_weather=true&hourly=temperature_2m,relativehumidity_2m,windspeed_10m,weathercode&daily=temperature_2m_max,temperature_2m_min,weathercode,sunrise,sunset&timezone=auto&forecast_days=7',
    );
    final res = await http.get(url);
    if (res.statusCode != 200) throw Exception('Failed weather');
    final map = json.decode(res.body) as Map<String, dynamic>;
    map['latitude'] = lat;
    map['longitude'] = lon;
    return WeatherData.fromJson(map);
  }

  // Simple geocoding using Nominatim (OpenStreetMap). Free but rate-limited.
  Future<WeatherData> fetchWeatherByCity(String city) async {
    final geoUrl = Uri.parse(
      'https://nominatim.openstreetmap.org/search?format=json&q=${Uri.encodeComponent(city)}&limit=1',
    );
    final gres = await http.get(
      geoUrl,
      headers: {'User-Agent': 'flutter-weather-app/1.0'},
    );
    if (gres.statusCode != 200) throw Exception('Geocoding failed');
    final list = json.decode(gres.body) as List<dynamic>;
    if (list.isEmpty) throw Exception('City not found');
    final lat = double.parse(list[0]['lat']);
    final lon = double.parse(list[0]['lon']);
    return fetchWeatherByCoords(lat, lon);
  }
}
