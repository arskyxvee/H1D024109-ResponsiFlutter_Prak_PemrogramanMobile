import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/weather_code_helper.dart';
import '../../models/weather_model.dart';

/// Kartu daftar prakiraan cuaca beberapa hari ke depan (`daily` Open-Meteo API).
class DailyForecastCard extends StatelessWidget {
  final List<DailyForecast> forecasts;

  const DailyForecastCard({super.key, required this.forecasts});

  static const List<String> _indonesianDays = [
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

  String _formatDayLabel(DateTime date, int index) {
    if (index == 0) return 'Hari Ini';
    final dayName = _indonesianDays[date.weekday - 1];
    final formattedDate = DateFormat('dd/MM').format(date);
    return '$dayName, $formattedDate';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.calendar_today_rounded,
                  size: 18,
                  color: colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Prakiraan ${forecasts.length} Hari Ke Depan',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 12),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: forecasts.length,
              separatorBuilder: (context, index) => Divider(
                height: 18,
                color: colorScheme.outlineVariant.withValues(alpha: 0.4),
              ),
              itemBuilder: (context, index) {
                final day = forecasts[index];
                final info = WeatherCodeHelper.getInfo(day.weatherCode);

                return Row(
                  children: [
                    SizedBox(
                      width: 88,
                      child: Text(
                        _formatDayLabel(day.date, index),
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: index == 0
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                    Icon(info.icon, size: 22, color: colorScheme.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            info.label,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: colorScheme.onSurface,
                                  fontWeight: FontWeight.w500,
                                ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Row(
                            children: [
                              Icon(
                                Icons.water_drop_outlined,
                                size: 12,
                                color: colorScheme.primary,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                '${day.precipitationProbabilityMax}%',
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${day.temperature2mMin.toStringAsFixed(0)}°',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        Text(
                          ' / ',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                        Text(
                          '${day.temperature2mMax.toStringAsFixed(0)}°C',
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
