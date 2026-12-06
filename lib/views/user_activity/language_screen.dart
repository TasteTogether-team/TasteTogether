// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tastetogether/theme/appcolors.dart';
import 'package:tastetogether/utils/localization/app_language.dart';
import 'package:tastetogether/viewmodels/Language/language_viewmodel.dart';
import 'package:tastetogether/widgets/components/app_card.dart';
import 'package:tastetogether/widgets/components/app_page_layout.dart';
import 'package:tastetogether/widgets/components/section_label.dart';

/// Settings -> Language. Lists every language in [AppLanguages.supported];
/// tapping one switches the app immediately.
class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  LanguageController get controller => Get.find<LanguageController>();

  @override
  Widget build(BuildContext context) {
    const languages = AppLanguages.supported;
    return AppPageLayout(
      title: 'language_title'.tr,
      children: [
        SizedBox(height: 8.h),
        SectionLabel('language_app_language'.tr),
        AppCard(
          child: Obx(() {
            final selectedCode = controller.current.value.languageCode;
            return Column(
              children: [
                for (var i = 0; i < languages.length; i++) ...[
                  if (i > 0)
                    Divider(height: 1, thickness: 1, color: AppColors.border),
                  _LanguageRow(
                    language: languages[i],
                    isSelected: languages[i].languageCode == selectedCode,
                    onTap: () => controller.changeLanguage(languages[i]),
                  ),
                ],
              ],
            );
          }),
        ),
        SizedBox(height: 12.h),
        Text(
          'language_more_soon'.tr,
          style: GoogleFonts.dmSans(fontSize: 13.sp, color: AppColors.textMuted),
        ),
      ],
    );
  }
}

/// One row: language name (in its own script), English name below it when
/// different, and a check mark on the selected one.
class _LanguageRow extends StatelessWidget {
  const _LanguageRow({
    required this.language,
    required this.isSelected,
    required this.onTap,
  });

  final AppLanguage language;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final showEnglishName = language.name != language.nativeName;
    return Semantics(
      selected: isSelected,
      button: true,
      label: language.name,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: BoxConstraints(minHeight: 56.h),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      language.nativeName,
                      style: GoogleFonts.dmSans(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (showEnglishName)
                      Text(
                        language.name,
                        style: GoogleFonts.dmSans(
                          fontSize: 13.sp,
                          color: AppColors.textMuted,
                        ),
                      ),
                  ],
                ),
              ),
              if (isSelected)
                Icon(Icons.check_rounded, size: 22.sp, color: AppColors.primary),
            ],
          ),
        ),
      ),
    );
  }
}
