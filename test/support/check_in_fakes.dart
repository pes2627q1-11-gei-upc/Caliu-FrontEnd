import 'package:caliu/data/auth_session.dart';
import 'package:geolocator/geolocator.dart';

class CheckInSession implements AuthSessionStore {
  CheckInSession([this.token = 'jwt-test']);

  String? token;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> saveToken(String token) async => this.token = token;

  @override
  Future<void> clear() async => token = null;
}

Position checkInPosition({double accuracy = 12}) => Position(
  latitude: 41.387,
  longitude: 2.1701,
  timestamp: DateTime.utc(2026, 12, 4),
  accuracy: accuracy,
  altitude: 0,
  altitudeAccuracy: 0,
  heading: 0,
  headingAccuracy: 0,
  speed: 0,
  speedAccuracy: 0,
);

Map<String, Object> checkInResponse({
  String eventId = 'event-1',
  bool alreadyCheckedIn = false,
}) => {
  'eventId': eventId,
  'checkedInAt': '2026-12-04T18:05:00.000Z',
  'distanceMeters': 14,
  'alreadyCheckedIn': alreadyCheckedIn,
};
