import 'package:flutter/material.dart';
import 'weather_service.dart';
import 'weather_model.dart';
import 'package:intl/intl.dart';

void main() {
  runApp(const WeatherPage());
}

class WeatherPage extends StatelessWidget {
  const WeatherPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue, fontFamily: 'Roboto'),
      home: const WeatherScreen(),
    );
  }
}

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final WeatherService weatherService = WeatherService();
  final TextEditingController controller = TextEditingController();
  Future<Weather>? weatherFuture;
  String selectedCity = 'Manila';

  // Popular Philippine cities for quick access
  final List<String> popularCities = [
    'Manila',
    'Quezon City',
    'Cebu City',
    'Davao City',
    'Makati',
    'Baguio',
    'Tarlac',
    'Pasig',
  ];

  @override
  void initState() {
    super.initState();
    // Load Manila weather by default
    controller.text = selectedCity;
    fetchWeather();
  }

  void fetchWeather() {
    if (controller.text.isNotEmpty) {
      setState(() {
        selectedCity = controller.text;
        weatherFuture = weatherService.fetchWeather(controller.text);
      });
    }
  }

  void selectCity(String city) {
    controller.text = city;
    fetchWeather();
  }

  String getWeatherBackground(String? description) {
    if (description == null) return 'clear';
    description = description.toLowerCase();
    if (description.contains('rain')) return 'rain';
    if (description.contains('cloud')) return 'cloudy';
    if (description.contains('clear')) return 'clear';
    if (description.contains('snow')) return 'snow';
    return 'clear';
  }

  Color getBackgroundColor(String weatherType) {
    // Always return blue gradient regardless of weather
    return const Color(0xFF2196F3); // Blue color
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<Weather>(
        future: weatherFuture,
        builder: (context, snapshot) {
          return Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF1976D2), // Darker blue
                  Color(0xFF2196F3), // Medium blue
                  Color(0xFF64B5F6), // Lighter blue
                ],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  // Header with city selector
                  _buildHeader(),

                  // Main weather display
                  Expanded(
                    child: snapshot.connectionState == ConnectionState.waiting
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: Colors.white,
                            ),
                          )
                        : snapshot.hasError
                        ? _buildError()
                        : snapshot.hasData
                        ? _buildWeatherContent(snapshot.data!)
                        : _buildInitialState(),
                  ),

                  // Popular cities section
                  _buildPopularCities(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.location_on, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Text(
                selectedCity,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.search, color: Colors.white),
                onPressed: () => _showCitySearchDialog(),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            DateFormat('EEEE, MMM d').format(DateTime.now()),
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildWeatherContent(Weather weather) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // Main temperature display
            Container(
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(38),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: Colors.white.withAlpha(51), width: 1),
              ),
              child: Column(
                children: [
                  Image.network(
                    'https://openweathermap.org/img/wn/${weather.icon}@4x.png',
                    width: 120,
                    height: 120,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${weather.temperature.round()}°C',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 64,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    weather.description.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // Weather details grid
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(38),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withAlpha(51), width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Today',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildWeatherDetail(
                        Icons.thermostat,
                        'Feels Like',
                        '${weather.feelsLike.round()}°C',
                      ),
                      _buildWeatherDetail(
                        Icons.water_drop,
                        'Humidity',
                        '${weather.humidity}%',
                      ),
                      _buildWeatherDetail(
                        Icons.air,
                        'Wind',
                        '${weather.windSpeed.toStringAsFixed(1)} m/s',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherDetail(IconData icon, String label, String value) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withAlpha(51),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(icon, color: Colors.white, size: 30),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildPopularCities() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(25),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Philippine Cities',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 15),
          SizedBox(
            height: 45,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: popularCities.length,
              itemBuilder: (context, index) {
                final city = popularCities[index];
                final isSelected = city == selectedCity;
                return Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: ElevatedButton(
                    onPressed: () => selectCity(city),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isSelected
                          ? Colors.white
                          : Colors.white.withAlpha(51),
                      foregroundColor: isSelected
                          ? const Color(0xFF47B5FF)
                          : Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                    ),
                    child: Text(
                      city,
                      style: TextStyle(
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 80,
            color: Colors.white.withAlpha(178),
          ),
          const SizedBox(height: 20),
          const Text(
            'City not found',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Please try another city',
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildInitialState() {
    return const Center(
      child: Text(
        'Search for a city',
        style: TextStyle(color: Colors.white, fontSize: 20),
      ),
    );
  }

  void _showCitySearchDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Search City'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Enter city name',
            prefixIcon: Icon(Icons.search),
            border: OutlineInputBorder(),
          ),
          onSubmitted: (value) {
            Navigator.pop(context);
            fetchWeather();
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              fetchWeather();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF47B5FF),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Search'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}
