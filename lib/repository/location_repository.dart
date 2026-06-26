import 'package:shared_preferences/shared_preferences.dart';
import 'package:geolocator/geolocator.dart';

class LocationRepository {
  static const _keyLat = 'last_lat';
  static const _keyLon = 'last_lon';

  static Future<void> saveLocation(double lat, double lon) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_keyLat, lat);
    await prefs.setDouble(_keyLon, lon);
  }

  static Future<Map<String, double>?> getLastLocation() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey(_keyLat) || !prefs.containsKey(_keyLon)) return null;
    return {
      'lat': prefs.getDouble(_keyLat)!,
      'lon': prefs.getDouble(_keyLon)!,
    };
  }

  /// Save or update only if the distance between last and current is greater than [thresholdMeters].
  static Future<void> saveOrUpdateIfChanged(Position pos, {double thresholdMeters = 50}) async {
    final last = await getLastLocation();
    if (last == null) {
      await saveLocation(pos.latitude, pos.longitude);
      return;
    }

    final distance = Geolocator.distanceBetween(
      last['lat']!,
      last['lon']!,
      pos.latitude,
      pos.longitude,
    );

    if (distance > thresholdMeters) {
      await saveLocation(pos.latitude, pos.longitude);
    }
  }
}
