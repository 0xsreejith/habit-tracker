import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:habit_tracker/app/app.dart';
import 'package:habit_tracker/core/theme/theme_provider.dart';
import 'package:habit_tracker/services/habit_database.dart';
import 'package:provider/provider.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

Future<void> main() async {
  await SentryFlutter.init(
    (options) {
      options.dsn = const String.fromEnvironment(
        'SENTRY_DSN',
        defaultValue:
            'https://f2b8196ec4376cb4d50905fe930d35a1@o4512235713069056.ingest.us.sentry.io/4512530964611072',
      );
      options.sendDefaultPii = true;
      options.environment = const String.fromEnvironment(
        'SENTRY_ENVIRONMENT',
        defaultValue: kReleaseMode ? 'production' : 'development',
      );
      options.tracesSampleRate = kReleaseMode ? 0.1 : 1.0;
      options.replay.onErrorSampleRate = 1.0;
      options.replay.sessionSampleRate = 0.1;
    },
    appRunner: () async {
      await HabitDatabase.initialize();

      final database = HabitDatabase();
      await database.saveFirstDate();

      runApp(
        SentryWidget(
          child: MultiProvider(
            providers: [
              ChangeNotifierProvider(create: (_) => ThemeProvider()),
              ChangeNotifierProvider(create: (_) => database),
            ],
            child: const HabitTrackerApp(),
          ),
        ),
      );
    },
  );
}
