// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class ThemeController extends GetxController {
  static const key = 'isDarkMode';
  final storage = GetStorage();

  final RxBool isDarkMode = false.obs;

  ThemeMode get themeMode =>
      isDarkMode.value ? ThemeMode.dark : ThemeMode.light;

  @override
  void onInit() {
    super.onInit();
    isDarkMode.value = storage.read(key) ?? false;
  }

  void toggleTheme() {
    isDarkMode.value = !isDarkMode.value;
    storage.write(key, isDarkMode.value);
    Get.changeThemeMode(themeMode);
    Get.forceAppUpdate(); // AppColors getters ke liye poori app rebuild
  }
}