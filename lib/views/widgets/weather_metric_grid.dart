import 'package:flutter/material.dart';

import '../../models/weather_model.dart';

/// Grid responsif yang menampilkan metrik cuaca tambahan:
/// kelembapan udara, kecepatan angin, curah hujan, suhu dirasakan,
/// serta peluang hujan maksimum hari ini.
class WeatherMetricGrid extends StatelessWidget {
  final WeatherData weather;

  const WeatherMetricGrid({super.key, required this.weather});

  @override
  Widget build(BuildContext context) {
    final current = weather.current;
    final metrics = [
      _MetricItem(
        icon: Icons.water_drop_rounded,
        title: 'Kelembapan',
        value: '${current.relativeHumidity2m}%',
        subtitle: 'Kelembapan relatif',
        color: const Color(0xFF0288D1),
      ),
      _MetricItem(
        icon: Icons.air_rounded,
        title: 'Kecepatan Angin',
        value: '${current.windSpeed10m.toStringAsFixed(1)} km/j',
        subtitle: 'Ketinggian 10m',
        color: const Color(0xFF00897B),
      ),
      _MetricItem(
        icon: Icons.umbrella_rounded,
        title: 'Peluang Hujan',
        value: '${weather.todayPrecipitationProbability}%',
        subtitle: 'Maksimum hari ini',
        color: const Color(0xFF3949AB),
      ),
      _MetricItem(
        icon: Icons.grain_rounded,
        title: 'Curah Hujan',
        value: '${current.precipitation.toStringAsFixed(1)} mm',
        subtitle: 'Curah hujan saat ini',
        color: const Color(0xFF5E35B1),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth >= 560 ? 4 : 2;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: metrics.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: crossAxisCount == 4 ? 1.15 : 1.55,
          ),
          itemBuilder: (context, index) {
            final item = metrics[index];
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: item.color.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(item.icon, size: 18, color: item.color),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            item.title,
                            style: Theme.of(context).textTheme.labelLarge,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.value,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.subtitle,
                          style: Theme.of(context).textTheme.labelSmall,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _MetricItem {
  final IconData icon;
  final String title;
  final String value;
  final String subtitle;
  final Color color;

  const _MetricItem({
    required this.icon,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
  });
}
