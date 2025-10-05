import 'package:flutter/material.dart';
import 'package:space25_flutter/forecast_screen.dart';
import 'package:space25_flutter/maps_screen.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Space25 Weather',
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
  double? _temperatureCelsius;
  double? _temperatureMin;
  double? _temperatureMax;
  String? _weatherDescription;
  double? _humidity;
  double? _windSpeed;
  double? _precipitation;
  List<String> _recommendations = [];
  List<double> _temperatures = [];

  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchTemperature();
  }

  Future<void> _fetchTemperature() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final uri = Uri.parse(
      'https://applies-resolution-making-seven.trycloudflare.com/weather-combined/predict-specific-date',
    );

    try {
      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          "lat": -17.7833,
          "lon": -63.1833,
          "target_date": "2025-10-05",
          "location_name": "Santa Cruz",
          "user_name": "Elian",
          "user_context": "",
          "include_ai_suggestions": false,
        }),
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final Map<String, dynamic> data =
            jsonDecode(response.body) as Map<String, dynamic>;
        final Map<String, dynamic>? currentWeather =
            data['current_weather'] as Map<String, dynamic>?;
        final num? temp = currentWeather != null
            ? currentWeather['temperature'] as num?
            : null;
        final num? humidity = currentWeather != null
            ? currentWeather['humidity'] as num?
            : null;
        final num? windSpeed = currentWeather != null
            ? currentWeather['wind_speed'] as num?
            : null;
        final num? precipitation = currentWeather != null
            ? currentWeather['precipitation'] as num?
            : null;

        final Map<String, dynamic>? target_day =
            data['target_day_forecast'] as Map<String, dynamic>?;
        final num? tempMin = target_day != null
            ? target_day['temperature_min'] as num?
            : null;
        final num? tempMax = target_day != null
            ? target_day['temperature_max'] as num?
            : null;
        final String? weatherDescription = target_day != null
            ? target_day['weather_description'] as String?
            : null;
        final List<Map<String, dynamic>>? hourlyForecast =
            (target_day?['hourly_forecast'] as List?)
                ?.cast<Map<String, dynamic>>();
        final List<double> temperatures = [];
        if (hourlyForecast != null) {
          final now = DateTime.now();
          final currentHour = now.hour;

          for (var hourData in hourlyForecast) {
            final dateTime = DateTime.parse(hourData['datetime']);
            if (dateTime.hour >= currentHour) {
              temperatures.add(hourData['temperature'].toDouble());
              print(hourData['temperature'].toDouble());
            }
          }
        }

        final List<String> recommendations =
            data["personalized_messages"] != null
            ? List<String>.from(data["personalized_messages"] as List)
            : [];

        setState(() {
          _temperatureCelsius = temp?.toDouble();
          _humidity = humidity?.toDouble();
          _windSpeed = windSpeed?.toDouble();
          _precipitation = precipitation?.toDouble();
          _temperatureMin = tempMin?.toDouble();
          _temperatureMax = tempMax?.toDouble();
          _weatherDescription = weatherDescription;
          _recommendations = recommendations;
          _temperatures = temperatures;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'Error ${response.statusCode}';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error de red';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF87CEEB), // Sky blue
              Color(0xFF98D8E8), // Light blue
              Color(0xFFB0E0E6), // Powder blue
            ],
          ),
        ),
        child: SingleChildScrollView(
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  // Header
                  const Text(
                    'Santa Cruz De La Sierra',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    height: 50,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF3498DB), Color(0xFF2980B9)],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF3498DB).withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ForecastScreen(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.calendar_today,
                            color: Colors.white,
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Pronóstico 7 Dias',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),

                  // Maps button
                  Container(
                    width: double.infinity,
                    height: 50,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFE74C3C), Color(0xFFC0392B)],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFE74C3C).withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const MapsScreen(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.map, color: Colors.white, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Seleccionar Ubicación',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Main temperature card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // Current temperature
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.wb_sunny,
                              size: 60,
                              color: Color(0xFFFFA500),
                            ),
                            const SizedBox(width: 20),
                            Text(
                              _isLoading
                                  ? '...'
                                  : (_errorMessage != null
                                        ? '--°C'
                                        : (_temperatureCelsius != null
                                              ? '${_temperatureCelsius!.toStringAsFixed(0)}°C'
                                              : '25°C')),
                              style: const TextStyle(
                                fontSize: 48,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2C3E50),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Min/Max temperatures
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildTempInfo(
                              'Mínima',
                              _temperatureMin != null
                                  ? '${_temperatureMin!.toStringAsFixed(0)}°C'
                                  : '20°C',
                              Icons.keyboard_arrow_down,
                            ),
                            Container(
                              height: 40,
                              width: 1,
                              color: Colors.grey[300],
                            ),
                            _buildTempInfo(
                              'Máxima',
                              _temperatureMax != null
                                  ? '${_temperatureMax!.toStringAsFixed(0)}°C'
                                  : '32°C',
                              Icons.keyboard_arrow_up,
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // Weather details (inside temperature card)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildSimpleWeatherInfo(
                              Icons.water_drop,
                              _humidity != null
                                  ? '${_humidity!.toStringAsFixed(0)}%'
                                  : '45%',
                              const Color(0xFF3498DB),
                            ),
                            _buildSimpleWeatherInfo(
                              Icons.air,
                              _windSpeed != null
                                  ? '${_windSpeed!.toStringAsFixed(0)} km/h'
                                  : '12 km/h',
                              const Color(0xFF95A5A6),
                            ),
                            _buildSimpleWeatherInfo(
                              Icons.cloud,
                              _precipitation != null
                                  ? '${_precipitation!.toStringAsFixed(0)}%'
                                  : '30%',
                              const Color(0xFF7F8C8D),
                            ),
                            _buildSimpleWeatherInfo(
                              Icons.wb_sunny_outlined,
                              _weatherDescription != null
                                  ? _weatherDescription!
                                  : 'Soleado',
                              const Color(0xFFFFA500),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Hourly forecast
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Pronóstico por horas',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2C3E50),
                          ),
                        ),
                        const SizedBox(height: 15),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _temperatures.isEmpty
                                  ? const Text(
                                      'No hay datos disponibles.',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Color(0xFF7F8C8D),
                                      ),
                                    )
                                  : Row(
                                      children: List.generate(
                                        _temperatures.length,
                                        (index) {
                                          final hour = DateTime.now().add(
                                            Duration(hours: index),
                                          );
                                          final timeLabel =
                                              '${hour.hour.toString().padLeft(2, '0')}:00';
                                          final tempLabel =
                                              '${_temperatures[index].toStringAsFixed(0)}°C';
                                          final isNow = index == 0;

                                          return Padding(
                                            padding: const EdgeInsets.only(
                                              right: 12,
                                            ),
                                            child: _buildHourlyCard(
                                              timeLabel,
                                              tempLabel,
                                              Icons.wb_sunny,
                                              isNow,
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 15),

                  // Recommendations
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Recomendaciones',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2C3E50),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _recommendations.isEmpty
                            ? const Text(
                                'No hay recomendaciones disponibles.',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF7F8C8D),
                                ),
                              )
                            : Column(
                                children: _recommendations
                                    .map(
                                      (rec) => Text(
                                        rec,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF2C3E50),
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTempInfo(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFF2C3E50), size: 24),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF7F8C8D),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2C3E50),
          ),
        ),
      ],
    );
  }

  Widget _buildSimpleWeatherInfo(IconData icon, String value, Color color) {
    return Column(
      children: [
        Icon(icon, size: 24, color: color),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildHourlyCard(String time, String temp, IconData icon, bool isNow) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: isNow
            ? const Color(0xFF3498DB).withOpacity(0.1)
            : Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(12),
        border: isNow
            ? Border.all(color: const Color(0xFF3498DB), width: 2)
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            time,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isNow ? const Color(0xFF3498DB) : const Color(0xFF7F8C8D),
            ),
          ),
          const SizedBox(height: 8),
          Icon(
            icon,
            size: 24,
            color: isNow ? const Color(0xFF3498DB) : const Color(0xFF7F8C8D),
          ),
          const SizedBox(height: 8),
          Text(
            temp,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isNow ? const Color(0xFF3498DB) : const Color(0xFF2C3E50),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendation(String text, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: const Color(0xFF7F8C8D)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF2C3E50),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
