// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

/// App ki language (English / Urdu). ThemeController ki tarah GetStorage mein
/// save hoti hai. Pehli baar app khule to hamesha English (phone ki language nahi).
class LanguageController extends GetxController {
  static LanguageController get to => Get.find<LanguageController>();

  static const key = 'languageCode';
  static const Locale english = Locale('en');
  static const Locale urdu = Locale('ur');

  final storage = GetStorage();

  final Rx<Locale> locale = english.obs;

  bool get isUrdu => locale.value.languageCode == 'ur';

  @override
  void onInit() {
    super.onInit();
    final saved = storage.read<String>(key);
    locale.value = saved == 'ur' ? urdu : english;
  }

  /// [code] = 'en' ya 'ur'. Language badalte hi poori app foran update hoti hai.
  Future<void> changeLanguage(String code) async {
    final next = code == 'ur' ? urdu : english;
    if (next.languageCode == locale.value.languageCode) return;
    locale.value = next;
    await storage.write(key, next.languageCode);
    Get.updateLocale(next);
    Get.forceAppUpdate(); // ThemeController ki tarah: poori app rebuild
  }
}
