import 'package:get/get.dart';
import 'package:tastetogether/utils/localization/app_language.dart';

/// Gives GetX all texts, built from [AppLanguages.supported].
/// This file does not change when a language is added.
class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
    for (final language in AppLanguages.supported)
      language.localeKey: language.strings,
  };
}
