import 'package:flutter/foundation.dart';

import '../models/location_model.dart';
import '../services/local_storage_service.dart';
import '../services/open_meteo_service.dart';

/// Status state untuk fitur pencarian lokasi.
enum SearchStatus { idle, loading, loaded, empty, error }

/// ViewModel (MVVM) untuk pencarian lokasi via Open-Meteo Geocoding API
/// serta pengelolaan riwayat pencarian di penyimpanan lokal.
class SearchViewModel extends ChangeNotifier {
  static const int _maxHistoryItems = 10;

  final OpenMeteoService apiService;
  final LocalStorageService storageService;

  SearchViewModel({
    required this.apiService,
    required this.storageService,
  });

  SearchStatus _status = SearchStatus.idle;
  String _query = '';
  List<LocationModel> _results = [];
  List<LocationModel> _history = [];
  String? _errorMessage;

  SearchStatus get status => _status;
  String get query => _query;
  List<LocationModel> get results => List.unmodifiable(_results);
  List<LocationModel> get history => List.unmodifiable(_history);
  String? get errorMessage => _errorMessage;

  /// Memuat riwayat pencarian dari SharedPreferences.
  Future<void> loadHistory() async {
    _history = await storageService.getSearchHistory();
    notifyListeners();
  }

  /// Melakukan pencarian kota secara langsung ke Open-Meteo Geocoding API.
  Future<void> searchCities(String rawQuery) async {
    final trimmed = rawQuery.trim();
    _query = trimmed;

    if (trimmed.isEmpty) {
      _results = [];
      _errorMessage = null;
      _status = SearchStatus.idle;
      notifyListeners();
      return;
    }

    _status = SearchStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final fetched = await apiService.searchCities(trimmed);
      _results = fetched;
      _status = fetched.isEmpty ? SearchStatus.empty : SearchStatus.loaded;
    } on ApiException catch (e) {
      _results = [];
      _errorMessage = e.message;
      _status = SearchStatus.error;
    } catch (e) {
      _results = [];
      _errorMessage = 'Gagal mencari kota: $e';
      _status = SearchStatus.error;
    }

    notifyListeners();
  }

  /// Menyimpan kota yang dipilih ke riwayat pencarian di penyimpanan lokal.
  Future<void> addToHistory(LocationModel location) async {
    _history.removeWhere((item) => item.uniqueKey == location.uniqueKey);
    _history.insert(0, location);
    if (_history.length > _maxHistoryItems) {
      _history = _history.sublist(0, _maxHistoryItems);
    }
    notifyListeners();
    await storageService.saveSearchHistory(_history);
  }

  /// Menghapus satu item dari riwayat pencarian.
  Future<void> removeFromHistory(LocationModel location) async {
    _history.removeWhere((item) => item.uniqueKey == location.uniqueKey);
    notifyListeners();
    await storageService.saveSearchHistory(_history);
  }

  /// Menghapus seluruh riwayat pencarian.
  Future<void> clearHistory() async {
    _history.clear();
    notifyListeners();
    await storageService.saveSearchHistory(_history);
  }

  /// Mengatur ulang hasil pencarian ke kondisi awal.
  void clearSearch() {
    _query = '';
    _results = [];
    _errorMessage = null;
    _status = SearchStatus.idle;
    notifyListeners();
  }
}
