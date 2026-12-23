import 'package:geolocator/geolocator.dart';

class UbicacionService {
  /// Pide permisos y devuelve la ubicación GPS actual, o null si no está disponible.
  static Future<Position?> obtenerUbicacionActual() async {
    final bool servicioActivo = await Geolocator.isLocationServiceEnabled();
    if (!servicioActivo) return null;

    LocationPermission permiso = await Geolocator.checkPermission();
    if (permiso == LocationPermission.denied) {
      permiso = await Geolocator.requestPermission();
      if (permiso == LocationPermission.denied) return null;
    }

    if (permiso == LocationPermission.deniedForever) return null;

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );
  }

  /// Calcula la distancia en kilómetros entre dos puntos (lat/lng).
  static double distanciaKm({
    required double lat1,
    required double lng1,
    required double lat2,
    required double lng2,
  }) {
    final metros = Geolocator.distanceBetween(lat1, lng1, lat2, lng2);
    return metros / 1000.0;
  }

  /// Convierte kilómetros a cuadras aproximadas (100 m = 1 cuadra).
  static int aCuadras(double km) {
    return (km * 10).round();
  }
}