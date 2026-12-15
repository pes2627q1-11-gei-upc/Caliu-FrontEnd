import 'package:caliu/data/location_preference.dart';
import 'package:caliu/data/recommendations_location.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('flutter.baseflow.com/geolocator');
  final calls = <String>[];

  setUp(() {
    calls.clear();
    binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      calls.add(call.method);
      switch (call.method) {
        case 'isLocationServiceEnabled':
          return true;
        case 'checkPermission':
          return 2;
        case 'getLastKnownPosition':
        case 'getCurrentPosition':
          return {
            'latitude': 42.0,
            'longitude': 1.0,
            'timestamp': 1794900000000,
            'accuracy': 10.0,
            'altitude': 0.0,
            'heading': 0.0,
            'speed': 0.0,
            'speed_accuracy': 0.0,
            'altitude_accuracy': 0.0,
            'heading_accuracy': 0.0,
          };
        default:
          throw StateError('Unexpected: ${call.method}');
      }
    });
  });

  tearDown(
    () =>
        binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null),
  );

  Future<LocationPreference> preference({required bool enabled}) async {
    SharedPreferences.setMockInitialValues({
      LocationPreference.preferenceKey: enabled,
    });
    final value = LocationPreference(
      preferences: await SharedPreferences.getInstance(),
    );
    addTearDown(value.dispose);
    return value;
  }

  test('ubicació desactivada a Perfil: null i cap lectura del GPS', () async {
    final result = await recommendationsLocationIfAllowed(
      preference: await preference(enabled: false),
    );
    expect(result, isNull);
    expect(calls, isEmpty);
  });

  test('ubicació activada: torna la posició del dispositiu', () async {
    final result = await recommendationsLocationIfAllowed(
      preference: await preference(enabled: true),
    );
    expect(result, isNotNull);
    expect(result!.lat, 42);
    expect(result.lng, 1);
    expect(calls, contains('checkPermission'));
  });
}
