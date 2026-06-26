class WeatherModel {
  final double temperature;
  final double windSpeed;
  final double tempMin;
  final double tempMax;
  final double humidity;
  final DateTime time;

  WeatherModel({
    required this.temperature,
    required this.windSpeed,
    required this.tempMin,
    required this.tempMax,
    required this.humidity,
    required this.time,
  });

  factory WeatherModel.empty() => WeatherModel(
        temperature: 0,
        windSpeed: 0,
        tempMin: 0,
        tempMax: 0,
        humidity: 0,
        time: DateTime.now(),
      );
}
