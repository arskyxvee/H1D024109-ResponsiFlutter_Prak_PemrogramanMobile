import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_app/main.dart';
import 'package:weather_app/models/location_model.dart';
import 'package:weather_app/models/weather_model.dart';
import 'package:weather_app/services/local_storage_service.dart';
import 'package:weather_app/services/open_meteo_service.dart';

Map<String, dynamic> _sampleWeatherJson() => {
  'latitude': -7.4242,
  'longitude': 109.2396,
  'timezone': 'Asia/Jakarta',
  'current': {
    'time': '2026-11-26T07:00',
    'temperature_2m': 27.4,
    'relative_humidity_2m': 78,
    'apparent_temperature': 30.2,
    'precipitation': 0.2,
    'weather_code': 2,
    'wind_speed_10m': 9.5,
  },
  'daily': {
    'time': [
      '2026-11-26',
      '2026-11-27',
      '2026-11-28',
      '2026-11-29',
      '2026-11-30',
      '2026-12-01',
      '2026-12-02',
    ],
    'weather_code': [2, 61, 3, 1, 80, 0, 2],
    'temperature_2m_max': [31.5, 29.8, 30.4, 32.0, 28.9, 32.4, 31.1],
    'temperature_2m_min': [23.1, 22.8, 23.0, 22.5, 22.4, 22.9, 23.2],
    'precipitation_probability_max': [45, 80, 35, 20, 75, 10, 40],
  },
};

Map<String, dynamic> _sampleGeocodingJson() => {
  'results': [
    {
      'id': 1650357,
      'name': 'Bandung',
      'latitude': -6.9222,
      'longitude': 107.6069,
      'country': 'Indonesia',
      'country_code': 'ID',
      'admin1': 'Jawa Barat',
    },
    {
      'id': 1642911,
      'name': 'Jakarta',
      'latitude': -6.2146,
      'longitude': 106.8451,
      'country': 'Indonesia',
      'country_code': 'ID',
      'admin1': 'DKI Jakarta',
    },
  ],
};

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('WeatherData.fromJson parses all required Open-Meteo fields', () {
    final weather = WeatherData.fromJson(_sampleWeatherJson());
    expect(weather.current.temperature2m, 27.4);
    expect(weather.current.relativeHumidity2m, 78);
    expect(weather.current.apparentTemperature, 30.2);
    expect(weather.current.precipitation, 0.2);
    expect(weather.current.weatherCode, 2);
    expect(weather.current.windSpeed10m, 9.5);
    expect(weather.daily.length, 7);
    expect(weather.daily.first.temperature2mMax, 31.5);
    expect(weather.daily.first.temperature2mMin, 23.1);
    expect(weather.daily.first.precipitationProbabilityMax, 45);
  });

  test('LocationModel JSON round-trip preserves fields', () {
    final location = LocationModel.fromJson(
      (_sampleGeocodingJson()['results'] as List).first as Map<String, dynamic>,
    );
    final restored = LocationModel.fromJson(location.toJson());
    expect(restored.name, 'Bandung');
    expect(restored.admin1, 'Jawa Barat');
    expect(restored.country, 'Indonesia');
    expect(restored, location);
  });

  testWidgets('HomeWeatherScreen displays weather & SearchScreen selects city', (
    tester,
  ) async {
    final mockClient = MockClient((request) async {
      if (request.url.host.contains('geocoding-api.open-meteo.com')) {
        return http.Response(jsonEncode(_sampleGeocodingJson()), 200);
      }
      return http.Response(jsonEncode(_sampleWeatherJson()), 200);
    });

    final apiService = OpenMeteoService(client: mockClient);
    final storageService = LocalStorageService();

    await tester.pumpWidget(
      WeatherApp(apiService: apiService, storageService: storageService),
    );
    await tester.pumpAndSettle();

    // Verify Home / Weather Screen content
    expect(find.text('Purwokerto'), findsOneWidget);
    expect(find.text('27.4°C'), findsOneWidget);
    expect(find.text('Sebagian Berawan'), findsWidgets);
    expect(find.text('78%'), findsOneWidget);
    expect(find.text('9.5 km/j'), findsOneWidget);

    // Navigate to Search / Location Screen
    await tester.tap(find.byIcon(Icons.search_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Cari Lokasi'), findsOneWidget);

    // Search for Bandung
    await tester.enterText(find.byType(TextField), 'Bandung');
    await tester.tap(find.text('Cari'));
    await tester.pumpAndSettle();

    final bandungTile = find.descendant(
      of: find.byType(ListTile),
      matching: find.text('Bandung'),
    );
    expect(bandungTile, findsOneWidget);

    // Save Bandung as favorite
    await tester.tap(find.byIcon(Icons.star_outline_rounded).first);
    await tester.pumpAndSettle();

    final savedFavorites = await storageService.getFavorites();
    expect(savedFavorites.any((c) => c.name == 'Bandung'), isTrue);

    // Select Bandung to view its weather
    await tester.tap(bandungTile);
    await tester.pumpAndSettle();

    expect(find.text('Bandung'), findsWidgets);
  });
}
