import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:home_widget/home_widget.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';

enum WeatherStatus { initial, loading, loaded, error }

class WeatherProvider extends ChangeNotifier {
  final WeatherService _service = WeatherService();

  WeatherStatus _status = WeatherStatus.initial;
  WeatherModel? _currentWeather;
  List<ForecastModel> _forecast = [];
  String _errorMessage = '';
  String _lastCity = '';
  List<String> _searchHistory = [];

  WeatherStatus get status => _status;
  WeatherModel? get currentWeather => _currentWeather;
  List<ForecastModel> get forecast => _forecast;
  String get errorMessage => _errorMessage;
  String get lastCity => _lastCity;
  List<String> get searchHistory => _searchHistory;

  WeatherProvider() {
    _loadSearchHistory();
  }

  Future<void> fetchWeatherByLocation() async {
    _status = WeatherStatus.loading;
    notifyListeners();
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) throw Exception('Konum servisi kapalı');

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Konum izni reddedildi');
        }
      }
      if (permission == LocationPermission.deniedForever) {
        throw Exception('Konum izni kalıcı olarak reddedildi');
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      );

      _currentWeather = await _service.getWeatherByCoordinates(
          position.latitude, position.longitude);
      _forecast = await _service.getForecastByCoordinates(
          position.latitude, position.longitude);
      _lastCity = _currentWeather!.cityName;
      _status = WeatherStatus.loaded;
      await _updateWidget(_currentWeather!);
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _status = WeatherStatus.error;
    }
    notifyListeners();
  }

  Future<void> fetchWeatherByCity(String city) async {
    if (city.trim().isEmpty) return;
    _status = WeatherStatus.loading;
    notifyListeners();
    try {
      _currentWeather = await _service.getWeatherByCity(city);
      _forecast = await _service.getForecastByCity(city);
      _lastCity = city;
      _addToHistory(city);
      _status = WeatherStatus.loaded;
      await _updateWidget(_currentWeather!);
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _status = WeatherStatus.error;
    }
    notifyListeners();
  }

  Future<void> _updateWidget(WeatherModel weather) async {
    await HomeWidget.setAppGroupId('group.com.murathanbayar.weatherapp');
    await HomeWidget.saveWidgetData('city', weather.cityName);
    await HomeWidget.saveWidgetData('temperature', '${weather.temperature.round()}°C');
    await HomeWidget.saveWidgetData('description', weather.description);
    await HomeWidget.saveWidgetData('humidity', '%${weather.humidity}');
    await HomeWidget.saveWidgetData('wind', '${weather.windSpeed.round()} m/s');
    await HomeWidget.saveWidgetData('feels_like', '${weather.feelsLike.round()}°C');
    await HomeWidget.saveWidgetData('emoji', _getEmoji(weather.main));
    await HomeWidget.saveWidgetData('weather_main', weather.main.toLowerCase());
    await HomeWidget.saveWidgetData('weather_main', weather.main.toLowerCase());
    await HomeWidget.updateWidget(
      iOSName: 'WeatherWidget',
      androidName: 'WeatherWidget',
    );
  }

  String _getEmoji(String main) {
    switch (main.toLowerCase()) {
      case 'clear': return '☀️';
      case 'clouds': return '☁️';
      case 'rain': return '🌧️';
      case 'drizzle': return '🌦️';
      case 'thunderstorm': return '⛈️';
      case 'snow': return '❄️';
      case 'mist':
      case 'fog':
      case 'haze': return '🌫️';
      default: return '🌤️';
    }
  }

  void _addToHistory(String city) async {
    _searchHistory.remove(city);
    _searchHistory.insert(0, city);
    if (_searchHistory.length > 5) {
      _searchHistory = _searchHistory.take(5).toList();
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('search_history', _searchHistory);
    notifyListeners();
  }

  void _loadSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    _searchHistory = prefs.getStringList('search_history') ?? [];
    notifyListeners();
  }

  void clearError() {
    _errorMessage = '';
    _status = WeatherStatus.initial;
    notifyListeners();
  }
}