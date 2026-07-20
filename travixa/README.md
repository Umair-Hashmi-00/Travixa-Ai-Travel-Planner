# Travixa

AI-powered travel planning app built with Flutter. Travixa turns a destination, budget, travel dates, and interests into a complete day-by-day itinerary — with hotel and flight recommendations, weather-aware planning, and a built-in expense tracker.

![Flutter](https://img.shields.io/badge/Flutter-3.4%2B-blue) ![Architecture](https://img.shields.io/badge/architecture-Clean%20Architecture-informational) ![State](https://img.shields.io/badge/state-Riverpod-purple)

---

## ✨ Features implemented in this build

| Area | Status |
|---|---|
| Splash screen (animated) | ✅ |
| Onboarding (3 pages, skip/get started) | ✅ |
| Auth — email/password, Google, Apple, Guest, forgot password, profile setup | ✅ (Firebase Auth) |
| Home — search bar, weather widget, popular destinations, AI planner banner | ✅ |
| AI Trip Planner — destination/budget/dates/travelers/interests/style form | ✅ |
| Itinerary generation — day-by-day plan, budget breakdown, weather-aware activity swaps | ✅ (rule-based engine, LLM-swappable) |
| Trip History — saved trips, swipe to delete | ✅ (Hive) |
| Hotels — paginated list, pull-to-refresh, infinite scroll | ✅ (mock data source, real API-ready) |
| Expense Tracker — add/delete, category pie chart | ✅ (Hive) |
| Favorites, Settings (theme), Emergency, Profile | ✅ |
| Dark / Light mode (Material 3) | ✅ |
| Offline-aware weather (cached fallback) | ✅ |
| Flights, Maps screen, full push notifications, localization strings | 🚧 scaffolded, not yet implemented — see [Roadmap](#roadmap) |

This is a genuinely large app (the original spec lists 18 feature areas plus 7 external API integrations). Rather than hand-wave placeholder files for all of it, this build focuses on a **working, wired-up vertical slice** of every architectural layer — auth, AI planning, hotels, weather, expenses, persistence, theming, routing — done properly, so the remaining feature screens can be added following the exact same pattern.

---

## 🏗 Architecture

Clean Architecture, feature-first:

```
lib/
  core/
    config/       # env loading, GoRouter setup, Firebase options
    constants/    # app-wide constants
    theme/        # colors, typography, ThemeData
    network/      # Dio client, exception mapping
    services/     # Hive local storage, connectivity
    di/           # GetIt service locator
    widgets/      # shared buttons, text fields, empty/error/loading states, nav shell
  features/
    <feature>/
      data/           # repository implementations, data sources
      domain/         # entities, repository interfaces
      presentation/
        screens/
        widgets/
        providers/    # Riverpod controllers/providers
  main.dart
```

**Why this split:** `domain` never imports Flutter or Firebase — it's pure Dart, so business logic (e.g. the itinerary generator, budget math) is unit-testable without a widget test harness. `presentation` only talks to `domain` interfaces, never to `data` implementations directly, which is what makes swapping the itinerary engine for a real LLM call, or Booking.com's mock hotels for the real API, a one-file change (see inline comments in `planner_repository_impl.dart` and `hotel_repository_impl.dart`).

- **State management:** Riverpod (`StateNotifierProvider` for controllers, `FutureProvider`/`StreamProvider` for async reads)
- **Routing:** GoRouter with a `StatefulShellRoute` for the bottom-nav tabs (Home / Planner / Trips / Profile), so each tab keeps its own back-stack
- **Local storage:** Hive (trips, favorites, expenses, settings, generic TTL cache for weather)
- **DI:** GetIt, wired once in `core/di/service_locator.dart`
- **Networking:** Dio with pretty-logging and a shared `NetworkExceptions` mapper so every repository surfaces the same failure vocabulary (no connection / timeout / 401 / 404 / server error) to the UI

---

## 🎨 Design direction

Deep-teal/charcoal surfaces with a warm gold accent (`AppColors` in `core/theme/`), Material 3, Poppins typography. This palette was chosen over a generic travel-app blue for contrast and to differentiate the brand, while keeping WCAG-friendly contrast for text and buttons. The login/register screens follow a night-sky hero layout (gradient background, glowing accent, floating card-style inputs).

### Adding the Poppins font
Font files aren't bundled in this repo. To enable Poppins:
1. Download **Poppins** (Regular/Medium/SemiBold/Bold) from [Google Fonts](https://fonts.google.com/specimen/Poppins).
2. Drop the `.ttf` files into `assets/fonts/`.
3. Uncomment the `fonts:` block in `pubspec.yaml`.
4. Run `flutter pub get`.

Until then, the app falls back to the platform default font — it still builds and runs.

---

## 🚀 Getting started

### Prerequisites
- Flutter 3.4+ (`flutter --version`)
- A Firebase project (for Auth/Firestore/Storage/FCM)
- API keys for the services you want live (see below) — everything else degrades gracefully to mock/offline behavior

### 1. Install dependencies
```bash
flutter pub get
```

### 2. Environment variables
```bash
cp .env.example .env
```
Fill in `.env` with your keys. Nothing crashes if a key is blank — repositories fall back to mock data (hotels) or return a clear "not configured" failure the UI already handles (flights, places).

### 3. Firebase setup
```bash
dart pub global activate flutterfire_cli
flutterfire configure
```
This generates a real `lib/core/config/firebase_options.dart` (replacing the `.env`-driven placeholder shipped here) and the native config files:
- `android/app/google-services.json`
- `ios/Runner/GoogleService-Info.plist`

Enable in the Firebase console: **Authentication** (Email/Password, Google, Apple, Anonymous), **Cloud Firestore**, **Storage**, **Cloud Messaging**.

### 4. Google Maps / Places setup
- Get a key from [Google Cloud Console](https://console.cloud.google.com/) with **Maps SDK for Android/iOS**, **Places API**, and **Directions API** enabled.
- Android: add the key to `android/app/src/main/AndroidManifest.xml` under `<meta-data android:name="com.google.android.geo.API_KEY" .../>`.
- iOS: add it to `ios/Runner/AppDelegate.swift` via `GMSServices.provideAPIKey(...)`.
- Put the same key in `.env` as `GOOGLE_PLACES_API_KEY` / `GOOGLE_DIRECTIONS_API_KEY`.

### 5. OpenWeather setup
- Create a free key at [openweathermap.org/api](https://openweathermap.org/api).
- Set `OPENWEATHER_API_KEY` in `.env`.

### 6. Run the app
```bash
flutter run
```

### 7. Building
```bash
flutter build apk --release      # Android APK
flutter build appbundle --release # Android AAB (Play Store)
flutter build ipa --release       # iOS (Xcode required)
```

---

## 🧪 Testing
```bash
flutter test
```
See `test/` for the starting unit test — the itinerary budget math in `PlannerRepositoryImpl` is a good next target since it's pure logic with no Firebase/network dependency.

---

## 🗺 Roadmap
Screens/integrations scaffolded in the architecture but not yet built out in this pass:
- Flights search (Amadeus Self-Service API) — `features/flights/`
- Full-screen Google Map with route/attraction pins — `features/maps/`
- Push notifications (FCM) wiring for trip reminders/price drops
- Real LLM-generated itineraries (swap `PlannerRepositoryImpl.generateItinerary`)
- Real Booking.com/RapidAPI hotel integration (swap `HotelRepositoryImpl`)
- Localization (`.arb` files + `flutter_localizations` — dependency is already included)
- Widget/unit test coverage across repositories and controllers

---

## 📄 License
Proprietary — © Travixa. All rights reserved.
