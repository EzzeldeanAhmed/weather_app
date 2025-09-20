import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  static const String _apiKey = 'cf77fc65036e5a3d31864227c2a4adc4';
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5';

  Future<Map<String, dynamic>> getWeatherByCity(String cityName) async {
    final url = '$_baseUrl/weather?q=$cityName&appid=$_apiKey&units=metric';

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else if (response.statusCode == 404) {
        throw Exception('City not found. Please check the city name.');
      } else if (response.statusCode == 401) {
        throw Exception('Invalid API key. Please check your API key.');
      } else {
        throw Exception('Failed to fetch weather data. Please try again.');
      }
    } catch (e) {
      if (e.toString().contains('City not found') ||
          e.toString().contains('Invalid API key')) {
        rethrow;
      }
      throw Exception('Network error. Please check your internet connection.');
    }
  }

  Future<List<Map<String, dynamic>>> get5DayForecast(String cityName) async {
    final url = '$_baseUrl/forecast?q=$cityName&appid=$_apiKey&units=metric';

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return List<Map<String, dynamic>>.from(data['list']);
      } else {
        throw Exception('Failed to get forecast data');
      }
    } catch (e) {
      throw Exception('Failed to fetch forecast data');
    }
  }

  // Popular cities for quick access
  static const List<String> popularCities = [
    'London',
    'New York',
    'Tokyo',
    'Paris',
    'Sydney',
    'Dubai',
    'Mumbai',
    'Cairo',
    'Moscow',
    'Berlin',
    'Toronto',
    'Singapore',
  ];
}
