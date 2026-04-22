import 'package:flutter/material.dart';
import 'package:student_tutor_app/utils/constants.dart';

class AppTheme {
  static final ThemeData lightTheme = ThemeData(
    primaryColor: kPrimaryColor,
    scaffoldBackgroundColor: kBackgroundColor,
    fontFamily: 'Roboto',

    // App Bar Theme
    appBarTheme: const AppBarTheme(
      backgroundColor: kBackgroundColor,
      elevation: 0,
      iconTheme: IconThemeData(color: kTextColor),
      titleTextStyle: TextStyle(
        color: kTextColor,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    ),

    // Text Theme
    textTheme: const TextTheme(
      displayLarge: TextStyle(color: kTextColor, fontWeight: FontWeight.bold),
      displayMedium: TextStyle(color: kTextColor, fontWeight: FontWeight.bold),
      displaySmall: TextStyle(color: kTextColor, fontWeight: FontWeight.bold),
      headlineMedium: TextStyle(color: kTextColor, fontWeight: FontWeight.bold),
      headlineSmall: TextStyle(color: kTextColor, fontWeight: FontWeight.bold),
      titleLarge: TextStyle(color: kTextColor, fontWeight: FontWeight.bold),
      bodyLarge: TextStyle(color: kTextLightColor, fontSize: 16),
      bodyMedium: TextStyle(color: kTextLightColor, fontSize: 14),
      labelLarge: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
    ),

    // Input Decoration Theme (for text fields)
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: kDefaultPadding,
        vertical: kDefaultPadding,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(kDefaultBorderRadius),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(kDefaultBorderRadius),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(kDefaultBorderRadius),
        borderSide: const BorderSide(color: kPrimaryColor, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(kDefaultBorderRadius),
        borderSide: const BorderSide(color: kErrorColor, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(kDefaultBorderRadius),
        borderSide: const BorderSide(color: kErrorColor, width: 2),
      ),
      hintStyle: const TextStyle(color: kTextLightColor),
    ),

    // Button Theme
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: kPrimaryColor,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: kDefaultPadding),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kDefaultBorderRadius),
        ),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),

    // Radio Button Theme
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith<Color>(
            (Set<WidgetState> states) {
          if (states.contains(WidgetState.selected)) {
            return kPrimaryColor;
          }
          return kTextLightColor;
        },
      ),
    ),

    // Checkbox Theme
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith<Color>(
            (Set<WidgetState> states) {
          if (states.contains(WidgetState.selected)) {
            return kPrimaryColor;
          }
          return kTextLightColor;
        },
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(4),
      ),
    ),
  );
}