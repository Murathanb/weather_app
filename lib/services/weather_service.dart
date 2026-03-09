import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';

class WeatherService {
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5';
  static const String _apiKey = 'a8dd06f11ed7eff1283a0386c8f0dac9'; // <-- buraya API key'ini yaz

  Future<WeatherModel> getWeatherByCity(String city) async {
    final url = Uri.parse(
        '$_baseUrl/weather?q=$city&appid=$_apiKey&units=metric&lang=tr');
    final response = await http.get(url);
    if (response.statusCode == 200) {
      return WeatherModel.fromJson(json.decode(response.body));
    } else if (response.statusCode == 404) {
      throw Exception('Şehir bulunamadı');
    } else {
      throw Exception('Hava durumu alınamadı: ${response.statusCode}');
    }
  }

  Future<WeatherModel> getWeatherByCoordinates(double lat, double lon) async {
    final url = Uri.parse(
        '$_baseUrl/weather?lat=$lat&lon=$lon&appid=$_apiKey&units=metric&lang=tr');
    final response = await http.get(url);
    if (response.statusCode == 200) {
      return WeatherModel.fromJson(json.decode(response.body));
    } else {
      throw Exception('Hava durumu alınamadı');
    }
  }

  Future<List<ForecastModel>> getForecastByCity(String city) async {
    final url = Uri.parse(
        '$_baseUrl/forecast?q=$city&appid=$_apiKey&units=metric&lang=tr');
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List<dynamic> list = data['list'];
      List<ForecastModel> forecasts = [];
      for (int i = 0; i < list.length; i += 8) {
        forecasts.add(ForecastModel.fromJson(list[i]));
        if (forecasts.length >= 5) break;
      }
      return forecasts;
    } else {
      throw Exception('Tahmin alınamadı');
    }
  }

  Future<List<ForecastModel>> getForecastByCoordinates(double lat, double lon) async {
    final url = Uri.parse(
        '$_baseUrl/forecast?lat=$lat&lon=$lon&appid=$_apiKey&units=metric&lang=tr');
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List<dynamic> list = data['list'];
      List<ForecastModel> forecasts = [];
      for (int i = 0; i < list.length; i += 8) {
        forecasts.add(ForecastModel.fromJson(list[i]));
        if (forecasts.length >= 5) break;
      }
      return forecasts;
    } else {
      throw Exception('Tahmin alınamadı');
    }
  }
}
