import 'package:flutter/material.dart';
import 'package:crop_guard_ai/models/weather_data.dart';
import 'package:crop_guard_ai/theme/app_theme.dart';

class WeatherScreen extends StatelessWidget {
  final WeatherData? weatherData;

  const WeatherScreen({super.key, this.weatherData});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Today's Weather"),
      ),
      body: weatherData == null 
        ? const Center(child: Text('Weather data not available.'))
        : Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Current Conditions',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _weatherItem(Icons.thermostat, '${weatherData!.temperature}°C', 'Temperature'),
                        _weatherItem(Icons.water_drop, '${weatherData!.humidity}%', 'Humidity'),
                        _weatherItem(Icons.umbrella, '${weatherData!.rainProbability}%', 'Rain Prob.'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                Text(
                  'Crop Risk Context',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.blue.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.blue.shade800),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          'High humidity and rainfall conditions can increase the risk of some crop diseases.',
                          style: TextStyle(color: Colors.blue.shade900, fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
    );
  }

  Widget _weatherItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: AppTheme.darkNavy, size: 32),
        const SizedBox(height: 12),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 14, color: Colors.grey)),
      ],
    );
  }
}
