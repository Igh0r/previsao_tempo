import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:previsao_tempo/models/weather_model.dart';

class WeatherService {
  static const _geocodingUrl = 'https://geocoding-api.open-meteo.com/v1/search';
  static const _forecastUrl = 'https://api.open-meteo.com/v1/forecast';

  static Future<WeatherModel> fetchWeatherByCoords(double lat, double lon) async {
    final uri = Uri.parse('$_forecastUrl?latitude=$lat&longitude=$lon&current_weather=true&hourly=relativehumidity_2m&daily=temperature_2m_max,temperature_2m_min&timezone=auto');

    final res = await http.get(uri);
    if (res.statusCode != 200) throw Exception('Erro ao consultar clima: ${res.statusCode}');

    final json = jsonDecode(res.body);
    final current = json['current_weather'];
    final hourly = json['hourly'];
    final daily = json['daily'];

    double temp = (current['temperature'] as num).toDouble();
    double wind = (current['windspeed'] as num).toDouble();
    String time = current['time'];

    double humidity = 0;
    if (hourly != null && hourly['time'] != null && hourly['relativehumidity_2m'] != null) {
      final List times = List.from(hourly['time']);
      final List hums = List.from(hourly['relativehumidity_2m']);
      final idx = times.indexOf(time);
      if (idx >= 0 && idx < hums.length) {
        humidity = (hums[idx] as num).toDouble();
      } else {
        humidity = (hums.isNotEmpty ? (hums[0] as num).toDouble() : 0);
      }
    }

    double tmin = 0;
    double tmax = 0;
    if (daily != null) {
      final List mins = List.from(daily['temperature_2m_min'] ?? []);
      final List maxs = List.from(daily['temperature_2m_max'] ?? []);
      if (mins.isNotEmpty) tmin = (mins[0] as num).toDouble();
      if (maxs.isNotEmpty) tmax = (maxs[0] as num).toDouble();
    }

    return WeatherModel(
      temperature: temp,
      windSpeed: wind,
      tempMin: tmin,
      tempMax: tmax,
      humidity: humidity,
      time: DateTime.parse(time),
    );
  }

  /// Search coordinates for a city name and optional state UF (sigla).
  static Future<WeatherModel> fetchWeatherByCityAndState(String city, String uf) async {
    final query = Uri.parse('$_geocodingUrl?name=${Uri.encodeComponent(city)}&country=BR&count=10');
    final res = await http.get(query);
    if (res.statusCode != 200) throw Exception('Erro geocoding: ${res.statusCode}');

    final json = jsonDecode(res.body);
    final results = json['results'] as List<dynamic>?;
    if (results == null || results.isEmpty) throw Exception('Cidade não encontrada');

    // Map of UF sigla to full state name to help match admin1 field
    final Map<String, String> ufMap = {
      'AC': 'Acre',
      'AL': 'Alagoas',
      'AP': 'Amapa',
      'AM': 'Amazonas',
      'BA': 'Bahia',
      'CE': 'Ceara',
      'DF': 'Distrito Federal',
      'ES': 'Espirito Santo',
      'GO': 'Goias',
      'MA': 'Maranhao',
      'MT': 'Mato Grosso',
      'MS': 'Mato Grosso do Sul',
      'MG': 'Minas Gerais',
      'PA': 'Para',
      'PB': 'Paraiba',
      'PR': 'Parana',
      'PE': 'Pernambuco',
      'PI': 'Piaui',
      'RJ': 'Rio de Janeiro',
      'RN': 'Rio Grande do Norte',
      'RS': 'Rio Grande do Sul',
      'RO': 'Rondonia',
      'RR': 'Roraima',
      'SC': 'Santa Catarina',
      'SP': 'Sao Paulo',
      'SE': 'Sergipe',
      'TO': 'Tocantins',
    };

    String? desiredAdmin1 = ufMap[uf.toUpperCase()];

    dynamic chosen = results.first;
    if (desiredAdmin1 != null) {
      final filtered = results.where((r) {
        final admin1 = r['admin1'] as String?;
        if (admin1 == null) return false;
        return admin1.toLowerCase().contains(desiredAdmin1!.toLowerCase());
      }).toList();
      if (filtered.isNotEmpty) chosen = filtered.first;
    }

    final lat = (chosen['latitude'] as num).toDouble();
    final lon = (chosen['longitude'] as num).toDouble();

    return fetchWeatherByCoords(lat, lon);
  }
}
