/// Model data untuk lokasi hasil Open-Meteo Geocoding API
/// sekaligus digunakan untuk penyimpanan lokal (favorit & riwayat).
class LocationModel {
  final int id;
  final String name;
  final double latitude;
  final double longitude;
  final String country;
  final String countryCode;
  final String admin1;

  const LocationModel({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    this.country = '',
    this.countryCode = '',
    this.admin1 = '',
  });

  /// Lokasi awal default saat pertama kali aplikasi dibuka (belum ada data lokal).
  /// Data cuacanya tetap diambil langsung secara real-time dari Open-Meteo API.
  static const LocationModel defaultLocation = LocationModel(
    id: 1630328,
    name: 'Purwokerto',
    latitude: -7.4242,
    longitude: 109.2396,
    country: 'Indonesia',
    countryCode: 'ID',
    admin1: 'Jawa Tengah',
  );

  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? 'Tidak Diketahui',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      country: (json['country'] as String?) ?? '',
      countryCode: (json['country_code'] as String?) ?? '',
      admin1: (json['admin1'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'latitude': latitude,
      'longitude': longitude,
      'country': country,
      'country_code': countryCode,
      'admin1': admin1,
    };
  }

  /// Menampilkan subjudul lokasi berupa provinsi/wilayah dan negara.
  String get subtitle {
    final parts = <String>[];
    if (admin1.isNotEmpty) parts.add(admin1);
    if (country.isNotEmpty) parts.add(country);
    return parts.isEmpty
        ? '${latitude.toStringAsFixed(2)}, ${longitude.toStringAsFixed(2)}'
        : parts.join(', ');
  }

  /// Kunci unik lokasi berdasarkan id atau koordinat.
  String get uniqueKey => id != 0
      ? 'id_$id'
      : '${latitude.toStringAsFixed(4)}_${longitude.toStringAsFixed(4)}';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LocationModel && other.uniqueKey == uniqueKey;
  }

  @override
  int get hashCode => uniqueKey.hashCode;
}
