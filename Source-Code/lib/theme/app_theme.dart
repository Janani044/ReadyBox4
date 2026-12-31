import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static const navy = Color(0xFF0A192F);
  static const navyLight = Color(0xFF112A46);
  static const teal = Color(0xFF0D9488);
  static const tealBright = Color(0xFF14B8A6);
  static const white = Color(0xFFFFFFFF);
  static const surfaceTint = Color(0xFFF4F8FA);
  static const border = Color(0xFFD9E2EC);
  static const textMuted = Color(0xFF52606D);

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: teal,
          primary: navy,
          secondary: teal,
          surface: white,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: surfaceTint,
        cardTheme: const CardThemeData(
          elevation: 0,
          color: white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(20)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: teal, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFD64545)),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFD64545), width: 2),
          ),
        ),
      );

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: teal,
          primary: tealBright,
          secondary: teal,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: navy,
        cardTheme: const CardThemeData(
          elevation: 0,
          color: navyLight,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(20)),
          ),
        ),
      );
}
