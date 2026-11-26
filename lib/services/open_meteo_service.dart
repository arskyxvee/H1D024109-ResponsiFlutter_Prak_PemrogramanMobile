import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/location_model.dart';
import '../models/weather_model.dart';

/// Exception khusus untuk kesalahan permintaan jaringan ke Open-Meteo API.
class ApiException implements Exception {
  final String message;

  const ApiException(this.message);

  @override
  String toString() => message;
}

/// Service untuk berkomunikasi dengan REST API Open-Meteo (Weather Forecast & Geocoding).
class OpenMeteoService {
  static const String _forecastBaseUrl =
      'https://api.open-meteo.com/v1/forecast';
  static const String _geocodingBaseUrl =
      'https://geocoding-api.open-meteo.com/v1/search';
  static const Duration _timeout = Duration(seconds: 15);

  final http.Client _client;

  OpenMeteoService({http.Client? client}) : _client = client ?? http.Client();

  /// Mengambil data cuaca terkini (`current`) dan prakiraan harian (`daily`)
  /// menggunakan metode HTTP GET ke Open-Meteo Weather Forecast API.
  Future<WeatherData> fetchWeather({
    required double latitude,
    required double longitude,
  }) async {
    final uri = Uri.parse(_forecastBaseUrl).replace(
      queryParameters: {
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'current':
            'temperature_2m,relative_humidity_2m,apparent_temperature,precipitation,weather_code,wind_speed_10m',
        'daily':
            'weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max',
        'timezone': 'auto',
      },
    );

    try {
      final response = await _client.get(uri).timeout(_timeout);

      if (response.statusCode != 200) {
        throw ApiException(
          'Gagal memuat data cuaca (kode status: ${response.statusCode}).',
        );
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      return WeatherData.fromJson(decoded);
    } on SocketException {
      throw const ApiException(
        'Tidak ada koneksi internet. Periksa jaringan Anda lalu coba lagi.',
      );
    } on TimeoutException {
      throw const ApiException(
        'Permintaan ke server cuaca melebihi batas waktu. Silakan coba lagi.',
      );
    } on FormatException {
      throw const ApiException('Format respons dari server cuaca tidak valid.');
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Terjadi kesalahan tak terduga: $e');
    }
  }

  /// Mencari daftar kota berdasarkan nama menggunakan HTTP GET ke Open-Meteo Geocoding API.
  Future<List<LocationModel>> searchCities(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return [];

    final uri = Uri.parse(_geocodingBaseUrl).replace(
      queryParameters: {
        'name': trimmed,
        'count': '15',
        'language': 'id',
        'format': 'json',
      },
    );

    try {
      final response = await _client.get(uri).timeout(_timeout);

      if (response.statusCode != 200) {
        throw ApiException(
          'Gagal mencari lokasi (kode status: ${response.statusCode}).',
        );
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final results = decoded['results'] as List<dynamic>?;
      if (results == null || results.isEmpty) {
        return [];
      }

      return results
          .whereType<Map<String, dynamic>>()
          .map(LocationModel.fromJson)
          .toList();
    } on SocketException {
      throw const ApiException(
        'Tidak ada koneksi internet. Periksa jaringan Anda lalu coba lagi.',
      );
    } on TimeoutException {
      throw const ApiException(
        'Pencarian lokasi melebihi batas waktu. Silakan coba lagi.',
      );
    } on FormatException {
      throw const ApiException('Format respons pencarian lokasi tidak valid.');
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Terjadi kesalahan saat mencari kota: $e');
    }
  }

  void dispose() {
    _client.close();
  }
}
