import 'package:flutter/material.dart';

abstract final class BookClubTheme {
  static const navy = Color(0xFF16324F);
  static const teal = Color(0xFF28766F);
  static const cream = Color(0xFFF8F4EC);
  static const ivory = Color(0xFFFFFCF6);
  static const gold = Color(0xFFD4A454);

  static final light = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: teal,
      brightness: Brightness.light,
    ).copyWith(primary: teal, secondary: gold, surface: ivory, onSurface: navy),
    scaffoldBackgroundColor: cream,
    appBarTheme: const AppBarTheme(
      backgroundColor: cream,
      foregroundColor: navy,
      elevation: 0,
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 72,
      backgroundColor: const Color(0xFFE8EFEC),
      indicatorColor: const Color(0xFFCBE7E0),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          color: states.contains(WidgetState.selected)
              ? navy
              : const Color(0xFF53635E),
          fontSize: 11,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? teal
              : const Color(0xFF53635E),
          size: 21,
        ),
      ),
    ),
    cardTheme: CardThemeData(
      color: ivory,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xFFE6E0D5)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: ivory,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        borderSide: BorderSide(color: Color(0xFFD9DED9)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        borderSide: BorderSide(color: Color(0xFFD9DED9)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        borderSide: BorderSide(color: teal, width: 1.5),
      ),
    ),
  );

  static final dark = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme:
        ColorScheme.fromSeed(
          seedColor: teal,
          brightness: Brightness.dark,
        ).copyWith(
          primary: const Color(0xFF75C8B7),
          secondary: gold,
          surface: const Color(0xFFFFFCF6),
          onSurface: navy,
          onPrimary: const Color(0xFF102B29),
        ),
    scaffoldBackgroundColor: const Color(0xFF101A1D),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF101A1D),
      foregroundColor: Color(0xFFFFFCF6),
      elevation: 0,
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 72,
      backgroundColor: const Color(0xFF172427),
      indicatorColor: const Color(0xFF31554F),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          color: states.contains(WidgetState.selected)
              ? const Color(0xFFFFFCF6)
              : const Color(0xFFB4C5C0),
          fontSize: 11,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? const Color(0xFF75C8B7)
              : const Color(0xFFB4C5C0),
          size: 21,
        ),
      ),
    ),
    cardTheme: CardThemeData(
      color: const Color(0xFFFFFCF6),
      elevation: 1,
      shadowColor: Colors.black26,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xFFDED8CD)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFFFFFCF6),
      labelStyle: const TextStyle(color: Color(0xFF53635E)),
      hintStyle: const TextStyle(color: Color(0xFF79857F)),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        borderSide: BorderSide(color: Color(0xFFD9DED9)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        borderSide: BorderSide(color: Color(0xFFD9DED9)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        borderSide: BorderSide(color: teal, width: 1.5),
      ),
    ),
    popupMenuTheme: const PopupMenuThemeData(
      color: Color(0xFFFFFCF6),
      textStyle: TextStyle(color: navy),
    ),
  );
}
