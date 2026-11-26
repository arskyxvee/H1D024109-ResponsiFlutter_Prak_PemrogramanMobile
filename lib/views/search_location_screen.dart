import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/location_model.dart';
import '../viewmodels/search_viewmodel.dart';
import '../viewmodels/weather_viewmodel.dart';
import 'widgets/location_tile.dart';
import 'widgets/state_feedback_view.dart';

/// Screen 2: Search / Location Screen
/// Menyediakan pencarian kota berbasis Open-Meteo Geocoding API,
/// daftar hasil pencarian, lokasi favorit, dan riwayat pencarian lokal.
class SearchLocationScreen extends StatefulWidget {
  const SearchLocationScreen({super.key});

  @override
  State<SearchLocationScreen> createState() => _SearchLocationScreenState();
}

class _SearchLocationScreenState extends State<SearchLocationScreen> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final searchVm = context.read<SearchViewModel>();
      searchVm.clearSearch();
      searchVm.loadHistory();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    setState(() {});
    if (value.trim().isEmpty) {
      context.read<SearchViewModel>().clearSearch();
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 450), () {
      if (!mounted) return;
      context.read<SearchViewModel>().searchCities(value);
    });
  }

  void _submitSearch() {
    _debounce?.cancel();
    context.read<SearchViewModel>().searchCities(_controller.text);
  }

  Future<void> _selectCity(LocationModel location) async {
    final searchVm = context.read<SearchViewModel>();
    final weatherVm = context.read<WeatherViewModel>();

    await searchVm.addToHistory(location);
    unawaited(weatherVm.selectLocation(location));

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cari Lokasi')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        textInputAction: TextInputAction.search,
                        onChanged: _onQueryChanged,
                        onSubmitted: (_) => _submitSearch(),
                        decoration: InputDecoration(
                          hintText: 'Cari nama kota (mis. Bandung, Tokyo)...',
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: _controller.text.isNotEmpty
                              ? IconButton(
                                  tooltip: 'Bersihkan pencarian',
                                  onPressed: () {
                                    _controller.clear();
                                    _debounce?.cancel();
                                    context
                                        .read<SearchViewModel>()
                                        .clearSearch();
                                    setState(() {});
                                  },
                                  icon: const Icon(Icons.close_rounded),
                                )
                              : null,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    FilledButton(
                      onPressed: _submitSearch,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 16,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text('Cari'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Consumer2<SearchViewModel, WeatherViewModel>(
                  builder: (context, searchVm, weatherVm, _) {
                    return _buildContent(context, searchVm, weatherVm);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    SearchViewModel searchVm,
    WeatherViewModel weatherVm,
  ) {
    switch (searchVm.status) {
      case SearchStatus.loading:
        return const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 14),
              Text('Mencari lokasi di Open-Meteo...'),
            ],
          ),
        );

      case SearchStatus.error:
        return StateFeedbackView(
          icon: Icons.wifi_off_rounded,
          title: 'Pencarian Gagal',
          message:
              searchVm.errorMessage ??
              'Tidak dapat menghubungi layanan pencarian lokasi.',
          actionLabel: 'Coba Lagi',
          onAction: _submitSearch,
          isError: true,
        );

      case SearchStatus.empty:
        return StateFeedbackView(
          icon: Icons.location_off_rounded,
          title: 'Kota Tidak Ditemukan',
          message:
              'Tidak ada lokasi yang cocok dengan "${searchVm.query}". Coba kata kunci lain.',
        );

      case SearchStatus.loaded:
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          itemCount: searchVm.results.length,
          separatorBuilder: (context, index) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final city = searchVm.results[index];
            return LocationTile(
              location: city,
              isFavorite: weatherVm.isFavorite(city),
              onTap: () => _selectCity(city),
              onToggleFavorite: () => weatherVm.toggleFavorite(city),
            );
          },
        );

      case SearchStatus.idle:
        return _buildSavedLocations(context, searchVm, weatherVm);
    }
  }

  Widget _buildSavedLocations(
    BuildContext context,
    SearchViewModel searchVm,
    WeatherViewModel weatherVm,
  ) {
    final favorites = weatherVm.favorites;
    final history = searchVm.history;

    if (favorites.isEmpty && history.isEmpty) {
      return const StateFeedbackView(
        icon: Icons.travel_explore_rounded,
        title: 'Cari Kota Favoritmu',
        message:
            'Ketik nama kota di kolom pencarian di atas untuk melihat informasi cuaca dan menyimpannya ke favorit.',
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        if (favorites.isNotEmpty) ...[
          _SectionHeader(
            icon: Icons.star_rounded,
            iconColor: Colors.amber[700],
            title: 'Lokasi Favorit (${favorites.length})',
          ),
          const SizedBox(height: 10),
          ...favorites.map(
            (city) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: LocationTile(
                location: city,
                isFavorite: true,
                leadingIcon: Icons.star_rounded,
                onTap: () => _selectCity(city),
                onToggleFavorite: () => weatherVm.toggleFavorite(city),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (history.isNotEmpty) ...[
          _SectionHeader(
            icon: Icons.history_rounded,
            title: 'Riwayat Pencarian',
            trailing: TextButton(
              onPressed: searchVm.clearHistory,
              child: const Text('Hapus Semua'),
            ),
          ),
          const SizedBox(height: 10),
          ...history.map(
            (city) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: LocationTile(
                location: city,
                isFavorite: weatherVm.isFavorite(city),
                leadingIcon: Icons.history_rounded,
                onTap: () => _selectCity(city),
                onToggleFavorite: () => weatherVm.toggleFavorite(city),
                onDelete: () => searchVm.removeFromHistory(city),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String title;
  final Widget? trailing;

  const _SectionHeader({
    required this.icon,
    required this.title,
    this.iconColor,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: iconColor ?? Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
        ?trailing,
      ],
    );
  }
}
