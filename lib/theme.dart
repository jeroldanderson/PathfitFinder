import 'package:flutter/material.dart';

const ink = Color(0xFF181918);
const muted = Color(0xFF6B706F);
const yellow = Color(0xFFFFCC00);
const cream = Color(0xFFFFF6CD);
const surface = Color(0xFFF7F8F5);
const line = Color(0xFFE5E7E4);

@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.ink,
    required this.muted,
    required this.yellow,
    required this.cream,
    required this.surface,
    required this.line,
  });

  final Color ink;
  final Color muted;
  final Color yellow;
  final Color cream;
  final Color surface;
  final Color line;

  @override
  AppColors copyWith({
    Color? ink,
    Color? muted,
    Color? yellow,
    Color? cream,
    Color? surface,
    Color? line,
  }) => AppColors(
    ink: ink ?? this.ink,
    muted: muted ?? this.muted,
    yellow: yellow ?? this.yellow,
    cream: cream ?? this.cream,
    surface: surface ?? this.surface,
    line: line ?? this.line,
  );

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      ink: Color.lerp(ink, other.ink, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      yellow: Color.lerp(yellow, other.yellow, t)!,
      cream: Color.lerp(cream, other.cream, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      line: Color.lerp(line, other.line, t)!,
    );
  }
}

const lightAppColors = AppColors(
  ink: ink,
  muted: muted,
  yellow: yellow,
  cream: cream,
  surface: surface,
  line: line,
);

const darkAppColors = AppColors(
  ink: Color(0xFFF5F7F4),
  muted: Color(0xFFA9AFAA),
  yellow: Color(0xFFFFCC00),
  cream: Color(0xFF4A421F),
  surface: Color(0xFF252825),
  line: Color(0xFF3A3D3A),
);

ThemeData buildLightTheme() => ThemeData(
  useMaterial3: true,
  fontFamily: 'Inter',
  scaffoldBackgroundColor: Colors.white,
  colorScheme: ColorScheme.fromSeed(
    seedColor: yellow,
    primary: ink,
    secondary: yellow,
    surface: Colors.white,
    onSurface: ink,
  ),
  textTheme: const TextTheme(
    bodyLarge: TextStyle(fontSize: 14, color: ink, letterSpacing: 0),
    labelLarge: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
    ),
    bodyMedium: TextStyle(
      fontSize: 14,
      height: 1.45,
      color: ink,
      letterSpacing: 0,
    ),
    bodySmall: TextStyle(fontSize: 12, height: 1.4, color: muted),
    titleLarge: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
    titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: Colors.white,
    foregroundColor: ink,
    surfaceTintColor: Colors.transparent,
    centerTitle: true,
    titleTextStyle: TextStyle(
      fontFamily: 'Inter',
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: ink,
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: surface,
    hintStyle: const TextStyle(fontSize: 14, color: muted),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: yellow, width: 2),
    ),
    errorMaxLines: 3,
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: yellow,
      foregroundColor: ink,
      minimumSize: const Size(0, 52),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      textStyle: const TextStyle(
        fontFamily: 'Inter',
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: ink,
      side: const BorderSide(color: line),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(foregroundColor: ink),
  ),
  dividerColor: line,
  extensions: const [lightAppColors],
);

ThemeData buildDarkTheme() => ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  fontFamily: 'Inter',
  scaffoldBackgroundColor: const Color(0xFF181918),
  colorScheme: const ColorScheme.dark(
    primary: Color(0xFFFFCC00),
    onPrimary: Color(0xFF181918),
    secondary: Color(0xFFFFCC00),
    onSecondary: Color(0xFF181918),
    surface: Color(0xFF181918),
    onSurface: Color(0xFFF5F7F4),
  ),
  textTheme: const TextTheme(
    bodyLarge: TextStyle(
      fontSize: 14,
      color: Color(0xFFF5F7F4),
      letterSpacing: 0,
    ),
    labelLarge: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
    ),
    bodyMedium: TextStyle(
      fontSize: 14,
      height: 1.45,
      color: Color(0xFFF5F7F4),
      letterSpacing: 0,
    ),
    bodySmall: TextStyle(fontSize: 12, height: 1.4, color: Color(0xFFA9AFAA)),
    titleLarge: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
    titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: Color(0xFF181918),
    foregroundColor: Color(0xFFF5F7F4),
    surfaceTintColor: Colors.transparent,
    centerTitle: true,
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: const Color(0xFF252825),
    hintStyle: const TextStyle(fontSize: 14, color: Color(0xFFA9AFAA)),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: yellow, width: 2),
    ),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: yellow,
      foregroundColor: const Color(0xFF181918),
      minimumSize: const Size(0, 52),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: const Color(0xFFF5F7F4),
      side: const BorderSide(color: Color(0xFF3A3D3A)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(foregroundColor: const Color(0xFFF5F7F4)),
  ),
  dividerColor: const Color(0xFF3A3D3A),
  extensions: const [darkAppColors],
);

final lightTheme = buildLightTheme();
final darkTheme = buildDarkTheme();

// Backward-compatible name used by existing tests and widgets.
ThemeData buildTheme() => lightTheme;
