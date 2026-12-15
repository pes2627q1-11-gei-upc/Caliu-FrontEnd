import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import 'location_preference.dart';

/// Location to sort the recommendations by proximity.
typedef RecommendationsLocation = ({double lat, double lng});

/// Current location for the recommendations, without asking for permission (the
/// map already does it). First the last known position (it does not exist on
/// web) and, if there is none, a new one with a time limit. Null if there is no
/// permission or service.
///
/// Used by the «Per a tu» tab and the Home recommendations section.
Future<RecommendationsLocation?> recommendationsLocationIfAllowed({
  LocationPreference? preference,
}) async {
  final pref = preference ?? LocationPreference.shared;
  await pref.load();
  if (!pref.enabled) return null;
  if (!await Geolocator.isLocationServiceEnabled()) return null;
  final permission = await Geolocator.checkPermission();
  if (permission != LocationPermission.always &&
      permission != LocationPermission.whileInUse) {
    return null;
  }
  final last = kIsWeb ? null : await Geolocator.getLastKnownPosition();
  final position =
      last ??
      await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
        timeLimit: const Duration(seconds: 5),
      );
  return (lat: position.latitude, lng: position.longitude);
}
