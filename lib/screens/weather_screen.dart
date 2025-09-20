import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final WeatherService _weatherService = WeatherService();
  final TextEditingController _searchController = TextEditingController();

  Weather? _currentWeather;
  List<Map<String, dynamic>>? _forecast;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _searchWeather('London');
  }

  Future<void> _searchWeather(String cityName) async {
    if (cityName.trim().isEmpty) {
      _showSnackBar('Please enter a city name');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final weatherData =
          await _weatherService.getWeatherByCity(cityName.trim());
      setState(() {
        _currentWeather = Weather.fromJson(weatherData);
        _isLoading = false;
      });

      await _loadForecast(cityName.trim());
      _searchController.clear();
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  Future<void> _loadForecast(String cityName) async {
    try {
      final forecastData = await _weatherService.get5DayForecast(cityName);
      setState(() {
        _forecast = forecastData;
      });
    } catch (e) {
      print('Failed to load forecast: $e');
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.blue.shade600,
      ),
    );
  }

  void _showPopularCities() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Popular Cities',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: WeatherService.popularCities
                  .map(
                    (city) => ActionChip(
                      label: Text(city),
                      onPressed: () {
                        Navigator.pop(context);
                        _searchWeather(city);
                      },
                      backgroundColor: Colors.blue.shade50,
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isSmallScreen = screenSize.width < 400;
    final padding = isSmallScreen ? 12.0 : 16.0;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.blue.shade400,
              Colors.blue.shade800,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildSearchBar(padding),
              Expanded(
                child: _isLoading
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(color: Colors.white),
                            SizedBox(height: 16),
                            Text(
                              'Loading weather data...',
                              style:
                                  TextStyle(color: Colors.white, fontSize: 16),
                            ),
                          ],
                        ),
                      )
                    : _errorMessage != null
                        ? _buildErrorWidget()
                        : _currentWeather != null
                            ? _buildWeatherContent(screenSize, padding)
                            : _buildWelcomeWidget(),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showPopularCities,
        backgroundColor: Colors.white,
        child: Icon(Icons.location_city, color: Colors.blue.shade800),
      ),
    );
  }

  Widget _buildSearchBar(double padding) {
    return Padding(
      padding: EdgeInsets.all(padding),
      child: Container(
        constraints: const BoxConstraints(maxHeight: 56),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: 'Search for a city...',
            prefixIcon: const Icon(Icons.search, color: Colors.grey),
            suffixIcon: IconButton(
              icon: const Icon(Icons.clear, color: Colors.grey),
              onPressed: () {
                _searchController.clear();
              },
            ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 15,
            ),
          ),
          onSubmitted: _searchWeather,
          textInputAction: TextInputAction.search,
        ),
      ),
    );
  }

  Widget _buildWelcomeWidget() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.wb_sunny,
              size: 100,
              color: Colors.white.withOpacity(0.7),
            ),
            const SizedBox(height: 24),
            const Text(
              'Welcome to Weather App!',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            const Text(
              'Search for any city to get weather information',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.white, size: 64),
            const SizedBox(height: 16),
            Text(
              _errorMessage!,
              style: const TextStyle(color: Colors.white, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  _errorMessage = null;
                });
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.blue.shade800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherContent(Size screenSize, double padding) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: padding),
      child: Column(
        children: [
          _buildCurrentWeatherCard(screenSize),
          SizedBox(height: padding),
          _buildWeatherDetails(screenSize),
          SizedBox(height: padding),
          if (_forecast != null && _forecast!.isNotEmpty)
            _buildForecastSection(screenSize),
          const SizedBox(height: 100), // Space for FAB
        ],
      ),
    );
  }

  Widget _buildCurrentWeatherCard(Size screenSize) {
    final isSmallScreen = screenSize.width < 400;
    final cardPadding = isSmallScreen ? 16.0 : 24.0;
    final iconSize = isSmallScreen ? 80.0 : 100.0;
    final tempFontSize = isSmallScreen ? 36.0 : 48.0;

    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      margin: EdgeInsets.zero,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(cardPadding),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: [Colors.white, Colors.blue.shade50],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '${_currentWeather!.cityName}, ${_currentWeather!.country}',
                style: TextStyle(
                  fontSize: isSmallScreen ? 20 : 24,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                DateFormat('EEEE, MMMM d').format(_currentWeather!.dateTime),
                style: TextStyle(
                  fontSize: isSmallScreen ? 14 : 16,
                  color: Colors.grey[600],
                ),
              ),
            ),
            SizedBox(height: isSmallScreen ? 16 : 20),
            // Weather Icon and Temperature Row
            IntrinsicHeight(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Weather Icon
                  Image.network(
                    _currentWeather!.iconUrl,
                    width: iconSize,
                    height: iconSize,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(
                        Icons.wb_sunny,
                        size: iconSize,
                        color: Colors.orange,
                      );
                    },
                  ),
                  SizedBox(width: isSmallScreen ? 12 : 20),
                  // Temperature and Description
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '${_currentWeather!.temperature.round()}°C',
                            style: TextStyle(
                              fontSize: tempFontSize,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _currentWeather!.formattedDescription,
                          style: TextStyle(
                            fontSize: isSmallScreen ? 14 : 16,
                            color: Colors.grey[600],
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'H:${_currentWeather!.maxTemp.round()}° L:${_currentWeather!.minTemp.round()}°',
                          style: TextStyle(
                            fontSize: isSmallScreen ? 12 : 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherDetails(Size screenSize) {
    final isSmallScreen = screenSize.width < 400;
    final cardPadding = isSmallScreen ? 16.0 : 20.0;
    final crossAxisCount = screenSize.width < 350 ? 2 : 2; // Always 2 columns
    final childAspectRatio = isSmallScreen ? 1.8 : 2.0;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Weather Details',
              style: TextStyle(
                fontSize: isSmallScreen ? 16 : 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: cardPadding),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: crossAxisCount,
              childAspectRatio: childAspectRatio,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
                _buildDetailItem(
                  'Feels Like',
                  '${_currentWeather!.feelsLike.round()}°C',
                  Icons.thermostat,
                  Colors.orange,
                  isSmallScreen,
                ),
                _buildDetailItem(
                  'Humidity',
                  '${_currentWeather!.humidity}%',
                  Icons.water_drop,
                  Colors.blue,
                  isSmallScreen,
                ),
                _buildDetailItem(
                  'Wind Speed',
                  '${_currentWeather!.windSpeed.toStringAsFixed(1)} m/s',
                  Icons.air,
                  Colors.green,
                  isSmallScreen,
                ),
                _buildDetailItem(
                  'Pressure',
                  '${_currentWeather!.pressure} hPa',
                  Icons.compress,
                  Colors.purple,
                  isSmallScreen,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailItem(String label, String value, IconData icon,
      Color color, bool isSmallScreen) {
    return Container(
      padding: EdgeInsets.all(isSmallScreen ? 8 : 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: isSmallScreen ? 20 : 24),
          SizedBox(height: isSmallScreen ? 4 : 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: TextStyle(
                fontSize: isSmallScreen ? 10 : 12,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(height: isSmallScreen ? 2 : 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                fontSize: isSmallScreen ? 13 : 16,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForecastSection(Size screenSize) {
    final isSmallScreen = screenSize.width < 400;
    final cardPadding = isSmallScreen ? 16.0 : 20.0;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '5-Day Forecast',
              style: TextStyle(
                fontSize: isSmallScreen ? 16 : 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: cardPadding),
            SizedBox(
              height: isSmallScreen ? 120 : 140,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount:
                    _forecast!.length > 40 ? 5 : (_forecast!.length / 8).ceil(),
                itemBuilder: (context, index) {
                  final forecastIndex = index * 8;
                  if (forecastIndex >= _forecast!.length)
                    return const SizedBox();

                  final forecast = _forecast![forecastIndex];
                  final date = DateTime.fromMillisecondsSinceEpoch(
                      forecast['dt'] * 1000);
                  final temp = forecast['main']['temp'].round();
                  final icon = forecast['weather'][0]['icon'];
                  final description = forecast['weather'][0]['main'];

                  return Container(
                    width: isSmallScreen ? 80 : 90,
                    margin: const EdgeInsets.only(right: 8),
                    padding: EdgeInsets.all(isSmallScreen ? 8 : 12),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            DateFormat('EEE').format(date),
                            style: TextStyle(
                              fontSize: isSmallScreen ? 12 : 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            DateFormat('MMM d').format(date),
                            style: TextStyle(
                              fontSize: isSmallScreen ? 10 : 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ),
                        SizedBox(height: isSmallScreen ? 4 : 8),
                        Image.network(
                          'https://openweathermap.org/img/wn/$icon@2x.png',
                          width: isSmallScreen ? 32 : 40,
                          height: isSmallScreen ? 32 : 40,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(
                              Icons.wb_sunny,
                              size: isSmallScreen ? 32 : 40,
                              color: Colors.orange,
                            );
                          },
                        ),
                        SizedBox(height: isSmallScreen ? 4 : 8),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '$temp°C',
                            style: TextStyle(
                              fontSize: isSmallScreen ? 14 : 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (!isSmallScreen) ...[
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              description,
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.grey[600],
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
