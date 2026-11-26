import 'package:flutter/material.dart';

import '../../models/location_model.dart';

/// Tile reusable untuk menampilkan satu lokasi kota beserta tombol favorit.
class LocationTile extends StatelessWidget {
  final LocationModel location;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;
  final VoidCallback? onDelete;
  final IconData leadingIcon;

  const LocationTile({
    super.key,
    required this.location,
    required this.isFavorite,
    required this.onTap,
    required this.onToggleFavorite,
    this.onDelete,
    this.leadingIcon = Icons.location_city_rounded,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer.withValues(alpha: 0.65),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            leadingIcon,
            size: 20,
            color: colorScheme.onPrimaryContainer,
          ),
        ),
        title: Text(
          location.name,
          style: Theme.of(context).textTheme.titleMedium,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '${location.subtitle} • (${location.latitude.toStringAsFixed(2)}, ${location.longitude.toStringAsFixed(2)})',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12.5),
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: isFavorite ? 'Hapus dari favorit' : 'Simpan ke favorit',
              onPressed: onToggleFavorite,
              icon: Icon(
                isFavorite
                    ? Icons.star_rounded
                    : Icons.star_outline_rounded,
                color: isFavorite ? Colors.amber[700] : colorScheme.outline,
              ),
            ),
            if (onDelete != null)
              IconButton(
                tooltip: 'Hapus dari riwayat',
                onPressed: onDelete,
                icon: Icon(
                  Icons.close_rounded,
                  size: 20,
                  color: colorScheme.outline,
                ),
              ),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}
