class WeatherData {
  final double temperature;
  final int humidity;
  final int rainProbability;
  final String condition;
  final DateTime observedAt;

  WeatherData({
    required this.temperature,
    required this.humidity,
    required this.rainProbability,
    required this.condition,
    required this.observedAt,
  });
}
