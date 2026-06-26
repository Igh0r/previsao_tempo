import 'package:flutter/material.dart';
import 'package:previsao_tempo/models/city_model.dart';
import 'package:previsao_tempo/services/city_service.dart';
import 'package:previsao_tempo/services/weather_service.dart';
import 'package:previsao_tempo/models/weather_model.dart';
import 'package:previsao_tempo/repository/location_repository.dart';
 
class Home extends StatefulWidget {
  const Home({super.key});
 
  @override
  State<Home> createState() => _HomeState();
}
 
class _HomeState extends State<Home> {
  final _formKey = GlobalKey<FormState>();
  List<CityModel> _cities = [];
  CityModel? _selectedCity;
  String _uf = "";
  bool _isLoading = false;
  bool _isFetchingWeather = false;
  WeatherModel? _weather;
 
  final List<String> estados = [
    'AC',
    'AL',
    'AP',
    'AM',
    'BA',
    'CE',
    'DF',
    'ES',
    'GO',
    'MA',
    'MT',
    'MS',
    'MG',
    'PA',
    'PB',
    'PR',
    'PE',
    'PI',
    'RJ',
    'RN',
    'RS',
    'RO',
    'RR',
    'SC',
    'SP',
    'SE',
    'TO',
  ];
 
  Future<void> _fetchCities(String uf) async {
    setState(() {
      _isLoading = true;
      _cities = [];
      _selectedCity = null;
    });
 
    try {
      final cities = await CityService.fetchCityByState(uf);
      setState(() {
        _cities = cities;
      });
    } catch (e) {
      debugPrint('Erro ao buscar cidades: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Erro ao buscar cidades. Tente novamente.'),
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Previsão do Tempo')),
      body: Form(
        key: _formKey,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: ListView(
            children: [
              // Dropdown de UF
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: "UF",
                  border: OutlineInputBorder(),
                ),
                items: estados
                    .map((uf) => DropdownMenuItem(value: uf, child: Text(uf)))
                    .toList(),
                onChanged: (uf) {
                  if (uf == null) return;
                  setState(() => _uf = uf);
                  _fetchCities(uf);
                },
              ),
              const SizedBox(height: 12),
 
              Autocomplete<CityModel>(
                displayStringForOption: (city) => city.nome ?? '',
                optionsBuilder: (TextEditingValue textEditingValue) {
                  if (textEditingValue.text.isEmpty) return _cities;
                  return _cities.where(
                    (city) => (city.nome ?? '').toLowerCase().contains(
                      textEditingValue.text.toLowerCase(),
                    ),
                  );
                },
                onSelected: (city) => setState(() => _selectedCity = city),
 
                // ✅ Customiza o campo para parecer com o DropdownButtonFormField
                fieldViewBuilder:
                    (context, controller, focusNode, onSubmitted) {
                      return TextFormField(
                        controller: controller,
                        focusNode: focusNode,
                        decoration: InputDecoration(
                          labelText: "Cidade",
                          border: const OutlineInputBorder(), // ✅ mesma borda
                          hintText: _uf.isEmpty
                              ? "Selecione um estado primeiro"
                              : "Selecione uma cidade",
                        ),
                        enabled: _cities
                            .isNotEmpty, // ✅ desabilita se não houver cidades
                        validator: (_) {
                          if (_selectedCity == null)
                            return "Selecione uma cidade";
                          return null;
                        },
                      );
                    },
 
                // ✅ Customiza a lista de opções
                optionsViewBuilder: (context, onSelected, options) {
                  return Align(
                    alignment: Alignment.topLeft,
                    child: Material(
                      elevation: 4,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 200),
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: options.length,
                          itemBuilder: (context, index) {
                            final city = options.elementAt(index);
                            return ListTile(
                              title: Text(city.nome ?? ''),
                              onTap: () => onSelected(city),
                            );
                          },
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : _buscar,
                child: const Text("Buscar"),
              ),
              const SizedBox(height: 24),
              if (_isFetchingWeather) const Center(child: CircularProgressIndicator()),
              if (_weather != null) _buildWeatherCard(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWeatherCard() {
    final w = _weather!;
    return Card(
      margin: const EdgeInsets.only(top: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Atual: ${w.temperature.toStringAsFixed(1)} °C', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Vento: ${w.windSpeed.toStringAsFixed(1)} m/s'),
            Text('Mín: ${w.tempMin.toStringAsFixed(1)} °C  •  Máx: ${w.tempMax.toStringAsFixed(1)} °C'),
            Text('Umidade: ${w.humidity.toStringAsFixed(0)}%'),
            const SizedBox(height: 8),
            Text('Atualizado: ${w.time.toLocal()}'),
          ],
        ),
      ),
    );
  }
 
  void _buscar() {
    if (_formKey.currentState!.validate()) {
      debugPrint('UF: $_uf | Cidade: ${_selectedCity?.nome}');
      _fetchWeatherForSelected();
    }
  }

  Future<void> _fetchWeatherForSelected() async {
    setState(() {
      _isFetchingWeather = true;
      _weather = null;
    });

    try {
      if (_selectedCity != null && _uf.isNotEmpty) {
        final weather = await WeatherService.fetchWeatherByCityAndState(_selectedCity!.nome ?? '', _uf);
        setState(() => _weather = weather);
      } else {
        final last = await LocationRepository.getLastLocation();
        if (last != null) {
          final weather = await WeatherService.fetchWeatherByCoords(last['lat']!, last['lon']!);
          setState(() => _weather = weather);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nenhuma localização salva.')));
        }
      }
    } catch (e) {
      debugPrint('Erro ao buscar clima: $e');
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Erro ao buscar clima.')));
    } finally {
      setState(() => _isFetchingWeather = false);
    }
  }

  @override
  void initState() {
    super.initState();
    // Try to load weather for saved location on start
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final last = await LocationRepository.getLastLocation();
      if (last != null) {
        setState(() => _isFetchingWeather = true);
        try {
          final weather = await WeatherService.fetchWeatherByCoords(last['lat']!, last['lon']!);
          setState(() => _weather = weather);
        } catch (e) {
          debugPrint('Erro ao carregar clima inicial: $e');
        } finally {
          setState(() => _isFetchingWeather = false);
        }
      }
    });
  }
}