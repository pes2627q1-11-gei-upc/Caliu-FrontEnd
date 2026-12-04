import 'dart:convert';

import 'package:caliu/data/auth_session.dart';
import 'package:http/http.dart' as http;

class CalendarTestSession implements AuthSessionStore {
  CalendarTestSession([this.token = 'test-token']);

  String? token;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> saveToken(String value) async => token = value;

  @override
  Future<void> clear() async => token = null;
}

http.Response calendarResponse(List<Object?> items) => http.Response(
  jsonEncode({'items': items}),
  200,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

const calendarConcert = {
  '_id': 'concert',
  'title': 'Concert de Nadal',
  'startDate': '2026-12-04T18:00:00Z',
  'endDate': '2026-12-04T20:00:00Z',
};

const calendarExhibition = {
  '_id': 'expo',
  'title': 'Exposició de pintura',
  'startDate': '2026-12-03T23:00:00Z',
  'endDate': '2026-12-06T22:59:59Z',
};
