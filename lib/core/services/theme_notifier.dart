// ─────────────────────────────────────────────────────────────────────────────
//  theme_notifier.dart
//
//  A ValueNotifier<ThemeMode> that MaterialApp.router listens to so that
//  the dark-mode toggle in ProfileScreen actually changes the whole app.
//
//  Phase 2: persist the chosen mode with shared_preferences.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';

class ThemeNotifier extends ValueNotifier<ThemeMode> {
  ThemeNotifier() : super(ThemeMode.system);

  bool get isDark => value == ThemeMode.dark;

  void setDark()   => value = ThemeMode.dark;
  void setLight()  => value = ThemeMode.light;
  void setSystem() => value = ThemeMode.system;

  void toggle(bool toDark) => toDark ? setDark() : setLight();
}

/// Global singleton — access anywhere without Provider in Phase 1.
final themeNotifier = ThemeNotifier();
