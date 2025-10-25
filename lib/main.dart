import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const WeatherApp());
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Simple Weather',
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: const WeatherHomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class WeatherHomePage extends StatefulWidget {
  const WeatherHomePage({super.key});

  @override
  State<WeatherHomePage> createState() => _WeatherHomePageState();
}

class _WeatherHomePageState extends State<WeatherHomePage> {
  final TextEditingController _cityController = TextEditingController(text: "Delhi");
  bool _loading = false;
  Map<String, dynamic>? _weatherData;
  String? _error;

  // <-- PUT YOUR OPENWEATHERMAP API KEY HERE -->
  final String apiKey = 'YOUR_OPENWEATHERMAP_API_KEY';

  Future<void> fetchWeather(String city) async {
    if (apiKey =='38afaf00366dc711e1e50f68a715b4bd' || apiKey.trim().isEmpty) {
      setState(() => _error = 'Please add your OpenWeatherMap API key into the code.');
      return;
    }

    setState(() {
      _loading = true;
      _weatherData = null;
      _error = null;
    });

    final uri = Uri.https('api.openweathermap.org', '/data/2.5/weather', {
      'q': city,
      'appid': apiKey,
      'units': 'metric',
    });

    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        setState(() {
          _weatherData = data;
        });
      } else {
        final body = json.decode(response.body);
        setState(() {
          _error = 'Error: ${response.statusCode} — ${body['message'] ?? 'Unknown error'}';
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Failed to fetch weather: $e';
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  Widget _buildWeatherCard() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(child: Text(_error!, style: const TextStyle(color: Colors.red)));
    }

    if (_weatherData == null) {
      return const Center(child: Text('Search for a city to see weather.'));
    }

    final main = _weatherData!['main'];
    final weatherList = _weatherData!['weather'] as List<dynamic>? ?? [];
    final weather = weatherList.isNotEmpty ? weatherList.first : {};
    final temp = main != null ? (main['temp'] ?? '—') : '—';
    final feelsLike = main != null ? (main['feels_like'] ?? '—') : '—';
    final description = weather['description'] ?? '—';
    final iconCode = weather['icon'] ?? '';

    final iconUrl = iconCode.isNotEmpty ? 'https://openweathermap.org/img/wn/$iconCode@2x.png' : null;

    final cityName = _weatherData!['name'] ?? '';

    return Card(
      margin: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 6,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(cityName, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            if (iconUrl != null)
              Image.network(iconUrl, width: 100, height: 100, errorBuilder: (_, __, ___) => const SizedBox.shrink()),
            Text('${temp.toString()} °C', style: const TextStyle(fontSize: 28)),
            const SizedBox(height: 6),
            Text('Feels like ${feelsLike.toString()} °C'),
            const SizedBox(height: 8),
            Text(description.toString().toUpperCase(), style: const TextStyle(letterSpacing: 1.2)),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _smallInfoTile('Humidity', '${main?['humidity'] ?? '—'} %'),
                _smallInfoTile('Pressure', '${main?['pressure'] ?? '—'} hPa'),
                _smallInfoTile('Wind', '${(_weatherData!['wind']?['speed'] ?? '—')} m/s'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _smallInfoTile(String title, String value) {
    return Column(
      children: [
        Text(title, style: const TextStyle(fontSize: 12, color: Colors.black54)),
        const SizedBox(height: 6),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isPortrait = MediaQuery.of(context).orientation == Orientation.portrait;
    return Scaffold(
      appBar: AppBar(title: const Text('Simple Weather')),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _cityController,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (v) => fetchWeather(v.trim()),
                      decoration: InputDecoration(
                        hintText: 'Enter city (e.g., London, Delhi)',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () => _cityController.clear(),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: _loading ? null : () => fetchWeather(_cityController.text.trim()),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 14, horizontal: 8),
                      child: Icon(Icons.search),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: isPortrait ? 300 : 200),
                  child: _buildWeatherCard(),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: Text(
                'Data: OpenWeatherMap (current weather)',
                style: TextStyle(color: Colors.grey.shade600),
              ),
            )
          ],
        ),
      ),
    );
  }
}
