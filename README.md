# Gridly

**Gridly** is an offline-first mobile habit tracker built with Flutter. It pairs a simple daily habit checklist with a GitHub-style activity heatmap so you can build consistency and visualize your progress over time—with all data stored locally on your device.

> **Project Status:** Gridly started as a personal hobby project, but it is engineered with **production-ready** practices—automated CI/CD, signed & obfuscated release builds, and Sentry error/performance monitoring—with more production tooling on the roadmap.

---

## What It Does & Who It's For

- **What it is:** A lightweight, distraction-free habit tracker that tracks daily completions and visualizes your streaks on a scrollable 5-level green activity heatmap.
- **Who uses it:** Anyone who wants a fast, private, zero-account, offline-first habit tracker on mobile—no sign-ups, no cloud sync required, and no clutter.

---

## Features

- **Habit Management:** Create, rename, and delete habits with confirmation dialogs and empty-input validation.
- **Daily Completion Tracking:** Tap any habit tile or its checkbox to mark it complete for the day, with strikethrough and green highlight feedback.
- **Activity Heatmap:** Scrollable calendar heatmap (`flutter_heatmap_calendar`) starting from your first launch date, shading each day across five green intensity levels based on completed habits.
- **Theme Support:** Follows system theme by default and lets you toggle between light and dark modes from the app drawer, persisted via `shared_preferences`.
- **Offline-First Local Storage:** Powered by Isar for fast, zero-network-dependency persistence of habits, completion dates, and app settings.
- **Error & Performance Monitoring:** Integrated with **Sentry** (`sentry_flutter`) for crash reporting, performance tracing, navigation breadcrumbs, and session replay.
- **Custom Branding:** Configured launcher icon and Android 12+ native splash screen.

---

## Platform Support

This project targets **mobile platforms** (primarily Android, with iOS project files included). Web is not supported—`isar` is used for native local persistence and `flutter_native_splash` has `web: false`.

---

## Tech Stack & Tools

| Category | Packages / Tools |
| --- | --- |
| Framework | Flutter & Dart (`sdk: ^3.10.7`) |
| State Management | `provider` |
| Local Database | `isar`, `isar_flutter_libs`, `path_provider` |
| Preferences | `shared_preferences` |
| UI & Visualization | `material_ui`, `cupertino_ui`, `flutter_heatmap_calendar` |
| Monitoring & Observability | `sentry_flutter`, `sentry_dart_plugin` ([Sentry Docs](docs/sentry.md)) |
| Dependency Management | GitHub Dependabot ([Dependabot Docs](docs/dependabot.md)) |
| CI/CD | GitHub Actions ([`.github/workflows/build-apk.yml`](.github/workflows/build-apk.yml)) |
| Code Generation & Tooling | `build_runner`, `isar_generator`, `flutter_lints`, `flutter_launcher_icons`, `flutter_native_splash` |

---

## Production-Readiness Roadmap

Even though Gridly is a hobby project, the goal is to maintain a full production workflow. Planned additions include:

- [x] **Sentry** — Crash reporting, performance tracing, session replay, and automated debug symbol upload ([read the Sentry developer guide](docs/sentry.md))
- [x] **GitHub Actions CI/CD** — Formatting, static analysis, widget tests, and signed/obfuscated release APK builds
- [x] **Dependabot** — Automated dependency and GitHub Actions version updates ([read the Dependabot developer guide](docs/dependabot.md))
- [ ] **Mocktail** — Clean unit and widget test mocking
- [ ] **Maestro** — End-to-end mobile UI testing flows
- [ ] **Shorebird** — Over-the-air (OTA) Code Push updates

---

## Developer Documentation

- **[Sentry Setup & Developer Guide](docs/sentry.md)** — How Sentry is initialized, configured for environments/sampling/replays, and wired into CI for debug symbol uploads.
- **[Dependabot Setup & Developer Guide](docs/dependabot.md)** — Why Dependabot is used, how `pub`, `github-actions`, and `gradle` updates are configured, and how to enable security alerts in GitHub settings.

---

## Project Structure

```text
lib/
├── app/
│   └── app.dart                        # Root MaterialApp with theme, SentryNavigatorObserver & HomePage
├── core/
│   └── theme/
│       ├── dark_mode.dart              # Dark ThemeData configuration
│       ├── light_mode.dart             # Light ThemeData configuration
│       └── theme_provider.dart         # ThemeMode state & SharedPreferences persistence
├── features/
│   └── habits/
│       ├── models/
│       │   ├── app_settings.dart       # Isar collection for firstLaunchDate
│       │   └── habit.dart              # Isar collection for Habit & completedDays
│       └── presentation/
│           ├── pages/
│           │   └── home_page.dart      # Main screen with heatmap, habit list & dialogs
│           └── widgets/
│               ├── app_drawer.dart     # Drawer with dark mode CupertinoSwitch
│               ├── my_habit_tile.dart  # Habit list tile with checkbox & edit/delete menu
│               └── my_heat_map.dart    # Scrollable activity heatmap widget
├── services/
│   └── habit_database.dart             # Isar initialization, CRUD & heatmap dataset logic
└── main.dart                           # Entry point, SentryFlutter.init & MultiProvider setup
```

---

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart `^3.10.7`)
- Android Studio / Android SDK (or Xcode for iOS)

### Installation & Run

1. Clone the repository and install dependencies:

   ```bash
   flutter pub get
   ```

2. *(Optional)* Regenerate Isar `.g.dart` files if you modify `Habit` or `AppSettings`:

   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

3. Run the app on a connected device or emulator:

   ```bash
   flutter run
   ```

---

## Code Quality & Testing

Run formatting, static analysis, and widget tests before committing:

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

---

## Android Release Build

### Local Signing Setup

1. Copy `android/key.properties.example` to `android/key.properties` and fill in your keystore credentials.
2. Place your keystore file at `android/app/upload-keystore.jks`.
3. Keep `android/key.properties` and `android/app/upload-keystore.jks` out of version control.

Expected layout:

```text
android/
├── key.properties
└── app/
    └── upload-keystore.jks
```

### Build Release APK

```bash
flutter clean
flutter pub get
flutter build apk --release \
  --dart-define=SENTRY_ENVIRONMENT=production \
  --split-debug-info=build/app/outputs/symbols \
  --obfuscate
```

---

## CI/CD

GitHub Actions workflow: [`.github/workflows/build-apk.yml`](.github/workflows/build-apk.yml)

- **Triggers:** Pushes and pull requests to `main`, plus manual `workflow_dispatch`.
- **Checks (all runs):** Sets up Java 17 and Flutter (`stable`), installs dependencies, and runs `dart format`, `flutter analyze`, and `flutter test`.
- **Release APK (on `main` pushes / manual runs):** Decodes signing secrets (`ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`), builds an obfuscated `app-release.apk` with split debug symbols, uploads debug symbols to Sentry via `sentry_dart_plugin` (when `SENTRY_AUTH_TOKEN` is set), uploads `app-release-apk` (14-day retention), and cleans up signing files.

---

## Contributing

1. Branch from `develop`.
2. Use clear, conventional commit messages.
3. Ensure `dart format`, `flutter analyze`, and `flutter test` pass before opening a pull request.

---

## License

This project is licensed under the MIT License. See [`LICENSE`](LICENSE) for details.
