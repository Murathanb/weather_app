import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import '../providers/weather_provider.dart';
import '../models/weather_model.dart';
import '../utils/weather_helper.dart';
import '../widgets/forecast_card.dart';
import '../widgets/weather_detail_tile.dart';
import 'search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WeatherProvider>().fetchWeatherByLocation();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WeatherProvider>();
    final gradient = provider.currentWeather != null
        ? WeatherHelper.getGradient(provider.currentWeather!.main)
        : [const Color(0xFF1E90FF), const Color(0xFF87CEEB)];

    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 500),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradient,
          ),
        ),
        child: SafeArea(child: _buildBody(provider)),
      ),
    );
  }

  Widget _buildBody(WeatherProvider provider) {
    switch (provider.status) {
      case WeatherStatus.loading:
        return _buildLoading();
      case WeatherStatus.error:
        return _buildError(provider);
      case WeatherStatus.loaded:
        return _buildContent(provider);
      default:
        return _buildLoading();
    }
  }

  Widget _buildLoading() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SpinKitDoubleBounce(color: Colors.white, size: 60),
          SizedBox(height: 20),
          Text('Hava durumu yükleniyor...', style: TextStyle(color: Colors.white70, fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildError(WeatherProvider provider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('😕', style: TextStyle(fontSize: 64)),
            const SizedBox(height: 16),
            Text(
              provider.errorMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.5),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: () => provider.fetchWeatherByLocation(),
                  icon: const Icon(Icons.my_location),
                  label: const Text('Konum'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white.withOpacity(0.2),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: _openSearch,
                  icon: const Icon(Icons.search),
                  label: const Text('Ara'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white.withOpacity(0.2),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(WeatherProvider provider) {
    final weather = provider.currentWeather!;
    final forecast = provider.forecast;

    return RefreshIndicator(
      onRefresh: () => provider.fetchWeatherByCity(provider.lastCity),
      color: Colors.white,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTopBar(),
            const SizedBox(height: 32),
            _buildCityInfo(weather),
            const SizedBox(height: 32),
            _buildMainTemp(weather),
            const SizedBox(height: 40),
            if (forecast.isNotEmpty) ...[
              const Text('5 Günlük Tahmin',
                  style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 0.5)),
              const SizedBox(height: 12),
              SizedBox(
                height: 130,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: forecast.length,
                  itemBuilder: (_, i) => ForecastCard(forecast: forecast[i]),
                ),
              ),
              const SizedBox(height: 32),
            ],
            const Text('Detaylar',
                style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 0.5)),
            const SizedBox(height: 12),
            _buildDetailsGrid(weather),
            const SizedBox(height: 32),
            _buildSunInfo(weather),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          onPressed: () => context.read<WeatherProvider>().fetchWeatherByLocation(),
          icon: const Icon(Icons.my_location, color: Colors.white),
          style: IconButton.styleFrom(backgroundColor: Colors.white.withOpacity(0.15), padding: const EdgeInsets.all(10)),
        ),
        const Text('Hava Durumu', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        IconButton(
          onPressed: _openSearch,
          icon: const Icon(Icons.search, color: Colors.white),
          style: IconButton.styleFrom(backgroundColor: Colors.white.withOpacity(0.15), padding: const EdgeInsets.all(10)),
        ),
      ],
    );
  }

  Widget _buildCityInfo(WeatherModel weather) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.location_on, color: Colors.white70, size: 18),
            const SizedBox(width: 4),
            Text('${weather.cityName}, ${weather.country}',
                style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          DateFormat('EEEE, d MMMM yyyy', 'tr_TR').format(DateTime.now()),
          style: const TextStyle(color: Colors.white70, fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildMainTemp(WeatherModel weather) {
    return Center(
      child: Column(
        children: [
          Text(WeatherHelper.getEmoji(weather.main), style: const TextStyle(fontSize: 80)),
          const SizedBox(height: 8),
          Text('${weather.temperature.round()}°C',
              style: const TextStyle(color: Colors.white, fontSize: 72, fontWeight: FontWeight.w200, height: 1)),
          const SizedBox(height: 8),
          Text(weather.description.toUpperCase(),
              style: const TextStyle(color: Colors.white70, fontSize: 14, letterSpacing: 2, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text(
            'Hissedilen: ${weather.feelsLike.round()}°C  •  ${weather.tempMin.round()}° / ${weather.tempMax.round()}°',
            style: const TextStyle(color: Colors.white60, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsGrid(WeatherModel weather) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.6,
      children: [
        WeatherDetailTile(icon: Icons.water_drop_outlined, label: 'Nem', value: '%${weather.humidity}'),
        WeatherDetailTile(icon: Icons.air, label: 'Rüzgar', value: '${weather.windSpeed.round()} m/s'),
        WeatherDetailTile(icon: Icons.compress, label: 'Basınç', value: '${weather.pressure} hPa'),
        WeatherDetailTile(
            icon: Icons.visibility_outlined,
            label: 'Görüş',
            value: '${(weather.visibility / 1000).toStringAsFixed(1)} km'),
      ],
    );
  }

  Widget _buildSunInfo(WeatherModel weather) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(children: [
              const Text('🌅', style: TextStyle(fontSize: 28)),
              const SizedBox(height: 6),
              const Text('Gün Doğumu', style: TextStyle(color: Colors.white60, fontSize: 12)),
              const SizedBox(height: 4),
              Text(DateFormat('HH:mm').format(weather.sunrise),
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            ]),
          ),
          Container(width: 1, height: 60, color: Colors.white.withOpacity(0.2)),
          Expanded(
            child: Column(children: [
              const Text('🌇', style: TextStyle(fontSize: 28)),
              const SizedBox(height: 6),
              const Text('Gün Batımı', style: TextStyle(color: Colors.white60, fontSize: 12)),
              const SizedBox(height: 4),
              Text(DateFormat('HH:mm').format(weather.sunset),
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            ]),
          ),
        ],
      ),
    );
  }

  void _openSearch() {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const SearchScreen(),
        transitionsBuilder: (_, anim, __, child) => FadeTransition(opacity: anim, child: child),
      ),
    );
  }
}
