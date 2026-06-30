import 'package:flutter/material.dart';

class AppTheme {
  // --- 1. الألوان الثابتة (Static Colors) ---
  static const Color primaryColor = Color(0xff646BD9);
  static const Color secondaryColor = Color(0xff1A1C1E);
  static const Color lightBackgroundColor = Color(0xffF8F9FD);
  static const Color darkBackgroundColor = Color(0xff121212);
  static const Color darkCardColor = Color(0xff1E1E1E);

  // ألوان التواصل الاجتماعي
  static const Color facebookColor = Color(0xff1877F2);
  static const Color googleColor = Color(0xffEA4335);

  // ألوان التنبيهات والحالات (التي ظهر فيها الخطأ)
  static const Color warningText = Color(0xffEF6C00);
  static const Color successText = Color(0xff2E7D32);
  static const Color warningBg = Color(0xffFFF3E0);
  static const Color successBg = Color(0xffE8F5E9);

  // ألوان الخلفيات الخاصة
  static const Color surfaceGrey = Color(0xffF5F5F7);
  static const Color lightBlueBg = Color(0xfff2f4ff);
  static const Color darkHeaderBg = Color(0xff1A1B2E);

  // --- 2. الثيم الفاتح (Light Theme) ---
  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    primaryColor: primaryColor,
    scaffoldBackgroundColor: lightBackgroundColor,
    cardColor: Colors.white,
    dividerColor: Colors.grey.shade200,
    shadowColor: Colors.black.withValues(alpha: 0.05),

    colorScheme: ColorScheme.light(
      primary: primaryColor,
      surface: Colors.white,
      onSurface: secondaryColor,
      secondary: primaryColor.withValues(alpha: 0.1),
      secondaryContainer: lightBlueBg,
      onSecondaryContainer: primaryColor,
      // يمكنك إضافة ألوان النجاح والتنبيه هنا أيضاً إذا أردت
      error: Colors.red.shade700,
    ),

    textTheme: const TextTheme(
      displayLarge: TextStyle(
        fontFamily: 'avenir-heavy',
        fontSize: 28,
        fontWeight: FontWeight.w900,
        color: secondaryColor,
      ),
      bodyMedium: TextStyle(
        fontFamily: 'avenir-heavy',
        fontSize: 15,
        color: Colors.black87,
      ),
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: lightBackgroundColor,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      iconTheme: IconThemeData(color: secondaryColor),
      titleTextStyle: TextStyle(
        color: secondaryColor,
        fontSize: 18,
        fontWeight: FontWeight.bold,
        fontFamily: 'avenir-heavy',
      ),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        minimumSize: const Size(double.infinity, 58),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        overlayColor: Colors.white.withValues(alpha: 0.1),
        textStyle: const TextStyle(
          fontFamily: 'avenir-heavy',
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.grey.shade200, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: primaryColor, width: 2),
      ),
    ),
  );

  // --- 3. الثيم المظلم (Dark Theme) ---
  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    primaryColor: primaryColor,
    scaffoldBackgroundColor: darkBackgroundColor,
    cardColor: darkCardColor,
    dividerColor: const Color(0xff2C2C2C),
    shadowColor: Colors.black.withValues(alpha: 0.5),

    colorScheme: const ColorScheme.dark(
      primary: primaryColor,
      surface: darkCardColor,
      onSurface: Colors.white,
      secondary: Colors.white10,
      secondaryContainer: darkHeaderBg,
      onSecondaryContainer: Colors.white,
    ),

    textTheme: const TextTheme(
      displayLarge: TextStyle(
        fontFamily: 'avenir-heavy',
        fontSize: 28,
        fontWeight: FontWeight.w900,
        color: Colors.white,
      ),
      bodyMedium: TextStyle(
        fontFamily: 'avenir-heavy',
        fontSize: 15,
        color: Colors.white70,
      ),
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: darkBackgroundColor,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      iconTheme: IconThemeData(color: Colors.white),
      titleTextStyle: TextStyle(
        color: Colors.white,
        fontSize: 18,
        fontWeight: FontWeight.bold,
        fontFamily: 'avenir-heavy',
      ),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        minimumSize: const Size(double.infinity, 58),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        overlayColor: Colors.white.withValues(alpha: 0.1),
        textStyle: const TextStyle(
          fontFamily: 'avenir-heavy',
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: darkCardColor,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xff2C2C2C), width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: primaryColor, width: 2),
      ),
    ),
  );
}