import 'package:flutter/material.dart';

class AppTheme {
  static const brandRed = Color(0xFFEC1A3C);
  static const brandRedDark = Color(0xFFE40014);
  static const brandRedLight = Color(0xFFFF6079);
  static const brandInk = Color(0xFF0A0A0A);
  static const softPink = Color(0xFFFFF0F3);
  static const softPinkStrong = Color(0xFFFFDBE2);
  static const border = Color(0xFFE5E5E5);
  static const success = Color(0xFF008751);
  static const warning = Color(0xFFFF9100);

  static ThemeData light() {
    const scheme = ColorScheme.light(
      primary: brandRed,
      onPrimary: Colors.white,
      primaryContainer: softPink,
      onPrimaryContainer: Color(0xFF7A0618),
      secondary: brandInk,
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFF5F5F5),
      onSecondaryContainer: brandInk,
      tertiary: warning,
      onTertiary: brandInk,
      tertiaryContainer: Color(0xFFFFF4E5),
      onTertiaryContainer: Color(0xFF663400),
      error: brandRedDark,
      onError: Colors.white,
      surface: Colors.white,
      onSurface: brandInk,
      surfaceContainerHighest: Color(0xFFF8F8F8),
      onSurfaceVariant: Color(0xFF4A4A4A),
      outline: border,
      outlineVariant: Color(0xFFF0F0F0),
    );

    return _fromScheme(
      scheme,
      scaffoldBackground: Colors.white,
      cardColor: Colors.white,
      inputFill: Colors.white,
      appBarColor: Colors.white,
      navBarColor: Colors.white,
      shadowColor: Colors.black,
    );
  }

  static ThemeData dark() {
    const scheme = ColorScheme.dark(
      primary: brandRedLight,
      onPrimary: Color(0xFF32000A),
      primaryContainer: Color(0xFF4E0714),
      onPrimaryContainer: Color(0xFFFFD9DF),
      secondary: Colors.white,
      onSecondary: brandInk,
      secondaryContainer: Color(0xFF242424),
      onSecondaryContainer: Color(0xFFEDEDED),
      tertiary: Color(0xFFFFB55C),
      onTertiary: brandInk,
      tertiaryContainer: Color(0xFF4D2A00),
      onTertiaryContainer: Color(0xFFFFDDB4),
      error: Color(0xFFFFB4AB),
      onError: Color(0xFF690005),
      surface: Color(0xFF141414),
      onSurface: Color(0xFFF4F4F4),
      surfaceContainerHighest: Color(0xFF242424),
      onSurfaceVariant: Color(0xFFCFCFCF),
      outline: Color(0xFF3A3A3A),
      outlineVariant: Color(0xFF262626),
    );

    return _fromScheme(
      scheme,
      scaffoldBackground: const Color(0xFF0B0B0B),
      cardColor: const Color(0xFF141414),
      inputFill: const Color(0xFF171717),
      appBarColor: const Color(0xFF0B0B0B),
      navBarColor: const Color(0xFF101010),
      shadowColor: Colors.black,
    );
  }

  static ThemeData _fromScheme(
    ColorScheme scheme, {
    required Color scaffoldBackground,
    required Color cardColor,
    required Color inputFill,
    required Color appBarColor,
    required Color navBarColor,
    required Color shadowColor,
  }) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: 'BricolageGrotesque',
      scaffoldBackgroundColor: scaffoldBackground,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: appBarColor,
        foregroundColor: scheme.onSurface,
        titleTextStyle: TextStyle(
          color: scheme.onSurface,
          fontFamily: 'BricolageGrotesque',
          fontSize: 21,
          fontWeight: FontWeight.w800,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: cardColor,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: scheme.outline),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFill,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: scheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: scheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: scheme.primary, width: 1.4),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainerHighest,
        selectedColor: scheme.primaryContainer,
        side: BorderSide(color: scheme.outline),
        labelStyle: const TextStyle(fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          minimumSize: WidgetStateProperty.all(const Size.square(48)),
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          tapTargetSize: MaterialTapTargetSize.padded,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          tapTargetSize: MaterialTapTargetSize.padded,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          tapTargetSize: MaterialTapTargetSize.padded,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        elevation: 0,
        backgroundColor: navBarColor,
        indicatorColor: scheme.primaryContainer,
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: TextStyle(color: scheme.onInverseSurface),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant),
      shadowColor: shadowColor.withValues(alpha: 0.18),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: scheme.primary),
    );
  }
}
