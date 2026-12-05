// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:tastetogether/utils/app_assets.dart';
import 'package:tastetogether/viewmodels/Theme/theme_viewmodel.dart';

class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ThemeController>();

    return Obx(
      () => IconButton(
        onPressed: controller.toggleTheme,
        icon: Image.asset(
          controller.isDarkMode.value
              ? AppAssets
                    .iconSun // dark mode mein sun dikhao
              : AppAssets.iconMoon, // light mode mein moon dikhao
          width: 24.w,
          height: 24.w,
          // color: Theme.of(context).colorScheme.onSurface, // PNG ko theme ke hisab se tint
        ),
      ),
    );
  }
}
