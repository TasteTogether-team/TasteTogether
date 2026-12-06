import 'package:flutter/material.dart';
import 'package:tastetogether/utils/localization/languages/en_us.dart';

/// One language the app can show.
class AppLanguage {
  const AppLanguage({
    required this.languageCode,
    required this.countryCode,
    required this.name,
    required this.nativeName,
    required this.strings,
  });

  final String languageCode; // 'en'
  final String countryCode; // 'US'
  final String name; // English name of the language, e.g. "Urdu"
  final String nativeName; // how it is written in itself, e.g. "اردو"
  final Map<String, String> strings; // key -> text (see languages/en_us.dart)

  Locale get locale => Locale(languageCode, countryCode);

  /// Key format GetX uses for translations: 'en_US'
  String get localeKey => '${languageCode}_$countryCode';
}

/// The list of languages the app supports.
///
/// TO ADD A NEW LANGUAGE (example: Urdu)
///   1. Create languages/ur_pk.dart with `const Map<String, String> urPK = {...}`
///      using the same keys as en_us.dart.
///   2. Add an AppLanguage for it below and put it in [supported].
/// Nothing else changes: the Language screen, main.dart and AppTranslations
/// all read this list.
class AppLanguages {
  AppLanguages._();

  static const AppLanguage english = AppLanguage(
    languageCode: 'en',
    countryCode: 'US',
    name: 'English',
    nativeName: 'English',
    strings: enUS,
  );

  /// Used on first launch and whenever a text or a saved language is missing.
  static const AppLanguage fallback = english;

  static const List<AppLanguage> supported = [english];

  static List<Locale> get locales => [for (final l in supported) l.locale];

  /// Finds a language by its code. Unknown or null gives English.
  static AppLanguage fromCode(String? code) => supported.firstWhere(
        (l) => l.languageCode == code,
    orElse: () => fallback,
  );
}
