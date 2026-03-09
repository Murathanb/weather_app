<div align="center">

# ⛈️ Weather App

**A beautiful, real-time Flutter weather application**

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=flat-square&logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?style=flat-square&logo=dart)
![iOS](https://img.shields.io/badge/iOS-14.0+-black?style=flat-square&logo=apple)
![API](https://img.shields.io/badge/OpenWeatherMap-API-orange?style=flat-square)

<br/>

<img src="screenshot_home_istanbul.png" width="22%"> <img src="screenshot_home_sanfrancisco.png" width="22%"> <img src="screenshot_search.png" width="22%"> <img src="screenshot_widgets.png" width="22%">

</div>

---

## ✨ Features

### 🌤️ Real-Time Weather
- Live weather data powered by the OpenWeatherMap API
- Temperature, feels-like, min/max values
- Humidity, wind speed, and detailed conditions
- Dynamic background gradient that adapts to weather (sunny, cloudy, rainy, snow, fog...)

### 📍 Location Support
- Automatic location detection via GPS
- Manual city search
- Quick access to popular cities like Istanbul, London, New York

### 📅 5-Day Forecast
- Daily weather summary with emoji indicators
- Min/max temperature ranges for each day

### 🔲 Home Screen Widgets
- **Small Widget:** City, emoji, temperature, humidity and wind
- **Medium Widget:** Detailed stats on the left, feels-like / humidity / wind on the right
- Dynamic gradient color based on current weather condition
- Auto-refresh every 30 minutes

### 🔍 Search & History
- Instant city search by name
- Search history saved locally with `shared_preferences`

---

## 🛠️ Tech Stack

| Package | Purpose |
|---------|---------|
| `provider` | State management |
| `http` | REST API requests |
| `geolocator` | GPS location service |
| `geocoding` | Coordinates → city name |
| `shared_preferences` | Local data persistence |
| `home_widget` | iOS/Android widget bridge |
| `flutter_spinkit` | Loading animations |
| `intl` | Date & time formatting |

---

## 🚀 Getting Started

### Prerequisites
- Flutter 3.x
- Dart 3.x
- iOS 14.0+ / Android 5.0+
- OpenWeatherMap API Key ([Get one free](https://openweathermap.org/api))

### Installation

```bash
# Clone the repository
git clone https://github.com/yourusername/weather_app.git
cd weather_app

# Install dependencies
flutter pub get

# Add your API key
# Open lib/services/weather_service.dart and set:
# static const String apiKey = 'YOUR_API_KEY';

# Run the app
flutter run
```

### iOS Widget Setup

1. Open the project in Xcode
2. Add a new Widget Extension target named `WeatherWidgetExtension`
3. Configure App Group ID: `group.com.yourbundleid.weatherapp`
4. Add `WeatherWidget.swift` to the widget extension target

---

## 📁 Project Structure

```
lib/
├── main.dart
├── models/
│   └── weather_model.dart        # WeatherModel, ForecastModel
├── services/
│   └── weather_service.dart      # OpenWeatherMap API integration
├── providers/
│   └── weather_provider.dart     # State management + widget updates
├── screens/
│   ├── home_screen.dart          # Main screen
│   └── search_screen.dart        # City search screen
├── widgets/
│   ├── forecast_card.dart        # 5-day forecast card
│   └── weather_detail_tile.dart  # Detail info tile
└── utils/
    └── weather_helper.dart       # Helper functions

ios/
└── WeatherWidget/
    ├── WeatherWidget.swift        # SwiftUI widget design
    └── WeatherWidgetBundle.swift
```

---

## 🎨 Screenshots

| Home (Sunny) | Home (Cloudy) | City Search | Widgets |
|:---:|:---:|:---:|:---:|
| Istanbul, clear sky | San Francisco, overcast | Popular cities | Small & Medium |

---

## 📄 License

MIT License — free to use however you like.

---

<div align="center">
  Built with ❤️ using Flutter
</div>