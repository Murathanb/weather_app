import 'package:flutter/material.dart';

class WeatherHelper {
  static List<Color> getGradient(String main) {
    switch (main.toLowerCase()) {
      case 'clear':
        return [const Color(0xFF1E90FF), const Color(0xFF87CEEB)];
      case 'clouds':
        return [const Color(0xFF4A5568), const Color(0xFF718096)];
      case 'rain':
      case 'drizzle':
        return [const Color(0xFF2C3E50), const Color(0xFF3498DB)];
      case 'thunderstorm':
        return [const Color(0xFF1a1a2e), const Color(0xFF16213e)];
      case 'snow':
        return [const Color(0xFFB0C4DE), const Color(0xFFE0E8F0)];
      case 'mist':
      case 'fog':
      case 'haze':
        return [const Color(0xFF6B7280), const Color(0xFF9CA3AF)];
      default:
        return [const Color(0xFF1E90FF), const Color(0xFF87CEEB)];
    }
  }

  static String getEmoji(String main) {
    switch (main.toLowerCase()) {
      case 'clear':   return '☀️';
      case 'clouds':  return '☁️';
      case 'rain':    return '🌧️';
      case 'drizzle': return '🌦️';
      case 'thunderstorm': return '⛈️';
      case 'snow':    return '❄️';
      case 'mist':
      case 'fog':
      case 'haze':    return '🌫️';
      default:        return '🌤️';
    }
  }

  static String getIconUrl(String icon) {
    return 'https://openweathermap.org/img/wn/$icon@2x.png';
  }
}
