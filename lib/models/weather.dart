class WeatherData {
  final double lat;
  final double lon;
  final CurrentWeather current;
  final List<DailyForecast> daily;
  final List<HourlyForecast> hourly;
  final String timezone;

  WeatherData({
    required this.lat,
    required this.lon,
    required this.current,
    required this.daily,
    required this.hourly,
    required this.timezone,
  });

  factory WeatherData.fromJson(Map<String, dynamic> json) {
    final daily = <DailyForecast>[];
    final hourly = <HourlyForecast>[];

    if (json['daily'] != null) {
      final d = json['daily'];
      final times = List<String>.from(d['time'] ?? []);
      final tmin = List<double>.from(
        (d['temperature_2m_min'] ?? []).map((e) => (e + 0.0)),
      );
      final tmax = List<double>.from(
        (d['temperature_2m_max'] ?? []).map((e) => (e + 0.0)),
      );
      final codes = List<int>.from((d['weathercode'] ?? []).map((e) => e ?? 0));
      final sunrises = List<String>.from(d['sunrise'] ?? []);
      final sunsets = List<String>.from(d['sunset'] ?? []);

      for (int i = 0; i < times.length; i++) {
        daily.add(
          DailyForecast(
            date: times[i],
            min: tmin[i],
            max: tmax[i],
            weatherCode: codes[i],
            sunrise: i < sunrises.length ? sunrises[i] : '',
            sunset: i < sunsets.length ? sunsets[i] : '',
          ),
        );
      }
    }

    if (json['hourly'] != null) {
      final h = json['hourly'];
      final times = List<String>.from(h['time'] ?? []);
      final temps = List<double>.from(
        (h['temperature_2m'] ?? []).map((e) => (e + 0.0)),
      );
      final hums = List<double>.from(
        (h['relativehumidity_2m'] ?? []).map((e) => (e + 0.0)),
      );
      final winds = List<double>.from(
        (h['windspeed_10m'] ?? []).map((e) => (e + 0.0)),
      );
      final codes = List<int>.from((h['weathercode'] ?? []).map((e) => e ?? 0));
      for (int i = 0; i < times.length; i++) {
        hourly.add(
          HourlyForecast(
            time: times[i],
            temp: temps[i],
            humidity: hums[i],
            windSpeed: winds[i],
            weatherCode: codes[i],
          ),
        );
      }
    }

    return WeatherData(
      lat: (json['latitude'] ?? 0.0) + 0.0,
      lon: (json['longitude'] ?? 0.0) + 0.0,
      current: CurrentWeather.fromJson(json['current_weather'] ?? {}),
      daily: daily,
      hourly: hourly,
      timezone: json['timezone'] ?? 'UTC',
    );
  }

  Map<String, dynamic> toJson() => {
    'latitude': lat,
    'longitude': lon,
    'current_weather': current.toJson(),
    'daily': {
      'time': daily.map((d) => d.date).toList(),
      'temperature_2m_min': daily.map((d) => d.min).toList(),
      'temperature_2m_max': daily.map((d) => d.max).toList(),
      'weathercode': daily.map((d) => d.weatherCode).toList(),
    },
    'hourly': {
      'time': hourly.map((h) => h.time).toList(),
      'temperature_2m': hourly.map((h) => h.temp).toList(),
      'relativehumidity_2m': hourly.map((h) => h.humidity).toList(),
      'windspeed_10m': hourly.map((h) => h.windSpeed).toList(),
      'weathercode': hourly.map((h) => h.weatherCode).toList(),
    },
    'timezone': timezone,
  };
}

class CurrentWeather {
  final double temperature;
  final double windspeed;
  final int weathercode;
  final String time;

  CurrentWeather({
    required this.temperature,
    required this.windspeed,
    required this.weathercode,
    required this.time,
  });

  factory CurrentWeather.fromJson(Map<String, dynamic> json) => CurrentWeather(
    temperature: (json['temperature'] ?? 0.0) + 0.0,
    windspeed: (json['windspeed'] ?? 0.0) + 0.0,
    weathercode: (json['weathercode'] ?? 0) as int,
    time: json['time'] ?? '',
  );

  Map<String, dynamic> toJson() => {
    'temperature': temperature,
    'windspeed': windspeed,
    'weathercode': weathercode,
    'time': time,
  };
}

class DailyForecast {
  final String date;
  final double min;
  final double max;
  final int weatherCode;
  final String sunrise;
  final String sunset;

  DailyForecast({
    required this.date,
    required this.min,
    required this.max,
    required this.weatherCode,
    this.sunrise = '',
    this.sunset = '',
  });
}

class HourlyForecast {
  final String time;
  final double temp;
  final double humidity;
  final double windSpeed;
  final int weatherCode;

  HourlyForecast({
    required this.time,
    required this.temp,
    required this.humidity,
    required this.windSpeed,
    required this.weatherCode,
  });
}
