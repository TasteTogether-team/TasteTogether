// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:tastetogether/utils/localization/app_language.dart';

/// Selected app language. Saved in GetStorage, same way as ThemeController.
/// First launch (nothing saved) = English.
class LanguageController extends GetxController {
  static const key = 'languageCode';
  final storage = GetStorage();

  final Rx<AppLanguage> current = AppLanguages.fallback.obs;

  Locale get locale => current.value.locale;

  @override
  void onInit() {
    super.onInit();
    current.value = AppLanguages.fromCode(storage.read<String>(key));
  }

  /// Switches the whole app to [language] right away (no restart) and
  /// remembers it for the next launch.
  Future<void> changeLanguage(AppLanguage language) async {
    if (language.languageCode == current.value.languageCode) return;
    current.value = language; // first update state, then rebuild the app
    await storage.write(key, language.languageCode);
    Get.updateLocale(language.locale);
  }
}
