// lib/app/app.dart
import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../core/services/theme_notifier.dart';   // ← NEW
import 'routes.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  SPITLostFoundApp
//
//  Root widget. Uses MaterialApp.router so GoRouter owns navigation.
//  Phase 2: Wrap with MultiProvider here for state management.
// ─────────────────────────────────────────────────────────────────────────────

class SPITLostFoundApp extends StatelessWidget {
  const SPITLostFoundApp({super.key});

  @override
  Widget build(BuildContext context) {
    // ValueListenableBuilder rebuilds MaterialApp whenever themeNotifier
    // changes — this is what makes the dark-mode toggle actually work.
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, mode, _) {
        return MaterialApp.router(
          title:                      'SPIT Lost & Found',
          debugShowCheckedModeBanner: false,

          // GoRouter handles all navigation
          routerConfig: AppRouter.router,

          // Light + dark themes from AppTheme
          theme:     AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,

          // ← FIXED: driven by ThemeNotifier instead of ThemeMode.system
          themeMode: mode,
        );
      },
    );
  }
}
