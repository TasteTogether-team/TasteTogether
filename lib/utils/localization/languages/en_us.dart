/// English (default language) - every UI text of the app lives here.
///
/// HOW TO USE
///   Text('language_title'.tr)                       -> simple text
///   'push_like'.trParams({'name': n, 'dish': d})    -> text with @name / @dish
///
/// KEY NAMING: <screen or feature>_<what it is>   e.g. settings_edit_profile
///
/// ADDING MORE SCREENS LATER: add the English text here, then use its key with
/// .tr in the widget. A language that does not have a key yet automatically
/// shows the English text (fallback), so half-finished languages never break.
///
/// Do NOT translate values the code compares or sends to the API
/// (for example 'dish', 'restaurant', 'best_match').
const Map<String, String> enUS = {
  // Settings -> Language
  'language_title': 'Language',
  'language_app_language': 'App language',
  'language_more_soon': 'More languages are coming soon.',
};
