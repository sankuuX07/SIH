import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:crop_guard_ai/models/weather_data.dart';
import 'package:crop_guard_ai/models/farmer_profile.dart';

abstract class WeatherService {
  Future<WeatherData?> getWeather(FarmerProfile? profile);
}

class OpenMeteoWeatherService implements WeatherService {
  // Simple mapping for prototype purposes. Fallback is New Delhi.
  final Map<String, Map<String, double>> _locationMap = {
    'maharashtra': {'lat': 19.7515, 'lon': 75.7139},
    'gujarat': {'lat': 22.2587, 'lon': 71.1924},
    'karnataka': {'lat': 15.3173, 'lon': 75.7139},
    'punjab': {'lat': 31.1471, 'lon': 75.3412},
    'haryana': {'lat': 29.0588, 'lon': 76.0856},
  };

  @override
  Future<WeatherData?> getWeather(FarmerProfile? profile) async {
    try {
      double lat = 28.6139; // Default New Delhi
      double lon = 77.2090;

      if (profile != null && profile.state.isNotEmpty) {
        final stateKey = profile.state.toLowerCase();
        if (_locationMap.containsKey(stateKey)) {
          lat = _locationMap[stateKey]!['lat']!;
          lon = _locationMap[stateKey]!['lon']!;
        }
      }

      final url = Uri.parse(
        'https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lon&current=temperature_2m,relative_humidity_2m,precipitation_probability&timezone=auto'
      );

      final response = await http.get(url).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final current = data['current'];

        return WeatherData(
          temperature: (current['temperature_2m'] as num).toDouble(),
          humidity: (current['relative_humidity_2m'] as num).toInt(),
          rainProbability: (current['precipitation_probability'] as num?)?.toInt() ?? 0,
          condition: 'Clear', // Static for prototype
          observedAt: DateTime.now(),
        );
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }
}
