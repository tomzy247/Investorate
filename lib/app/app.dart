import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers.dart';
import 'router.dart';
import 'theme.dart';

class MetricsApp extends ConsumerWidget {
  const MetricsApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'METRICS',
      debugShowCheckedModeBanner: false,
      theme: buildMetricsTheme(
        brightness: Brightness.light,
        textScale: settings.textScale,
      ),
      darkTheme: buildMetricsTheme(
        brightness: Brightness.dark,
        textScale: settings.textScale,
      ),
      themeMode: settings.themeMode,
      routerConfig: router,
    );
  }
}
