import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/services/weather_service.dart';

void main() {
  test('Fetch Weather for London', () async {
    final service = WeatherService();
    print('Searching for London...');
    final data = await service.fetchWeatherByCity('London');

    print('Lat/Lon: ${data.lat}, ${data.lon}');
    print('Current Temp: ${data.current.temperature}');
    print('Daily Forecast Count: ${data.daily.length}');

    expect(data.daily.length, greaterThanOrEqualTo(7));

    for (var d in data.daily) {
      print(' - ${d.date}: ${d.max} / ${d.min} (Code: ${d.weatherCode})');
    }
  });
}
