import 'package:geolocator/geolocator.dart';

/// Resultado de intentar obtener la ubicación del usuario.
enum LocationStatus { granted, denied, deniedForever, serviceDisabled }

class LocationResult {
  final LocationStatus status;
  final double? lat;
  final double? lng;

  const LocationResult({required this.status, this.lat, this.lng});

  bool get hasPosition => lat != null && lng != null;
}

/// Envoltorio sobre `geolocator` para pedir permiso y obtener el GPS real
/// del dispositivo. No requiere API key (a diferencia del mapa de Google).
class LocationService {
  LocationService._();
  static final LocationService instance = LocationService._();

  Future<LocationResult> getCurrentLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return const LocationResult(status: LocationStatus.serviceDisabled);
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      return const LocationResult(status: LocationStatus.denied);
    }
    if (permission == LocationPermission.deniedForever) {
      return const LocationResult(status: LocationStatus.deniedForever);
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );
    return LocationResult(
      status: LocationStatus.granted,
      lat: position.latitude,
      lng: position.longitude,
    );
  }

  /// Distancia en kilómetros entre dos coordenadas (fórmula de Haversine vía geolocator).
  double distanceKm(double lat1, double lng1, double lat2, double lng2) {
    return Geolocator.distanceBetween(lat1, lng1, lat2, lng2) / 1000;
  }

  String formatDistance(double km) {
    if (km < 1) return '${(km * 1000).round()} m';
    return '${km.toStringAsFixed(km < 10 ? 1 : 0)} km';
  }
}
