// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:firebase_core/firebase_core.dart';

import 'package:tastetogether/l10n/app_localizations.dart';
import 'package:tastetogether/services/api/token_storage.dart';
import 'package:tastetogether/services/fcm/fcm_service.dart';
import 'package:tastetogether/theme/app_theme.dart';
import 'package:tastetogether/viewmodels/Theme/theme_viewmodel.dart';
import 'package:tastetogether/viewmodels/Language/language_viewmodel.dart';
import 'package:tastetogether/viewmodels/authentication/auth_viewmodel.dart';
import 'package:tastetogether/views/authentication/welcomescreen.dart';
import 'package:tastetogether/views/main_application/bottom_navbar.dart';

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Theme preference storage
  await GetStorage.init();

  // Secure token storage
  await TokenStorage.init();

  // Light / Dark theme state
  Get.put(ThemeController(), permanent: true);

  // Language state (English / Urdu)
  Get.put(LanguageController(), permanent: true);

  // Login, logout, and 401 handling across the app
  Get.put(AuthController(), permanent: true);

  // Firebase initialization and FCM setup
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    FcmService.to.ready = true;

    // Start foreground/background notification listeners
    FcmService.to.startListening();

    // Register logged-in user
    if (TokenStorage.hasToken) {
      await FcmService.to.register();
    }
  } catch (e) {
    debugPrint('Firebase initialization failed: $e');
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(393, 852),
      minTextAdapt: true,
      builder: (context, child) => GetMaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'TasteTogether',

        // Localization (English default, Urdu)
        locale: Get.find<LanguageController>().locale.value,
        fallbackLocale: LanguageController.english,
        localizationsDelegates:
            AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,

        // Design mein splash nahi: token hai to Home, warna Welcome
        home: TokenStorage.hasToken
            ? BottomNavbarScreen()
            : const WelcomeScreen(),

        // Tablet / web par width 480 tak, text scale 0.9 - 1.2
        builder: (context, child) {
          const maxWidth = 480.0;
          final mq = MediaQuery.of(context);

          final data = mq.copyWith(
            size: Size(
              mq.size.width.clamp(0, maxWidth),
              mq.size.height,
            ),
            textScaler: mq.textScaler.clamp(
              minScaleFactor: 0.9,
              maxScaleFactor: 1.2,
            ),
          );

          ScreenUtil.configure(data: data);

          return GestureDetector(
            onTap: () =>
                FocusManager.instance.primaryFocus?.unfocus(),
            child: ColoredBox(
              color: Theme.of(context).scaffoldBackgroundColor,
              child: Center(
                child: ConstrainedBox(
                  constraints:
                      const BoxConstraints(maxWidth: maxWidth),
                  child: MediaQuery(
                    data: data,
                    child: child!,
                  ),
                ),
              ),
            ),
          );
        },

        // Light / Dark theme
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: Get.find<ThemeController>().themeMode,
      ),
    );
  }
}