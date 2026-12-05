// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:tastetogether/viewmodels/Theme/theme_viewmodel.dart';

/// Saare colors design ki "Foundations" board se.
/// Ab har color getter hai: light mode mein light value, dark mode mein dark value.
class AppColors {
  AppColors._();

  static bool get _dark =>
      Get.isRegistered<ThemeController>() &&
      Get.find<ThemeController>().isDarkMode.value;

  // ───────── Brand ─────────
  /// Terracotta – primary accent (light #B65C45 / dark #C97860)
  static Color get primary =>
      _dark ? const Color(0xFFC97860) : const Color(0xFFB65C45);

  /// Terracotta Deep – links, small labels (light #9E4B36 / dark #C97860)
  static Color get primaryDeep =>
      _dark ? const Color(0xFFC97860) : const Color(0xFF9E4B36);

  // ───────── Backgrounds / surfaces ─────────
  /// Screen background (light #F8F7F4 / dark #171717)
  static Color get background =>
      _dark ? const Color(0xFF171717) : const Color(0xFFF8F7F4);

  /// Cards, bottom nav bar (light #FFFFFF / dark #292929)
  static Color get surface =>
      _dark ? const Color(0xFF292929) : const Color(0xFFFFFFFF);

  // ───────── Text ─────────
  /// Main text, headings, icons (light #292929 / dark #F8F7F4)
  static Color get textPrimary =>
      _dark ? const Color(0xFFF8F7F4) : const Color(0xFF292929);

  /// Timestamps, captions, hints (light #6B6560 / dark #C4BDB7)
  static Color get textMuted =>
      _dark ? const Color(0xFFC4BDB7) : const Color(0xFF6B6560);

  // ───────── Borders ─────────
  /// Card borders, dividers, nav top border (light #E8D8CA / dark #3A3A3A)
  static Color get border =>
      _dark ? const Color(0xFF3A3A3A) : const Color(0xFFE8D8CA);

  /// Input fields, outlined chips (light #D2B7A3 / dark #514943)
  static Color get fieldBorder =>
      _dark ? const Color(0xFF514943) : const Color(0xFFD2B7A3);

  // ───────── Photo placeholders (food photo tiles) ─────────
  static Color get photoPlaceholder1 =>
      _dark ? const Color(0xFF3A302B) : const Color(0xFFE2CDBD);
  static Color get photoPlaceholder2 =>
      _dark ? const Color(0xFF43372F) : const Color(0xFFDCC5B3);
  static Color get photoPlaceholder3 =>
      _dark ? const Color(0xFF54443A) : const Color(0xFFC9A892);

  // ───────── Authentication screens ke naam (purane naam, wohi colors) ─────────
  static Color get white => surface;
  static Color get textSecondary => textMuted; // subtitles, hints, icons
  static Color get primaryDark => primaryDeep; // text links
  static Color get tint => border; // icon circles, info banner

  // Design mein error color nahi, is liye validation errors primaryDeep use karte hain.
  static Color get error => primaryDeep;

  // Welcome screen ke placeholder photo tiles
  static Color get tile1 => photoPlaceholder1;
  static Color get tile2 => photoPlaceholder3;
  static Color get tile3 => fieldBorder;
  static Color get tile4 => photoPlaceholder2;

  // ───────── Snackbar (Get.snackbar) ─────────
  static Color get successBg =>
      _dark ? const Color(0xFF1F3A2A) : const Color(0xFFC8E6C9);
  static Color get errorBg =>
      _dark ? const Color(0xFF4A2420) : const Color(0xFFFFCDD2);
  static Color get snackText =>
      _dark ? const Color(0xFFF8F7F4) : const Color(0xFF292929);
  // ───────── Overlay ─────────
  //static const Color scrim = Color.fromRGBO(41, 41, 41, 0.5);
}

// // ignore_for_file: deprecated_member_use
// import 'package:flutter/material.dart';

// /// Saare colors design ki "Foundations" board se.
// /// Pehle do alag AppColors classes thi (merge se); ab ek hi hai.
// class AppColors {
//   // ───────── Brand ─────────
//   /// Terracotta – primary accent #B65C45
//   /// Buttons, FAB (+), active tab underline, stars, liked heart, notification dot, avatar bg.
//   static const Color primary = Color(0xFFB65C45);

//   /// Terracotta Deep – #9E4B36
//   /// Links, small labels, restaurant name, active nav label ("Home"), location pin icon (text on off-white, 5.6:1).
//   static const Color primaryDeep = Color(0xFF9E4B36);

//   // ───────── Backgrounds / surfaces ─────────
//   /// Off-white screen background #F8F7F4
//   static const Color background = Color(0xFFF8F7F4);

//   /// White – cards, bottom nav bar, text on primary buttons #FFFFFF
//   static const Color surface = Color(0xFFFFFFFF);

//   // ───────── Text ─────────
//   /// Charcoal – main text, headings, icons #292929
//   static const Color textPrimary = Color(0xFF292929);

//   /// Muted Text – timestamps, captions, hints, inactive tabs/nav #6B6560 (5.4:1)
//   static const Color textMuted = Color(0xFF6B6560);

//   // ───────── Borders ─────────
//   /// Sand border – card borders, dividers, nav top border #E8D8CA
//   static const Color border = Color(0xFFE8D8CA);

//   /// Field Border – input fields, outlined chips #D2B7A3
//   /// (Login, SignUp, EditProfile, CreateReview inputs; also used as a photo placeholder shade)
//   static const Color fieldBorder = Color(0xFFD2B7A3);

//   // ───────── Photo placeholders (food photo tiles) ─────────
//   static const Color photoPlaceholder1 = Color(0xFFE2CDBD);
//   static const Color photoPlaceholder2 = Color(0xFFDCC5B3);
//   static const Color photoPlaceholder3 = Color(0xFFC9A892);

//   // ───────── Authentication screens ke naam (purane naam, wohi colors) ─────────
//   static const Color white = surface;
//   static const Color textSecondary = textMuted; // subtitles, hints, icons
//   static const Color primaryDark = primaryDeep; // text links
//   static const Color tint = border; // icon circles, info banner

//   // Design mein error color nahi, is liye validation errors primaryDeep use karte hain.
//   // Designer dedicated error color de to sirf ye ek line badlo.
//   static const Color error = primaryDeep;

//   // Welcome screen ke placeholder photo tiles
//   static const Color tile1 = photoPlaceholder1; // #E2CDBD
//   static const Color tile2 = photoPlaceholder3; // #C9A892
//   static const Color tile3 = fieldBorder; // #D2B7A3
//   static const Color tile4 = photoPlaceholder2; // #DCC5B3

//   // ───────── Overlay ─────────
//   //static const Color scrim = Color.fromRGBO(41, 41, 41, 0.5);
// }
