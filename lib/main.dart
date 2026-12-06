// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:tastetogether/services/api/token_storage.dart';
import 'package:tastetogether/services/fcm/fcm_service.dart';
import 'package:tastetogether/theme/app_theme.dart';
import 'package:tastetogether/utils/localization/app_language.dart';
import 'package:tastetogether/utils/localization/app_translations.dart';
import 'package:tastetogether/viewmodels/Theme/theme_viewmodel.dart';
import 'package:tastetogether/viewmodels/Language/language_viewmodel.dart';
import 'package:tastetogether/viewmodels/authentication/auth_viewmodel.dart';
import 'package:tastetogether/views/authentication/welcomescreen.dart';
import 'package:tastetogether/views/main_application/bottom_navbar.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Theme preference storage (ThemeController se pehle init hona zaroori hai)
  await GetStorage.init();

  await TokenStorage.init();

  // Light / Dark theme state
  Get.put(ThemeController(), permanent: true);

  // Selected app language (English by default, saved in GetStorage)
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

        // Localization: English is the default and the fallback.
        // More languages are added in utils/localization/app_language.dart
        translations: AppTranslations(),
        locale: Get.find<LanguageController>().locale,
        fallbackLocale: AppLanguages.fallback.locale,
        supportedLocales: AppLanguages.locales,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],

        // Design mein splash nahi: token hai to Home, warna Welcome
        home: TokenStorage.hasToken
            ? BottomNavbarScreen()
            : const WelcomeScreen(),

        // Tablet / web par width 480 tak, text scale 0.9 - 1.2
        builder: (context, child) {
          const maxWidth = 480.0;
          final mq = MediaQuery.of(context);

          final data = mq.copyWith(
            size: Size(mq.size.width.clamp(0, maxWidth), mq.size.height),
            textScaler: mq.textScaler.clamp(
              minScaleFactor: 0.9,
              maxScaleFactor: 1.2,
            ),
          );

          ScreenUtil.configure(data: data);

          return GestureDetector(
            onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
            child: ColoredBox(
              color: Theme.of(context).scaffoldBackgroundColor,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: maxWidth),
                  child: MediaQuery(data: data, child: child!),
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









// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:get/get.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:firebase_core/firebase_core.dart';

// import 'package:tastetogether/services/api/token_storage.dart';
// import 'package:tastetogether/services/fcm/fcm_service.dart';
// import 'package:tastetogether/theme/appcolors.dart';
// import 'package:tastetogether/viewmodels/authentication/auth_viewmodel.dart';
// import 'package:tastetogether/views/authentication/welcomescreen.dart';
// import 'package:tastetogether/views/main_application/bottom_navbar.dart';

// import 'firebase_options.dart';

// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();

//   await TokenStorage.init();

//   // Login, logout, and 401 handling across the app
//   Get.put(AuthController(), permanent: true);

//   // Firebase initialization and FCM setup
//   try {
//     await Firebase.initializeApp(
//       options: DefaultFirebaseOptions.currentPlatform,
//     );

//     FcmService.to.ready = true;

//     // Start foreground/background notification listeners
//     FcmService.to.startListening();

//     // Register logged-in user
//     if (TokenStorage.hasToken) {
//       await FcmService.to.register();
//     }
//   } catch (e) {
//     debugPrint('Firebase initialization failed: $e');
//   }

//   runApp(const MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return ScreenUtilInit(
//       designSize: const Size(393, 852),
//       minTextAdapt: true,
//       builder: (context, child) => GetMaterialApp(
//         debugShowCheckedModeBanner: false,
//         title: 'TasteTogether',

//         // Design mein splash nahi: token hai to Home, warna Welcome
//         home: TokenStorage.hasToken
//             ? BottomNavbarScreen()
//             : const WelcomeScreen(),

//         // Tablet / web par width 480 tak, text scale 0.9 - 1.2
//         builder: (context, child) {
//           const maxWidth = 480.0;
//           final mq = MediaQuery.of(context);

//           final data = mq.copyWith(
//             size: Size(mq.size.width.clamp(0, maxWidth), mq.size.height),
//             textScaler: mq.textScaler.clamp(
//               minScaleFactor: 0.9,
//               maxScaleFactor: 1.2,
//             ),
//           );

//           ScreenUtil.configure(data: data);

//           return GestureDetector(
//             onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
//             child: ColoredBox(
//               color: AppColors.background,
//               child: Center(
//                 child: ConstrainedBox(
//                   constraints: const BoxConstraints(maxWidth: maxWidth),
//                   child: MediaQuery(data: data, child: child!),
//                 ),
//               ),
//             ),
//           );
//         },

//         theme: ThemeData(
//           useMaterial3: true,
//           scaffoldBackgroundColor: AppColors.background,
//           colorScheme: ColorScheme.fromSeed(
//             seedColor: AppColors.primary,
//             primary: AppColors.primary,
//             onPrimary: AppColors.surface,
//             surface: AppColors.surface,
//             onSurface: AppColors.textPrimary,
//             outline: AppColors.fieldBorder,
//             outlineVariant: AppColors.border,
//             surfaceTint: Colors.transparent,
//           ),
//           textTheme: GoogleFonts.dmSansTextTheme().apply(
//             bodyColor: AppColors.textPrimary,
//             displayColor: AppColors.textPrimary,
//           ),
//           appBarTheme: AppBarTheme(
//             backgroundColor: AppColors.background,
//             elevation: 0,
//             scrolledUnderElevation: 0,
//             centerTitle: true,
//             titleTextStyle: GoogleFonts.dmSans(
//               fontSize: 18.sp,
//               fontWeight: FontWeight.w700,
//               color: AppColors.textPrimary,
//             ),
//           ),
//           dividerTheme: const DividerThemeData(
//             color: AppColors.border,
//             thickness: 1,
//           ),
//           inputDecorationTheme: InputDecorationTheme(
//             hintStyle: const TextStyle(color: AppColors.textMuted),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(14.r),
//               borderSide: const BorderSide(color: AppColors.fieldBorder),
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(14.r),
//               borderSide: const BorderSide(
//                 color: AppColors.primary,
//                 width: 1.5,
//               ),
//             ),
//           ),
//           filledButtonTheme: FilledButtonThemeData(
//             style: FilledButton.styleFrom(
//               backgroundColor: AppColors.primary,
//               foregroundColor: AppColors.surface,
//               minimumSize: Size.fromHeight(52.h),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(14.r),
//               ),
//             ),
//           ),
//           textButtonTheme: TextButtonThemeData(
//             style: TextButton.styleFrom(foregroundColor: AppColors.primaryDeep),
//           ),
//         ),
//       ),
//     );
//   }
// }
