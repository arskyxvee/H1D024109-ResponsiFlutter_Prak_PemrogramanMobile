import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/location_model.dart';
import '../viewmodels/weather_viewmodel.dart';
import 'search_location_screen.dart';
import 'widgets/daily_forecast_card.dart';
import 'widgets/state_feedback_view.dart';
import 'widgets/weather_hero_card.dart';
import 'widgets/weather_metric_grid.dart';

/// Screen 1: Home / Weather Screen
/// Menampilkan informasi cuaca terkini, metrik tambahan, lokasi favorit,
/// dan prakiraan cuaca beberapa hari ke depan dari Open-Meteo API.
class HomeWeatherScreen extends StatefulWidget {
  const HomeWeatherScreen({super.key});

  @override
  State<HomeWeatherScreen> createState() => _HomeWeatherScreenState();
}

class _HomeWeatherScreenState extends State<HomeWeatherScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final vm = context.read<WeatherViewModel>();
      if (vm.status == WeatherStatus.initial) {
        vm.initialize();
      }
    });
  }

  Future<void> _openSearchScreen() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const SearchLocationScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<WeatherViewModel>(
      builder: (context, viewModel, _) {
        final isFav = viewModel.isCurrentLocationFavorite;

        return Scaffold(
          appBar: AppBar(
            title: const Text('CuacaKu'),
            actions: [
              IconButton(
                tooltip: isFav ? 'Hapus dari favorit' : 'Simpan lokasi favorit',
                onPressed: () {
                  viewModel.toggleFavorite(viewModel.selectedLocation);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      behavior: SnackBarBehavior.floating,
                      duration: const Duration(seconds: 2),
                      content: Text(
                        isFav
                            ? '${viewModel.selectedLocation.name} dihapus dari favorit'
                            : '${viewModel.selectedLocation.name} disimpan ke favorit',
                      ),
                    ),
                  );
                },
                icon: Icon(
                  isFav ? Icons.star_rounded : Icons.star_outline_rounded,
                  color: isFav ? Colors.amber[700] : null,
                ),
              ),
              IconButton(
                tooltip: 'Cari & kelola lokasi',
                onPressed: _openSearchScreen,
                icon: const Icon(Icons.search_rounded),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: viewModel.fetchWeatherForSelectedLocation,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: _buildBody(context, viewModel),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, WeatherViewModel viewModel) {
    switch (viewModel.status) {
      case WeatherStatus.initial:
      case WeatherStatus.loading:
        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          children: [
            if (viewModel.favorites.isNotEmpty) ...[
              _FavoritesBar(
                favorites: viewModel.favorites,
                selected: viewModel.selectedLocation,
                onSelected: viewModel.selectLocation,
              ),
              const SizedBox(height: 16),
            ],
            const SizedBox(height: 120),
            const Center(child: CircularProgressIndicator()),
            const SizedBox(height: 16),
            Center(
              child: Text(
                'Memuat data cuaca ${viewModel.selectedLocation.name}...',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],
        );

      case WeatherStatus.error:
        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          children: [
            if (viewModel.favorites.isNotEmpty) ...[
              _FavoritesBar(
                favorites: viewModel.favorites,
                selected: viewModel.selectedLocation,
                onSelected: viewModel.selectLocation,
              ),
              const SizedBox(height: 16),
            ],
            StateFeedbackView(
              icon: Icons.cloud_off_rounded,
              title: 'Gagal Memuat Cuaca',
              message:
                  viewModel.errorMessage ??
                  'Terjadi kesalahan saat menghubungi server Open-Meteo.',
              actionLabel: 'Coba Lagi',
              onAction: viewModel.fetchWeatherForSelectedLocation,
              isError: true,
            ),
          ],
        );

      case WeatherStatus.empty:
        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          children: [
            StateFeedbackView(
              icon: Icons.inbox_rounded,
              title: 'Data Cuaca Kosong',
              message:
                  'Tidak ada data prakiraan cuaca untuk ${viewModel.selectedLocation.name}.',
              actionLabel: 'Muat Ulang',
              onAction: viewModel.fetchWeatherForSelectedLocation,
            ),
          ],
        );

      case WeatherStatus.loaded:
        final weather = viewModel.weatherData!;
        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            if (viewModel.favorites.isNotEmpty) ...[
              _FavoritesBar(
                favorites: viewModel.favorites,
                selected: viewModel.selectedLocation,
                onSelected: viewModel.selectLocation,
              ),
              const SizedBox(height: 14),
            ],
            WeatherHeroCard(
              location: viewModel.selectedLocation,
              weather: weather,
            ),
            const SizedBox(height: 16),
            WeatherMetricGrid(weather: weather),
            const SizedBox(height: 16),
            DailyForecastCard(forecasts: weather.daily),
            const SizedBox(height: 16),
            Center(
              child: Text(
                'Sumber data: Open-Meteo API • Zona waktu: ${weather.timezone}',
                style: Theme.of(context).textTheme.labelSmall,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        );
    }
  }
}

/// Bar chip horizontal untuk berpindah cepat antar lokasi favorit tersimpan.
class _FavoritesBar extends StatelessWidget {
  final List<LocationModel> favorites;
  final LocationModel selected;
  final ValueChanged<LocationModel> onSelected;

  const _FavoritesBar({
    required this.favorites,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: favorites.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final city = favorites[index];
          final isSelected = city.uniqueKey == selected.uniqueKey;
          return ChoiceChip(
            avatar: Icon(
              Icons.star_rounded,
              size: 16,
              color: isSelected
                  ? Theme.of(context).colorScheme.onSecondaryContainer
                  : Colors.amber[700],
            ),
            label: Text(city.name),
            selected: isSelected,
            onSelected: (_) => onSelected(city),
          );
        },
      ),
    );
  }
}
