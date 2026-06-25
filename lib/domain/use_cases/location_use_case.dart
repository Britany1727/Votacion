import 'package:geolocator/geolocator.dart';
import 'dart:math';
import '../models/jrv.dart';

class LocationUseCase {
  static const double _maxDistanceMeters = 50.0;

  Future<Position?> getCurrentPosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return null;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return null;
    }
    if (permission == LocationPermission.deniedForever) return null;

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5,
      ),
    );
  }

  bool isWithinJRV(Position current, JRV jrv) {
    final distance = Geolocator.distanceBetween(
      current.latitude,
      current.longitude,
      jrv.latitud,
      jrv.longitud,
    );
    return distance <= _maxDistanceMeters;
  }

  double distanceToJRV(Position current, JRV jrv) {
    return Geolocator.distanceBetween(
      current.latitude,
      current.longitude,
      jrv.latitud,
      jrv.longitud,
    );
  }

  static List<Position> generateJRVPerimeter(JRV jrv, int points) {
    final positions = <Position>[];
    for (int i = 0; i < points; i++) {
      final angle = (2 * pi * i) / points;
      final dx = _maxDistanceMeters * cos(angle);
      final dy = _maxDistanceMeters * sin(angle);

      final newLat = jrv.latitud + (dy / 111320.0);
      final newLng = jrv.longitud +
          (dx / (111320.0 * cos(jrv.latitud * pi / 180)));

      positions.add(Position(
        latitude: newLat,
        longitude: newLng,
        timestamp: DateTime.now(),
        accuracy: 0,
        altitude: 0,
        heading: 0,
        speed: 0,
        speedAccuracy: 0,
        altitudeAccuracy: 0,
        headingAccuracy: 0,
      ));
    }
    return positions;
  }
}
