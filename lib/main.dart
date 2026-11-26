import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'services/local_storage_service.dart';
import 'services/open_meteo_service.dart';
import 'theme/app_theme.dart';
import 'viewmodels/search_viewmodel.dart';
import 'viewmodels/weather_viewmodel.dart';
import 'views/home_weather_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const WeatherApp());
}

class WeatherApp extends StatelessWidget {
  final OpenMeteoService? apiService;
  final LocalStorageService? storageService;

  const WeatherApp({super.key, this.apiService, this.storageService});

  @override
  Widget build(BuildContext context) {
    final openMeteoService = apiService ?? OpenMeteoService();
    final localStorageService = storageService ?? LocalStorageService();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<WeatherViewModel>(
          create: (_) => WeatherViewModel(
            apiService: openMeteoService,
            storageService: localStorageService,
          ),
        ),
        ChangeNotifierProvider<SearchViewModel>(
          create: (_) => SearchViewModel(
            apiService: openMeteoService,
            storageService: localStorageService,
          ),
        ),
      ],
      child: MaterialApp(
        title: 'CuacaKu - Prakiraan Cuaca',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        home: const HomeWeatherScreen(),
      ),
    );
  }
}
