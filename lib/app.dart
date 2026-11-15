// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'core/config/feature_flags.dart';
import 'core/theme/app_theme.dart';
import 'features/dictation/dictation_page.dart';

class IDictationApp extends StatelessWidget {
  const IDictationApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'iDictation',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        initialRoute: FeatureFlags.routes.first,
        routes: {
          for (final route in FeatureFlags.routes)
            route: (_) => const DictationPage(),
        },
      );
}
