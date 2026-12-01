import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mongez/core/theme/app_colors.dart';

/// Material 3 theme for Mongez — premium redesign edition.
///
/// Light + dark share the same shape language:
///   • Typography : **Cairo** (bundled variable font, Arabic-first),
///                  with Inter as Latin/numeral fallback.
///   • Radius     : 16 px cards / inputs, 14 px buttons, pill chips.
///   • Colors     : pulled from [AppColors] — Mongez blue + deep navy.
class AppThemes {
  AppThemes._();

  // ── Shape / radii ─────────────────────────────────────────────────────
  static const double _r = 16.0;
  static const double _rButton = 14.0;
  static const double _rPill = 999.0;

  // ── Typography ────────────────────────────────────────────────────────
  // Cairo ships as a variable font (wght axis 200–1000). Declaring both
  // fontWeight and the FontVariation makes the engine pick the right
  // instance instead of synthesizing fake bold.
  static TextStyle _c(
    double size,
    FontWeight weight,
    Color color, {
    double? height,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: 'Cairo',
      fontFamilyFallback: const ['Inter'],
      fontVariations: [FontVariation('wght', weight.value.toDouble())],
      fontWeight: weight,
      fontSize: size,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextTheme _textTheme(Color body, Color title) => TextTheme(
    displayLarge: _c(34, FontWeight.w800, title, height: 1.15),
    displayMedium: _c(28, FontWeight.w800, title, height: 1.2),
    displaySmall: _c(23, FontWeight.w700, title, height: 1.25),
    headlineMedium: _c(20, FontWeight.w700, title),
    headlineSmall: _c(18, FontWeight.w700, title),
    titleLarge: _c(17, FontWeight.w700, title),
    titleMedium: _c(15, FontWeight.w600, title),
    titleSmall: _c(13, FontWeight.w600, title),
    bodyLarge: _c(15, FontWeight.w400, body, height: 1.5),
    bodyMedium: _c(14, FontWeight.w400, body, height: 1.5),
    bodySmall: _c(12, FontWeight.w400, body),
    labelLarge: _c(14, FontWeight.w700, title),
    labelMedium: _c(12, FontWeight.w600, body),
    labelSmall: _c(11, FontWeight.w500, body),
  );

  // ── Light ─────────────────────────────────────────────────────────────
  static ThemeData lightTheme = _build(
    brightness: Brightness.light,
    scheme: const ColorScheme.light(
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      primaryContainer: AppColors.primaryContainer,
      onPrimaryContainer: AppColors.onPrimaryContainer,
      secondary: AppColors.accent,
      onSecondary: AppColors.onPrimary,
      secondaryContainer: AppColors.accentSoft,
      onSecondaryContainer: Color(0xFF05381A),
      tertiary: AppColors.primarySoft,
      onTertiary: AppColors.textPrimary,
      error: AppColors.danger,
      onError: AppColors.onPrimary,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      surfaceContainerHighest: AppColors.surfaceVariant,
      outline: AppColors.outline,
      outlineVariant: AppColors.outlineStrong,
    ),
    scaffoldBg: AppColors.background,
    titleColor: AppColors.textPrimary,
    bodyColor: AppColors.textSecondary,
    fieldFill: AppColors.surfaceVariant,
    fieldBorder: Colors.transparent,
    cardColor: AppColors.surface,
    dividerColor: AppColors.outline,
    iconColor: AppColors.textSecondary,
    statusBarStyle: SystemUiOverlayStyle.dark,
  );

  // ── Dark ──────────────────────────────────────────────────────────────
  static ThemeData darkTheme = _build(
    brightness: Brightness.dark,
    scheme: const ColorScheme.dark(
      primary: AppColors.primarySoft,
      onPrimary: Color(0xFF002033),
      primaryContainer: Color(0xFF1A4A6B),
      onPrimaryContainer: AppColors.primaryContainer,
      secondary: AppColors.accent,
      onSecondary: AppColors.onPrimary,
      secondaryContainer: Color(0xFF14532D),
      onSecondaryContainer: AppColors.accentSoft,
      tertiary: AppColors.accentSoft,
      onTertiary: AppColors.textPrimary,
      error: AppColors.danger,
      onError: AppColors.onPrimary,
      surface: AppColors.surfaceDark,
      onSurface: AppColors.textPrimaryDark,
      surfaceContainerHighest: AppColors.surfaceVariantDark,
      outline: AppColors.outlineDark,
      outlineVariant: AppColors.outlineDark,
    ),
    scaffoldBg: AppColors.backgroundDark,
    titleColor: AppColors.textPrimaryDark,
    bodyColor: AppColors.textSecondaryDark,
    fieldFill: AppColors.surfaceVariantDark,
    fieldBorder: Colors.transparent,
    cardColor: AppColors.surfaceDark,
    dividerColor: AppColors.outlineDark,
    iconColor: AppColors.textSecondaryDark,
    statusBarStyle: SystemUiOverlayStyle.light,
  );

  static ThemeData _build({
    required Brightness brightness,
    required ColorScheme scheme,
    required Color scaffoldBg,
    required Color titleColor,
    required Color bodyColor,
    required Color fieldFill,
    required Color fieldBorder,
    required Color cardColor,
    required Color dividerColor,
    required Color iconColor,
    required SystemUiOverlayStyle statusBarStyle,
  }) {
    final isLight = brightness == Brightness.light;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffoldBg,
      primaryColor: scheme.primary,
      canvasColor: scaffoldBg,
      splashFactory: InkSparkle.splashFactory,
      visualDensity: VisualDensity.standard,
      textTheme: _textTheme(bodyColor, titleColor),
      primaryTextTheme: _textTheme(bodyColor, titleColor),
      iconTheme: IconThemeData(color: iconColor, size: 22),
      dividerColor: dividerColor,
      dividerTheme: DividerThemeData(
        color: dividerColor,
        thickness: 1,
        space: 24,
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBg,
        foregroundColor: titleColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: _c(18, FontWeight.w700, titleColor),
        systemOverlayStyle: statusBarStyle.copyWith(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: isLight ? Brightness.dark : Brightness.light,
        ),
      ),

      cardTheme: CardThemeData(
        color: cardColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: fieldFill,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        hintStyle: _c(
          14,
          FontWeight.w400,
          scheme.onSurface.withValues(alpha: 0.45),
        ),
        labelStyle: _c(
          14,
          FontWeight.w500,
          scheme.onSurface.withValues(alpha: 0.7),
        ),
        prefixIconColor: iconColor,
        suffixIconColor: iconColor,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_r),
          borderSide: BorderSide(color: fieldBorder, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_r),
          borderSide: BorderSide(color: scheme.primary, width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_r),
          borderSide: BorderSide(color: scheme.error, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_r),
          borderSide: BorderSide(color: scheme.error, width: 1.4),
        ),
        errorStyle: _c(12, FontWeight.w500, scheme.error),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          disabledBackgroundColor: scheme.primary.withValues(alpha: 0.35),
          disabledForegroundColor: scheme.onPrimary.withValues(alpha: 0.7),
          elevation: 0,
          shadowColor: scheme.primary.withValues(alpha: 0.3),
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_rButton),
          ),
          textStyle: _c(15, FontWeight.w700, scheme.onPrimary),
        ),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_rButton),
          ),
          textStyle: _c(15, FontWeight.w700, scheme.onPrimary),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.primary,
          side: BorderSide(color: scheme.primary, width: 1.4),
          minimumSize: const Size(0, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_rButton),
          ),
          textStyle: _c(15, FontWeight.w700, scheme.primary),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          textStyle: _c(14, FontWeight.w600, scheme.primary),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_rPill),
          ),
        ),
      ),

      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainerHighest,
        selectedColor: scheme.primary,
        disabledColor: scheme.surfaceContainerHighest,
        side: BorderSide(color: isLight ? Colors.transparent : dividerColor),
        labelStyle: _c(12, FontWeight.w600, titleColor),
        secondaryLabelStyle: _c(12, FontWeight.w700, scheme.onPrimary),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_rPill),
        ),
      ),

      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: cardColor,
        selectedItemColor: scheme.primary,
        unselectedItemColor: iconColor,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedLabelStyle: _c(12, FontWeight.w700, scheme.primary),
        unselectedLabelStyle: _c(12, FontWeight.w500, iconColor),
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cardColor,
        indicatorColor: isLight
            ? scheme.primary.withValues(alpha: 0.12)
            : scheme.primary.withValues(alpha: 0.2),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 72,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return _c(
            12,
            selected ? FontWeight.w700 : FontWeight.w500,
            selected ? scheme.primary : iconColor,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? scheme.primary : iconColor,
            size: 24,
          );
        }),
      ),

      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),

      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.onPrimary
              : scheme.outline,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.primary
              : scheme.surfaceContainerHighest,
        ),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),

      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isLight ? AppColors.textPrimary : cardColor,
        contentTextStyle: _c(
          14,
          FontWeight.w500,
          isLight ? AppColors.textPrimaryDark : titleColor,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 6,
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: cardColor,
        surfaceTintColor: Colors.transparent,
        elevation: 12,
        shadowColor: Colors.black.withValues(alpha: 0.25),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        titleTextStyle: _c(18, FontWeight.w700, titleColor),
        contentTextStyle: _c(14, FontWeight.w400, bodyColor),
      ),

      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: cardColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shadowColor: Colors.black.withValues(alpha: 0.2),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),

      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.surfaceContainerHighest,
        circularTrackColor: scheme.surfaceContainerHighest,
      ),

      // Smooth, premium route transitions without touching the app's
      // imperative MaterialPageRoute navigation: Material zoom on
      // Android/platforms, Cupertino slide on iOS.
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: ZoomPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: ZoomPageTransitionsBuilder(),
          TargetPlatform.macOS: ZoomPageTransitionsBuilder(),
          TargetPlatform.linux: ZoomPageTransitionsBuilder(),
          TargetPlatform.fuchsia: ZoomPageTransitionsBuilder(),
        },
      ),

      tabBarTheme: TabBarThemeData(
        labelColor: scheme.onPrimary,
        unselectedLabelColor: bodyColor,
        indicator: BoxDecoration(
          color: scheme.primary,
          borderRadius: BorderRadius.circular(_rPill),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        labelStyle: _c(13, FontWeight.w700, scheme.onPrimary),
        unselectedLabelStyle: _c(13, FontWeight.w600, bodyColor),
        overlayColor: WidgetStateProperty.all(Colors.transparent),
        splashBorderRadius: BorderRadius.circular(_rPill),
      ),
    );
  }
}
