import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../data/models/weather_model.dart';
import '../../core/logger/app_logger.dart';
import '../../core/constants/app_constants.dart';

class WeatherService {
  WeatherService._();
  static final WeatherService instance = WeatherService._();

  // openweathermap.org'dan ücretsiz API key al
  static String get _apiKey => AppConstants.openWeatherApiKey;
  static const String _baseUrl =
      'https://api.openweathermap.org/data/2.5/weather';

  Future<WeatherModel?> getWeatherByCity(String city) async {
    try {
      final url = Uri.parse('$_baseUrl?q=$city&appid=$_apiKey&lang=tr');
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        AppLogger.info('Hava durumu alındı: $city', tag: 'WEATHER');
        return WeatherModel.fromJson(json);
      } else {
        AppLogger.warning(
          'Hava durumu alınamadı: ${response.statusCode}',
          tag: 'WEATHER',
        );
        return null;
      }
    } catch (e) {
      AppLogger.error('Hava durumu hatası: $e', tag: 'WEATHER');
      return null;
    }
  }

  Future<WeatherModel?> getWeatherByCoords(double lat, double lon) async {
    try {
      final url = Uri.parse(
        '$_baseUrl?lat=$lat&lon=$lon&appid=$_apiKey&lang=tr',
      );
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        AppLogger.info('Koordinat hava durumu alındı', tag: 'WEATHER');
        return WeatherModel.fromJson(json);
      }
      return null;
    } catch (e) {
      AppLogger.error('Koordinat hava durumu hatası: $e', tag: 'WEATHER');
      return null;
    }
  }
}
