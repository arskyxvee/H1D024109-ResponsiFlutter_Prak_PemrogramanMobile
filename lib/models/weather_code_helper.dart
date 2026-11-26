import 'package:flutter/material.dart';

/// Informasi tampilan untuk setiap kode cuaca WMO dari Open-Meteo API.
class WeatherConditionInfo {
  final String label;
  final IconData icon;
  final List<Color> gradientColors;

  const WeatherConditionInfo({
    required this.label,
    required this.icon,
    required this.gradientColors,
  });
}

/// Helper untuk memetakan `weather_code` (WMO) ke deskripsi, ikon, dan gradien warna.
class WeatherCodeHelper {
  static WeatherConditionInfo getInfo(int code) {
    switch (code) {
      case 0:
        return const WeatherConditionInfo(
          label: 'Cerah',
          icon: Icons.wb_sunny_rounded,
          gradientColors: [Color(0xFF1976D2), Color(0xFF42A5F5)],
        );
      case 1:
        return const WeatherConditionInfo(
          label: 'Cerah Berawan',
          icon: Icons.wb_sunny_outlined,
          gradientColors: [Color(0xFF1E88E5), Color(0xFF64B5F6)],
        );
      case 2:
        return const WeatherConditionInfo(
          label: 'Sebagian Berawan',
          icon: Icons.cloud_queue_rounded,
          gradientColors: [Color(0xFF2E6DA4), Color(0xFF648EB5)],
        );
      case 3:
        return const WeatherConditionInfo(
          label: 'Mendung',
          icon: Icons.cloud_rounded,
          gradientColors: [Color(0xFF455A64), Color(0xFF78909C)],
        );
      case 45:
      case 48:
        return const WeatherConditionInfo(
          label: 'Berkabut',
          icon: Icons.foggy,
          gradientColors: [Color(0xFF546E7A), Color(0xFF90A4AE)],
        );
      case 51:
      case 53:
      case 55:
        return const WeatherConditionInfo(
          label: 'Gerimis',
          icon: Icons.grain_rounded,
          gradientColors: [Color(0xFF3949AB), Color(0xFF5C6BC0)],
        );
      case 56:
      case 57:
        return const WeatherConditionInfo(
          label: 'Gerimis Beku',
          icon: Icons.ac_unit_rounded,
          gradientColors: [Color(0xFF00838F), Color(0xFF4DD0E1)],
        );
      case 61:
        return const WeatherConditionInfo(
          label: 'Hujan Ringan',
          icon: Icons.water_drop_outlined,
          gradientColors: [Color(0xFF283593), Color(0xFF3F51B5)],
        );
      case 63:
        return const WeatherConditionInfo(
          label: 'Hujan Sedang',
          icon: Icons.water_drop_rounded,
          gradientColors: [Color(0xFF1A237E), Color(0xFF303F9F)],
        );
      case 65:
        return const WeatherConditionInfo(
          label: 'Hujan Lebat',
          icon: Icons.thunderstorm_outlined,
          gradientColors: [Color(0xFF1A237E), Color(0xFF283593)],
        );
      case 66:
      case 67:
        return const WeatherConditionInfo(
          label: 'Hujan Beku',
          icon: Icons.cloudy_snowing,
          gradientColors: [Color(0xFF006064), Color(0xFF0097A7)],
        );
      case 71:
      case 73:
      case 75:
      case 77:
        return const WeatherConditionInfo(
          label: 'Bersalju',
          icon: Icons.ac_unit_rounded,
          gradientColors: [Color(0xFF37474F), Color(0xFF78909C)],
        );
      case 80:
      case 81:
      case 82:
        return const WeatherConditionInfo(
          label: 'Hujan Lokal',
          icon: Icons.umbrella_rounded,
          gradientColors: [Color(0xFF1565C0), Color(0xFF283593)],
        );
      case 85:
      case 86:
        return const WeatherConditionInfo(
          label: 'Hujan Salju',
          icon: Icons.snowing,
          gradientColors: [Color(0xFF455A64), Color(0xFF90A4AE)],
        );
      case 95:
        return const WeatherConditionInfo(
          label: 'Badai Petir',
          icon: Icons.thunderstorm_rounded,
          gradientColors: [Color(0xFF263238), Color(0xFF37474F)],
        );
      case 96:
      case 99:
        return const WeatherConditionInfo(
          label: 'Badai Petir & Hujan Es',
          icon: Icons.flash_on_rounded,
          gradientColors: [Color(0xFF1C262B), Color(0xFF37474F)],
        );
      default:
        return const WeatherConditionInfo(
          label: 'Kondisi Tidak Diketahui',
          icon: Icons.wb_cloudy_rounded,
          gradientColors: [Color(0xFF1565C0), Color(0xFF42A5F5)],
        );
    }
  }
}
