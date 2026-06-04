class WeatherModel {
  final String cityName;
  final double temperature;
  final String description;
  final String icon;
  final int humidity;
  final double windSpeed;

  const WeatherModel({
    required this.cityName,
    required this.temperature,
    required this.description,
    required this.icon,
    required this.humidity,
    required this.windSpeed,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) => WeatherModel(
    cityName: json['name'] ?? '',
    temperature: (json['main']['temp'] - 273.15),
    description: json['weather'][0]['description'] ?? '',
    icon: json['weather'][0]['icon'] ?? '01d',
    humidity: json['main']['humidity'] ?? 0,
    windSpeed: (json['wind']['speed'] ?? 0).toDouble(),
  );

  String get iconUrl => 'https://openweathermap.org/img/wn/$icon@2x.png';

  String get temperatureText => '${temperature.toStringAsFixed(0)}°C';
}
