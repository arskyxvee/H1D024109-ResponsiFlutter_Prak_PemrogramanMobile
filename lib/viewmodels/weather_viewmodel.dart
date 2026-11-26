import 'package:flutter/foundation.dart';

import '../models/location_model.dart';
import '../models/weather_model.dart';
import '../services/local_storage_service.dart';
import '../services/open_meteo_service.dart';

/// Status state untuk layar utama cuaca.
enum WeatherStatus { initial, loading, loaded, empty, error }

/// ViewModel (MVVM) untuk mengelola state data cuaca, lokasi terpilih, dan favorit.
class WeatherViewModel extends ChangeNotifier {
  final OpenMeteoService apiService;
  final LocalStorageService storageService;

  WeatherViewModel({
    required this.apiService,
    required this.storageService,
  });

  WeatherStatus _status = WeatherStatus.initial;
  LocationModel _selectedLocation = LocationModel.defaultLocation;
  WeatherData? _weatherData;
  List<LocationModel> _favorites = [];
  String? _errorMessage;

  WeatherStatus get status => _status;
  LocationModel get selectedLocation => _selectedLocation;
  WeatherData? get weatherData => _weatherData;
  List<LocationModel> get favorites => List.unmodifiable(_favorites);
  String? get errorMessage => _errorMessage;

  bool isFavorite(LocationModel location) {
    return _favorites.any((item) => item.uniqueKey == location.uniqueKey);
  }

  bool get isCurrentLocationFavorite => isFavorite(_selectedLocation);

  /// Memuat lokasi terakhir & favorit dari penyimpanan lokal saat aplikasi dibuka,
  /// lalu mengambil data cuaca terkini dari Open-Meteo API.
  Future<void> initialize() async {
    _favorites = await storageService.getFavorites();
    final savedLocation = await storageService.getLastSelectedLocation();
    if (savedLocation != null) {
      _selectedLocation = savedLocation;
    }
    notifyListeners();
    await fetchWeatherForSelectedLocation();
  }

  /// Memilih kota baru, menyimpannya sebagai lokasi terakhir, dan memuat cuacanya.
  Future<void> selectLocation(LocationModel location) async {
    _selectedLocation = location;
    await storageService.saveLastSelectedLocation(location);
    notifyListeners();
    await fetchWeatherForSelectedLocation();
  }

  /// Mengambil data cuaca terbaru dari Open-Meteo API untuk lokasi terpilih.
  Future<void> fetchWeatherForSelectedLocation() async {
    _status = WeatherStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await apiService.fetchWeather(
        latitude: _selectedLocation.latitude,
        longitude: _selectedLocation.longitude,
      );

      if (data.daily.isEmpty) {
        _weatherData = data;
        _status = WeatherStatus.empty;
      } else {
        _weatherData = data;
        _status = WeatherStatus.loaded;
      }
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _status = WeatherStatus.error;
    } catch (e) {
      _errorMessage = 'Gagal mengambil data cuaca: $e';
      _status = WeatherStatus.error;
    }

    notifyListeners();
  }

  /// Menambah atau menghapus lokasi dari daftar favorit di penyimpanan lokal.
  Future<void> toggleFavorite(LocationModel location) async {
    final existingIndex = _favorites.indexWhere(
      (item) => item.uniqueKey == location.uniqueKey,
    );

    if (existingIndex >= 0) {
      _favorites.removeAt(existingIndex);
    } else {
      _favorites.insert(0, location);
    }

    notifyListeners();
    await storageService.saveFavorites(_favorites);
  }
}
