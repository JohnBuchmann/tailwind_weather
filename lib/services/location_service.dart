import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import '../models/forecast.dart';

class LocationService {
  Future<ForecastLocation> currentLocation() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw Exception(
        'Turn on location services in your device Settings, then try again.',
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      throw Exception(
        'Allow location access in your device Settings, then try again.',
      );
    }
    if (permission != LocationPermission.always &&
        permission != LocationPermission.whileInUse) {
      throw Exception(
        'Location access is needed to find your local forecast. Tap Retry to allow access.',
      );
    }

    // No permissions issues, get the current position
    final Position position;
    try {
      position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 15),
        ),
      );
    } on TimeoutException {
      throw Exception('Couldn’t determine your location in time. Try again.');
    }
    return ForecastLocation(
      latitude: position.latitude,
      longitude: position.longitude,
      label: await _displayName(position.latitude, position.longitude),
    );
  }

  // Returns human readable location from latitude and longitude. Returns a fallback if the location cannot be determined.
  Future<String> _displayName(double latitude, double longitude) async {
    final coordsFallback =
        '${latitude.toStringAsFixed(3)}, ${longitude.toStringAsFixed(3)}';
    if (kIsWeb) return coordsFallback;
    try {
      final places = await placemarkFromCoordinates(latitude, longitude);
      if (places.isEmpty) return coordsFallback;
      final place = places.first;
      final parts = [
        place.locality,
        place.administrativeArea,
      ].whereType<String>().where((part) => part.trim().isNotEmpty).toSet();
      return parts.isEmpty ? coordsFallback : parts.join(', ');
    } on Exception {
      return coordsFallback;
    }
  }
}
