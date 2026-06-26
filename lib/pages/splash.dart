import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:previsao_tempo/pages/home.dart';
import 'package:previsao_tempo/repository/location_repository.dart';
 
class Splash extends StatefulWidget {
  const Splash({Key? key}) : super(key: key);
 
  @override
  _SplashState createState() => _SplashState();
}
 
class _SplashState extends State<Splash> {
  @override
  void initState() {
    super.initState();
 
    Future<Position> p = _getPermissionForLocation();
 
    p.then((value) {
      debugPrint(
        "Lat:" +
          value.latitude.toString() +
        "\nLon:" +
        value.longitude.toString(),
      );
      // Save or update last known location
      LocationRepository.saveOrUpdateIfChanged(value).catchError((e) {
        debugPrint('Erro ao salvar localização: $e');
      });
    });
 
    Future.delayed(
      const Duration(seconds: 2),
      () => Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const Home()),
      ),
    );
  }
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: Container(
          color: Colors.white70,
          child: Center(
            child: Image.asset('assets/images/meteorology.png', height: 75),
          ),
        ),
      ),
    );
  }
 
  Future<Position> _getPermissionForLocation() async {
    bool isLocationEnable = false;
    String MSG_ERRO = "Location permission are denied.";
    String MSG_FATAL_ERRO =
        "Location permissions are permanetly denied, we cannot request permissions.";
    LocationPermission permission;
    isLocationEnable = await Geolocator.isLocationServiceEnabled();
 
    if (!isLocationEnable) {
      return Future.error(MSG_ERRO);
    }
 
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error(MSG_ERRO);
      }
    }
 
    if (permission == LocationPermission.deniedForever) {
      return Future.error(MSG_FATAL_ERRO);
    }
 
    return await Geolocator.getCurrentPosition();
  }
}