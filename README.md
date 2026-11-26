# CuacaKu — Aplikasi Prakiraan Cuaca Flutter (Responsi Flutter)

- **Nama** : Atika Cinta Khaerunnisa
- **NIM** : H1D024109
- **Shift KRS** : G

Aplikasi prakiraan cuaca berbasis **Flutter (Dart)** yang menerapkan desain **Material Design 3**, arsitektur **Model-View-ViewModel (MVVM)**, manajemen state menggunakan **Provider**, penyimpanan lokal menggunakan **SharedPreferences**, serta integrasi **REST API Open-Meteo** (Weather Forecast API & Geocoding API) secara real-time.

---

## Fitur Utama

1. **Home / Weather Screen**
   - Menampilkan nama kota terpilih beserta wilayah/negara.
   - Menampilkan kondisi cuaca terkini (deskripsi, ikon, dan kode WMO `current.weather_code`).
   - Menampilkan suhu saat ini (`current.temperature_2m`) dan suhu yang dirasakan (`current.apparent_temperature`).
   - Menampilkan metrik tambahan: kelembapan udara (`current.relative_humidity_2m`), kecepatan angin (`current.wind_speed_10m`), curah hujan (`current.precipitation`), serta peluang hujan maksimum hari ini (`daily.precipitation_probability_max`).
   - Menampilkan prakiraan cuaca 7 hari ke depan lengkap dengan suhu maksimum harian (`daily.temperature_2m_max`), suhu minimum harian (`daily.temperature_2m_min`), kondisi cuaca, dan peluang hujan maksimum.
   - Mendukung *pull-to-refresh*, *quick-switch* lokasi favorit melalui bar chip, serta penanganan state **loading**, **data kosong**, dan **error**.

2. **Search / Location Screen**
   - Input pencarian kota yang melakukan request HTTP GET langsung ke **Open-Meteo Geocoding API**.
   - Menampilkan daftar hasil pencarian kota beserta koordinat dan wilayah.
   - Memilih lokasi dari hasil pencarian untuk langsung menampilkan data cuacanya pada layar utama.
   - Fitur menyimpan/menghapus lokasi favorit (ikon bintang) dan mencatat **riwayat pencarian** di penyimpanan lokal (`SharedPreferences`) sehingga tetap tersedia ketika aplikasi dibuka kembali.

---

## Struktur Aplikasi

```text
lib/
├── main.dart                          # Entry point, MultiProvider, MaterialApp & Theme
├── theme/
│   └── app_theme.dart                 # Material 3 ThemeData (Light & Dark) + Typography
├── models/
│   ├── location_model.dart            # Model data lokasi (Geocoding JSON & Local Storage)
│   ├── weather_model.dart             # Model data cuaca terkini (CurrentWeather) & harian (DailyForecast)
│   └── weather_code_helper.dart       # Pemetaan kode cuaca WMO ke label, ikon, dan gradien warna
├── services/
│   ├── open_meteo_service.dart        # HTTP GET ke Open-Meteo Forecast API & Geocoding API
│   └── local_storage_service.dart     # Penyimpanan lokal favorit, riwayat, & lokasi terakhir (SharedPreferences)
├── viewmodels/
│   ├── weather_viewmodel.dart         # State cuaca, lokasi aktif, favorit, loading/empty/error
│   └── search_viewmodel.dart          # State pencarian kota & riwayat pencarian
└── views/
    ├── home_weather_screen.dart       # Screen 1: Home / Weather Screen (StatefulWidget)
    ├── search_location_screen.dart    # Screen 2: Search / Location Screen (StatefulWidget)
    └── widgets/
        ├── weather_hero_card.dart     # Kartu utama cuaca & suhu saat ini (StatelessWidget)
        ├── weather_metric_grid.dart   # Grid responsif metrik tambahan (StatelessWidget)
        ├── daily_forecast_card.dart   # Daftar prakiraan 7 hari ke depan (StatelessWidget)
        ├── location_tile.dart         # Item lokasi dengan tombol favorit (StatelessWidget)
        └── state_feedback_view.dart   # Komponen feedback untuk kondisi empty & error (StatelessWidget)
```

---

## Penerapan Arsitektur MVVM

Aplikasi memisahkan tanggung jawab menjadi tiga lapisan utama:

1. **Model (`lib/models/` & `lib/services/`)**
   - `WeatherData`, `CurrentWeather`, `DailyForecast`, dan `LocationModel` bertanggung jawab memetakan respons JSON dari API menjadi objek Dart yang *type-safe*.
   - `OpenMeteoService` menangani komunikasi jaringan menggunakan `package:http` (metode `GET`) dengan penanganan *timeout*, *no internet*, dan error status HTTP.
   - `LocalStorageService` menyimpan daftar lokasi favorit, riwayat pencarian, dan lokasi terakhir yang dipilih dalam format JSON pada `SharedPreferences`.

2. **ViewModel (`lib/viewmodels/`)**
   - `WeatherViewModel` dan `SearchViewModel` mewarisi `ChangeNotifier` dan disediakan ke seluruh *widget tree* melalui `MultiProvider`.
   - ViewModel bertindak sebagai penghubung antara `Service` dan `View`, mengelola seluruh *business logic* serta status state (`loading`, `loaded`, `empty`, `error`), lalu memanggil `notifyListeners()` agar UI otomatis diperbarui.

3. **View (`lib/views/`)**
   - `HomeWeatherScreen` dan `SearchLocationScreen` hanya bertugas menampilkan UI berdasarkan state dari ViewModel (`Consumer` / `Consumer2`) serta meneruskan aksi pengguna (pencarian, pilih kota, toggle favorit, refresh) ke ViewModel.

---

## Implementasi REST API Open-Meteo

Seluruh data cuaca dan hasil pencarian diambil secara langsung dari Open-Meteo (tanpa data statis/hardcoded):

### 1. Weather Forecast API
- **Endpoint:** `GET https://api.open-meteo.com/v1/forecast`
- **Query Parameters:**
  - `latitude` & `longitude`: Koordinat lokasi terpilih
  - `current`: `temperature_2m,relative_humidity_2m,apparent_temperature,precipitation,weather_code,wind_speed_10m`
  - `daily`: `weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max`
  - `timezone`: `auto`

### 2. Geocoding API
- **Endpoint:** `GET https://geocoding-api.open-meteo.com/v1/search`
- **Query Parameters:** `name`, `count=15`, `language=id`, `format=json`

---

## Screenshot Aplikasi

| Home / Weather Screen | Search / Location Screen (Favorit & Riwayat) | Search / Location Screen (Hasil Pencarian) |
| :---: | :---: | :---: |
| ![Home Weather Screen](screenshots/home_weather_screen.jpg) | ![Search Saved Screen](screenshots/search_saved_screen.png) | ![Search Results Screen](screenshots/search_results_screen.png) |

---

## Cara Menjalankan Aplikasi

```bash
flutter pub get
flutter run
```

Untuk menjalankan pengujian (*unit & widget test*):

```bash
flutter test
```
