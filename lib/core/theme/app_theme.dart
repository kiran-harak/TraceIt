import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants/app_colors.dart';

/// Provides [lightTheme] and [darkTheme] for MaterialApp.
///
/// All component themes are extracted into private static methods so
/// the core [_build] method stays readable.  Widget classes do NOT
/// belong in this file – keep helpers in their own files.
class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme => _build(isDark: false);
  static ThemeData get darkTheme  => _build(isDark: true);

  // ── Core builder ─────────────────────────────────────────────────────────────
  static ThemeData _build({required bool isDark}) {
    final brightness = isDark ? Brightness.dark : Brightness.light;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: brightness,
      ).copyWith(
        primary:          isDark ? AppColors.primaryLight  : AppColors.primary,
        onPrimary:        AppColors.textInverse,
        secondary:        AppColors.lostColor,
        tertiary:         AppColors.foundColor,
        surface:          isDark ? AppColors.surfaceDark   : AppColors.surfaceLight,
        onSurface:        isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
        surfaceContainer: isDark ? AppColors.bgDark        : AppColors.bgLight,
        error:            AppColors.error,
        onError:          AppColors.textInverse,
      ),
      scaffoldBackgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
      // Component themes
      appBarTheme:              _appBarTheme(isDark),
      cardTheme:                _cardTheme(isDark),
      navigationBarTheme:       _navigationBarTheme(isDark),
      floatingActionButtonTheme: _fabTheme(),
      elevatedButtonTheme:      _elevatedButtonTheme(),
      outlinedButtonTheme:      _outlinedButtonTheme(isDark),
      textButtonTheme:          _textButtonTheme(isDark),
      inputDecorationTheme:     _inputDecorationTheme(isDark),
      chipTheme:                _chipTheme(isDark),
      dialogTheme:              _dialogTheme(isDark),
      bottomSheetTheme:         _bottomSheetTheme(isDark),
      snackBarTheme:            _snackBarTheme(isDark),
      switchTheme:              _switchTheme(isDark),
      checkboxTheme:            _checkboxTheme(),
      radioTheme:               _radioTheme(),
      progressIndicatorTheme:   _progressIndicatorTheme(isDark),
      scrollbarTheme:           _scrollbarTheme(isDark),
      listTileTheme:            _listTileTheme(isDark),
      dividerTheme: DividerThemeData(
        color:     isDark ? AppColors.dividerDark : AppColors.dividerLight,
        thickness: 1,
        space:     1,
      ),
      iconTheme: IconThemeData(
        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
        size: 22,
      ),
      textTheme: _textTheme(isDark),
    );
  }

  // ── AppBar ────────────────────────────────────────────────────────────────────
  static AppBarTheme _appBarTheme(bool isDark) => AppBarTheme(
    backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
    foregroundColor: isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
    elevation: 0,
    scrolledUnderElevation: 0.5,
    surfaceTintColor: Colors.transparent,
    centerTitle: false,
    systemOverlayStyle: isDark
        ? SystemUiOverlayStyle.light.copyWith(
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: AppColors.surfaceDark,
          )
        : SystemUiOverlayStyle.dark.copyWith(
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: AppColors.surfaceLight,
          ),
    titleTextStyle: TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.3,
      color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
    ),
    iconTheme: IconThemeData(
      color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
      size: 22,
    ),
  );

  // ── Card ──────────────────────────────────────────────────────────────────────
  static CardThemeData _cardTheme(bool isDark) => CardThemeData(
    color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(
        color: isDark
            ? AppColors.borderDark.withOpacity(0.5)
            : AppColors.borderLight.withOpacity(0.7),
        width: 1,
      ),
    ),
    clipBehavior: Clip.antiAliasWithSaveLayer,
  );

  // ── Navigation bar ────────────────────────────────────────────────────────────
  static NavigationBarThemeData _navigationBarTheme(bool isDark) {
    final activeColor   = isDark ? AppColors.primaryLight     : AppColors.primary;
    final inactiveColor = isDark ? AppColors.textTertiaryDark : AppColors.textTertiary;
    return NavigationBarThemeData(
      backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
      surfaceTintColor: Colors.transparent,
      shadowColor: isDark
          ? Colors.black.withOpacity(0.4)
          : Colors.black.withOpacity(0.06),
      elevation: 0,
      height: 64,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      indicatorColor: activeColor.withOpacity(isDark ? 0.18 : 0.12),
      indicatorShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final isSelected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: isSelected ? activeColor : inactiveColor,
          size: 22,
        );
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final isSelected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 11,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          color: isSelected ? activeColor : inactiveColor,
          letterSpacing: 0.2,
        );
      }),
    );
  }

  // ── FAB ───────────────────────────────────────────────────────────────────────
  static FloatingActionButtonThemeData _fabTheme() =>
      FloatingActionButtonThemeData(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textInverse,
        elevation: 6,
        highlightElevation: 10,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      );

  // ── Elevated button ───────────────────────────────────────────────────────────
  static ElevatedButtonThemeData _elevatedButtonTheme() =>
      ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.textInverse,
          disabledBackgroundColor: AppColors.primary.withOpacity(0.40),
          disabledForegroundColor: AppColors.textInverse.withOpacity(0.60),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
      );

  // ── Outlined button ───────────────────────────────────────────────────────────
  static OutlinedButtonThemeData _outlinedButtonTheme(bool isDark) {
    final color = isDark ? AppColors.primaryLight : AppColors.primary;
    return OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        side: BorderSide(color: color, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.3,
        ),
      ),
    );
  }

  // ── Text button ───────────────────────────────────────────────────────────────
  static TextButtonThemeData _textButtonTheme(bool isDark) =>
      TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: isDark ? AppColors.primaryLight : AppColors.primary,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      );

  // ── Input decoration ──────────────────────────────────────────────────────────
  static InputDecorationTheme _inputDecorationTheme(bool isDark) {
    final fill   = isDark ? AppColors.surface2Dark     : AppColors.surface2Light;
    final border = isDark ? AppColors.borderDark       : AppColors.borderLight;
    final active = isDark ? AppColors.primaryLight     : AppColors.primary;
    final hint   = isDark ? AppColors.textTertiaryDark : AppColors.textTertiary;

    final baseShape = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: border.withOpacity(0.6), width: 1),
    );

    return InputDecorationTheme(
      filled: true,
      fillColor: fill,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: baseShape,
      enabledBorder: baseShape,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: active, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error, width: 1.5),
      ),
      hintStyle: TextStyle(
        color: hint, fontSize: 14, fontWeight: FontWeight.w400,
      ),
      errorStyle: const TextStyle(
        color: AppColors.error, fontSize: 11, fontWeight: FontWeight.w500,
      ),
      labelStyle: TextStyle(
        color: hint, fontSize: 14, fontWeight: FontWeight.w500,
      ),
      floatingLabelStyle: TextStyle(
        color: active, fontSize: 12, fontWeight: FontWeight.w600,
      ),
    );
  }

  // ── Chip ──────────────────────────────────────────────────────────────────────
  static ChipThemeData _chipTheme(bool isDark) => ChipThemeData(
    backgroundColor:  isDark ? AppColors.surface2Dark  : AppColors.surface2Light,
    selectedColor:   (isDark ? AppColors.primaryLight  : AppColors.primary).withOpacity(0.14),
    disabledColor:   (isDark ? AppColors.surface2Dark  : AppColors.surface2Light).withOpacity(0.5),
    labelStyle: TextStyle(
      fontSize: 12, fontWeight: FontWeight.w500,
      color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
    ),
    secondaryLabelStyle: TextStyle(
      fontSize: 12, fontWeight: FontWeight.w600,
      color: isDark ? AppColors.primaryLight : AppColors.primary,
    ),
    side: BorderSide(
      color: isDark ? AppColors.borderDark : AppColors.borderLight, width: 1,
    ),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    showCheckmark: false,
  );

  // ── Dialog ────────────────────────────────────────────────────────────────────
  static DialogThemeData _dialogTheme(bool isDark) => DialogThemeData(
    backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    titleTextStyle: TextStyle(
      fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: -0.2,
      color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
    ),
    contentTextStyle: TextStyle(
      fontSize: 14, fontWeight: FontWeight.w400, height: 1.55,
      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
    ),
  );

  // ── Bottom sheet ──────────────────────────────────────────────────────────────
  static BottomSheetThemeData _bottomSheetTheme(bool isDark) =>
      BottomSheetThemeData(
        backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        dragHandleColor: isDark
            ? AppColors.borderDark.withOpacity(0.6)
            : AppColors.borderLight,
        dragHandleSize: const Size(40, 4),
        showDragHandle: true,
        clipBehavior: Clip.antiAliasWithSaveLayer,
      );

  // ── Snack bar ─────────────────────────────────────────────────────────────────
  static SnackBarThemeData _snackBarTheme(bool isDark) => SnackBarThemeData(
    backgroundColor: isDark ? AppColors.surface2Dark : AppColors.textPrimary,
    contentTextStyle: const TextStyle(
      fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textInverse,
    ),
    actionTextColor: AppColors.primaryLight,
    elevation: 4,
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
  );

  // ── Switch ────────────────────────────────────────────────────────────────────
  static SwitchThemeData _switchTheme(bool isDark) => SwitchThemeData(
    thumbColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) return AppColors.textInverse;
      return isDark ? AppColors.textTertiaryDark : AppColors.textTertiary;
    }),
    trackColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return isDark ? AppColors.primaryLight : AppColors.primary;
      }
      return isDark
          ? AppColors.borderDark.withOpacity(0.4)
          : AppColors.borderLight;
    }),
    trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
  );

  // ── Checkbox ──────────────────────────────────────────────────────────────────
  static CheckboxThemeData _checkboxTheme() => CheckboxThemeData(
    fillColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) return AppColors.primary;
      return Colors.transparent;
    }),
    checkColor: WidgetStateProperty.all(AppColors.textInverse),
    side: const BorderSide(color: AppColors.borderLight, width: 1.5),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
  );

  // ── Radio ─────────────────────────────────────────────────────────────────────
  static RadioThemeData _radioTheme() => RadioThemeData(
    fillColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) return AppColors.primary;
      return AppColors.borderLight;
    }),
  );

  // ── Progress indicator ────────────────────────────────────────────────────────
  static ProgressIndicatorThemeData _progressIndicatorTheme(bool isDark) =>
      ProgressIndicatorThemeData(
        color:            isDark ? AppColors.primaryLight  : AppColors.primary,
        linearTrackColor: isDark ? AppColors.surface2Dark  : AppColors.surface2Light,
        circularTrackColor: Colors.transparent,
        linearMinHeight: 4,
        borderRadius: BorderRadius.circular(4),
      );

  // ── Scrollbar ─────────────────────────────────────────────────────────────────
  static ScrollbarThemeData _scrollbarTheme(bool isDark) => ScrollbarThemeData(
    thumbColor: WidgetStateProperty.all(
      isDark
          ? AppColors.borderDark.withOpacity(0.6)
          : AppColors.borderLight,
    ),
    trackColor:  WidgetStateProperty.all(Colors.transparent),
    radius:      const Radius.circular(4),
    thickness:   WidgetStateProperty.all(4),
    interactive: true,
  );

  // ── ListTile ──────────────────────────────────────────────────────────────────
  static ListTileThemeData _listTileTheme(bool isDark) => ListTileThemeData(
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    shape:  RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    iconColor:  isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
    textColor:  isDark ? AppColors.textPrimaryDark   : AppColors.textPrimary,
    subtitleTextStyle: TextStyle(
      fontSize: 13, fontWeight: FontWeight.w400,
      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
    ),
    minLeadingWidth: 0,
  );

  // ── Text theme ────────────────────────────────────────────────────────────────
  static TextTheme _textTheme(bool isDark) {
    final hi  = isDark ? AppColors.textPrimaryDark   : AppColors.textPrimary;
    final mid = isDark ? AppColors.textSecondaryDark : AppColors.textSecondary;
    final lo  = isDark ? AppColors.textTertiaryDark  : AppColors.textTertiary;

    // Local helper so each line stays concise.
    TextStyle ts(
      double size,
      FontWeight weight,
      Color color, {
      double ls = 0,
      double h  = 1.4,
    }) =>
        TextStyle(
          fontSize: size,
          fontWeight: weight,
          color: color,
          letterSpacing: ls,
          height: h,
        );

    return TextTheme(
      // Display – hero banners only (splash, login hero)
      displayLarge:  ts(40, FontWeight.w800, hi,  ls: -1.5, h: 1.10),
      displayMedium: ts(32, FontWeight.w700, hi,  ls: -1.0, h: 1.15),
      displaySmall:  ts(26, FontWeight.w700, hi,  ls: -0.5, h: 1.20),
      // Headline – screen titles, section headers
      headlineLarge:  ts(22, FontWeight.w700, hi,  ls: -0.3, h: 1.25),
      headlineMedium: ts(18, FontWeight.w700, hi,  ls: -0.2, h: 1.30),
      headlineSmall:  ts(16, FontWeight.w600, hi,  ls: -0.1, h: 1.35),
      // Title – card titles, list-item headings
      titleLarge:  ts(16, FontWeight.w600, hi,  ls:  0.0, h: 1.40),
      titleMedium: ts(14, FontWeight.w600, hi,  ls:  0.1, h: 1.40),
      titleSmall:  ts(13, FontWeight.w600, mid, ls:  0.1, h: 1.40),
      // Body – readable content
      bodyLarge:  ts(16, FontWeight.w400, hi,  ls: 0.15, h: 1.65),
      bodyMedium: ts(14, FontWeight.w400, hi,  ls: 0.15, h: 1.60),
      bodySmall:  ts(12, FontWeight.w400, mid, ls: 0.20, h: 1.50),
      // Label – buttons, chips, badges, metadata
      labelLarge:  ts(14, FontWeight.w600, hi,  ls: 0.10, h: 1.40),
      labelMedium: ts(12, FontWeight.w600, mid, ls: 0.50, h: 1.40),
      labelSmall:  ts(10, FontWeight.w600, lo,  ls: 0.50, h: 1.40),
    );
  }
}