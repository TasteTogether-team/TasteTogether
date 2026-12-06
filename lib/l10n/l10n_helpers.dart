// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tastetogether/l10n/app_localizations.dart';
import 'package:tastetogether/viewmodels/Language/language_viewmodel.dart';

/// Abhi ki language ki strings. BuildContext ki zaroorat nahi, is liye
/// widgets, ViewModels, validators, AppSnack aur helpers sab jagah chalta hai.
/// Language badalne par app rebuild hoti hai (LanguageController), is liye
/// nayi language foran dikhti hai.
AppLocalizations get l10n => lookupAppLocalizations(
      Get.isRegistered<LanguageController>()
          ? LanguageController.to.locale.value
          : LanguageController.english,
    );

bool get isUrdu =>
    Get.isRegistered<LanguageController>() && LanguageController.to.isUrdu;

const _urduDigits = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];

/// Number ko dikhane ke liye: English mein 0-9, Urdu mein ۰-۹.
/// Sirf app ke apne numbers (ratings, counts, time) ke liye; API ka text
/// (reviews, naam waghera) kabhi is se nahi guzarta.
String lnum(Object? value) {
  final s = '${value ?? ''}';
  if (!isUrdu) return s;
  final b = StringBuffer();
  for (final ch in s.split('')) {
    final d = int.tryParse(ch);
    b.write(d == null ? ch : _urduDigits[d]);
  }
  return b.toString();
}

/// "N reviews" / "1 review" (ICU plural, digits language ke hisaab se)
String reviewsText(int n) => l10n.reviewsCount(n, lnum(n));

/// Letter spacing: Urdu (Arabic script) mein spacing se huroof ka jorna toot
/// jata hai, is liye Urdu mein hamesha 0. English mein wahi purani value.
double tracking(double value) => isUrdu ? 0 : value;

/// GoogleFonts.dmSans(...) ki jagah: English mein DM Sans, Urdu mein
/// Noto Naskh Arabic (DM Sans mein Urdu ke huroof nahi hote).
TextStyle appFont({
  Color? color,
  double? fontSize,
  FontWeight? fontWeight,
  FontStyle? fontStyle,
  double? letterSpacing,
  double? height,
  TextDecoration? decoration,
  Color? decorationColor,
}) {
  if (isUrdu) {
    return GoogleFonts.notoNaskhArabic(
      color: color,
      fontSize: fontSize,
      fontWeight: fontWeight,
      fontStyle: fontStyle,
      letterSpacing: letterSpacing == null ? null : 0.0,
      height: height,
      decoration: decoration,
      decorationColor: decorationColor,
    );
  }
  return GoogleFonts.dmSans(
    color: color,
    fontSize: fontSize,
    fontWeight: fontWeight,
    fontStyle: fontStyle,
    letterSpacing: letterSpacing,
    height: height,
    decoration: decoration,
    decorationColor: decorationColor,
  );
}

/// Theme ka textTheme (AppTheme light/dark dono mein)
TextTheme appTextTheme(TextTheme base) => isUrdu
    ? GoogleFonts.notoNaskhArabicTextTheme(base)
    : GoogleFonts.dmSansTextTheme(base);
