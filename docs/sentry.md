# Sentry Setup & Developer Guide

Gridly uses [Sentry](https://sentry.io/) for crash reporting, performance tracing, navigation breadcrumbs, and session replay. This document explains how Sentry is configured in the project so developers can understand, run, and maintain it.

---

## 1. Packages

Configured in [`pubspec.yaml`](../pubspec.yaml):

- **`sentry_flutter`** — Runtime Flutter SDK for error capture, performance tracing, navigation tracking, and session replay.
- **`sentry_dart_plugin`** *(dev dependency)* — CLI plugin that uploads Dart debug symbols and source context to Sentry for deobfuscating release stack traces.

---

## 2. Runtime Configuration (`lib/main.dart`)

App startup is wrapped in `SentryFlutter.init(...)` inside [`lib/main.dart`](../lib/main.dart), and the root widget tree is wrapped with `SentryWidget`:

| Option | Value / Behavior |
| --- | --- |
| `dsn` | Read from `--dart-define=SENTRY_DSN=...` (falls back to the configured project DSN). |
| `environment` | Read from `--dart-define=SENTRY_ENVIRONMENT=...` (defaults to `production` in release mode, `development` otherwise). |
| `tracesSampleRate` | `0.1` (10%) in release mode, `1.0` (100%) in debug/profile mode. |
| `replay.onErrorSampleRate` | `1.0` (captures replay for 100% of error sessions). |
| `replay.sessionSampleRate` | `0.1` (captures replay for 10% of normal sessions). |
| `sendDefaultPii` | `true` |

---

## 3. Navigation Tracking (`lib/app/app.dart`)

`SentryNavigatorObserver` is registered in `MaterialApp.navigatorObservers` inside [`lib/app/app.dart`](../lib/app/app.dart) to automatically record route transitions as breadcrumbs and transactions.

---

## 4. Debug Symbols & Obfuscation (`pubspec.yaml` + CI)

Release builds are obfuscated with split debug info, so Sentry needs debug symbols to turn obfuscated stack traces back into readable Dart file names and line numbers.

The plugin settings live at the bottom of [`pubspec.yaml`](../pubspec.yaml):

```yaml
sentry:
  project: habit-tracker
  org: rorrim-t7
  upload_debug_symbols: true
  upload_sources: true
```

In [`.github/workflows/build-apk.yml`](../.github/workflows/build-apk.yml), the release pipeline:

1. Builds the release APK with:
   ```bash
   flutter build apk --release \
     --dart-define=SENTRY_ENVIRONMENT=production \
     --split-debug-info=build/app/outputs/symbols \
     --obfuscate
   ```
2. Uploads debug symbols if `SENTRY_AUTH_TOKEN` is set in GitHub Actions secrets:
   ```bash
   dart run sentry_dart_plugin
   ```

---

## 5. Running & Testing Locally

### Override DSN or Environment

```bash
flutter run \
  --dart-define=SENTRY_DSN=your-dsn-here \
  --dart-define=SENTRY_ENVIRONMENT=staging
```

### Upload Symbols Manually

If you build an obfuscated release APK locally and want to upload its symbols:

```bash
flutter build apk --release \
  --dart-define=SENTRY_ENVIRONMENT=production \
  --split-debug-info=build/app/outputs/symbols \
  --obfuscate

SENTRY_AUTH_TOKEN=your-auth-token dart run sentry_dart_plugin
```
