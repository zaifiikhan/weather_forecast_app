# Weather Forecast Mobile Application

A modern Flutter app that consumes a public weather REST API and displays real-time weather information, built as **Task 02 (Week 2)** of the **Devixo Solutions App Development Internship Program**.

## Student

- **Name:** Muhammad Huzaifa
- **Domain:** App Development
- **University:** Kohat University of Science & Technology (KUST)
- **Degree:** BS Computer Science (2022 - 2026)

## Features

- Search weather by city name
- Displays temperature, humidity, wind speed, weather condition and weather icon
- Feels-like temperature and air pressure
- Hourly forecast (next 24 hours)
- 7-day forecast
- Loading indicator while fetching data
- Error handling for invalid city names and network problems (with retry)
- **Bonus:** Recently searched cities saved with Shared Preferences (local storage)
- Background gradient changes with weather condition and day/night
- Pull down to refresh
- Clean, responsive UI

## Technologies Used

- Flutter, Dart
- REST API (Open-Meteo Geocoding + Forecast APIs - free, no API key required)
- `http` package for API calls
- `shared_preferences` package for local storage
- Android Studio, Git & GitHub

## Project Structure

```
lib/
  main.dart
  models/weather.dart            <- CityResult, WeatherData models
  services/weather_service.dart  <- REST API calls (http package)
  services/recent_cities_service.dart <- Shared Preferences storage
  utils/weather_codes.dart       <- WMO code -> label / icon / gradient
  screens/home_screen.dart       <- search + weather UI
  widgets/ (stat_card, hourly_strip, daily_list)
  theme/app_theme.dart
```

## Installation / Run Instructions

1. Make sure Flutter is installed and `flutter doctor` shows the Android toolchain.
2. Clone this repository (or copy the project files into a Flutter project folder).
3. Run `flutter pub get`
4. Connect an Android phone (USB debugging ON) or start an emulator.
5. Run `flutter run`
6. To build the APK: `flutter build apk --release`
   The APK is created at `build/app/outputs/flutter-apk/app-release.apk`

> Note: The app needs internet access. The Android manifest must contain
> `<uses-permission android:name="android.permission.INTERNET"/>`.

## Screenshots

| Home (Islamabad) | Search Result | Hourly + 7-Day |
|---|---|---|
| <img src="screenshots/home.png" width="220"> | <img src="screenshots/search.png" width="220"> | <img src="screenshots/forecast.png" width="220"> |

| Recent Searches | Error Handling |
|---|---|
| <img src="screenshots/recent.png" width="220"> | <img src="screenshots/error.png" width="220"> |
