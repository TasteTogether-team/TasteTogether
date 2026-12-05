// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  
  // LIGHT THEME
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,

      scaffoldBackgroundColor: const Color(0xFFF8F7F4),

      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFFB65C45),
        brightness: Brightness.light,
        primary: const Color(0xFFB65C45),
        onPrimary: const Color(0xFFFFFFFF),
        secondary: const Color(0xFFE8D8CA),
        surface: const Color(0xFFFFFFFF),
        onSurface: const Color(0xFF292929),
        outline: const Color(0xFFD8CEC6),
        outlineVariant: const Color(0xFFE5DED8),
        surfaceTint: Colors.transparent,
      ),

      textTheme: GoogleFonts.dmSansTextTheme(
        ThemeData.light().textTheme,
      ).apply(
        bodyColor: const Color(0xFF292929),
        displayColor: const Color(0xFF292929),
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: const Color(0xFFF8F7F4),
        foregroundColor: const Color(0xFF292929),
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.dmSans(
          fontSize: 18.sp,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF292929),
        ),
      ),

      dividerTheme: const DividerThemeData(
        color: Color(0xFFE5DED8),
        thickness: 1,
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFFFFFFF),
        hintStyle: const TextStyle(
          color: Color(0xFF655F5A),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.r),
          borderSide: const BorderSide(
            color: Color(0xFFD8CEC6),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.r),
          borderSide: const BorderSide(
            color: Color(0xFFB65C45),
            width: 1.5,
          ),
        ),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFFB65C45),
          foregroundColor: const Color(0xFFFFFFFF),
          minimumSize: Size.fromHeight(52.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14.r),
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: const Color(0xFF984832),
        ),
      ),

      cardTheme: CardThemeData(
        color: const Color(0xFFFFFFFF),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14.r),
        ),
      ),
    );
  }

  // DARK THEME
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,

      scaffoldBackgroundColor: const Color(0xFF171717),

      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFFC97860),
        brightness: Brightness.dark,
        primary: const Color(0xFFC97860),
        onPrimary: const Color(0xFF171717),
        secondary: const Color(0xFF493831),
        surface: const Color(0xFF292929),
        onSurface: const Color(0xFFF8F7F4),
        outline: const Color(0xFF514943),
        outlineVariant: const Color(0xFF3A3A3A),
        surfaceTint: Colors.transparent,
      ),

      textTheme: GoogleFonts.dmSansTextTheme(
        ThemeData.dark().textTheme,
      ).apply(
        bodyColor: const Color(0xFFF8F7F4),
        displayColor: const Color(0xFFF8F7F4),
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: const Color(0xFF171717),
        foregroundColor: const Color(0xFFF8F7F4),
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.dmSans(
          fontSize: 18.sp,
          fontWeight: FontWeight.w700,
          color: const Color(0xFFF8F7F4),
        ),
      ),

      dividerTheme: const DividerThemeData(
        color: Color(0xFF3A3A3A),
        thickness: 1,
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF292929),
        hintStyle: const TextStyle(
          color: Color(0xFFC4BDB7),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.r),
          borderSide: const BorderSide(
            color: Color(0xFF514943),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.r),
          borderSide: const BorderSide(
            color: Color(0xFFC97860),
            width: 1.5,
          ),
        ),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFFC97860),
          foregroundColor: const Color(0xFF171717),
          minimumSize: Size.fromHeight(52.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14.r),
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: const Color(0xFFC97860),
        ),
      ),

      cardTheme: CardThemeData(
        color: const Color(0xFF292929),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14.r),
        ),
      ),
    );
  }
}