// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:tastetogether/theme/appcolors.dart';
import 'package:tastetogether/viewmodels/Language/language_viewmodel.dart';
import 'package:tastetogether/viewmodels/Theme/theme_viewmodel.dart';
import 'package:tastetogether/viewmodels/user_activity/setting_ui_viewmodel.dart';
import 'package:tastetogether/views/user_activity/notification_preferences.dart';
import 'package:tastetogether/views/user_activity/edit_profile_screen.dart';
import 'package:tastetogether/views/user_activity/help_support_screen.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:tastetogether/widgets/common/action_sheet.dart';
import 'package:tastetogether/widgets/common/custom_button.dart';
import 'package:tastetogether/widgets/common/preference_tile.dart';
import 'package:tastetogether/widgets/common/user_avatar.dart';
import 'package:tastetogether/widgets/components/app_card.dart';
import 'package:tastetogether/widgets/components/app_page_layout.dart';
import 'package:tastetogether/widgets/components/section_label.dart';
import 'package:tastetogether/l10n/l10n_helpers.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  SettingsController get controller => Get.put(SettingsController());

  Widget divider() => Divider(height: 1, thickness: 1, color: AppColors.border);

  /// Language chunne ki bottom sheet (existing ActionSheet). Chuni hui language par tick.
  void openLanguageSheet() {
    final language = Get.find<LanguageController>();
    ActionSheet.show([
      SheetAction(
        icon: language.isUrdu ? Icons.language : Icons.check_rounded,
        label: 'English',
        onTap: () => language.changeLanguage('en'),
      ),
      SheetAction(
        icon: language.isUrdu ? Icons.check_rounded : Icons.language,
        label: 'اردو',
        onTap: () => language.changeLanguage('ur'),
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return AppPageLayout(
      title: l10n.settings,
      children: [
        SizedBox(height: 8.h),
        buildProfileCard(),
        SizedBox(height: 20.h),

        SectionLabel(l10n.account),
        AppCard(
          child: Column(
            children: [
              SettingsRow(
                icon: Icons.person_outline,
                title: l10n.editProfileRow,
                onTap: () => Get.to(() => EditProfileScreen()),
              ),
              divider(),
              SettingsRow(
                icon: Icons.notifications_none,
                title: l10n.notificationPreferences,
                onTap: () => Get.to(() => NotificationPreferencesScreen()),
              ),
              divider(),
              SettingsRow(
                icon: Icons.shield_outlined,
                title: l10n.privacySettings,
                // TODO: this screen is not part of this task. Add its route later.
                onTap: null,
              ),
              divider(),
              // Light / Dark theme toggle (state ThemeController mein, GetStorage mein save)
              Obx(() {
                final theme = Get.find<ThemeController>();
                final isDark = theme.isDarkMode.value;
                return SettingsRow(
                  icon: isDark
                      ? Icons.dark_mode_outlined
                      : Icons.light_mode_outlined,
                  title: l10n.darkMode,
                  onTap: theme.toggleTheme,
                  trailing: PreferenceSwitch(value: isDark),
                );
              }),
              divider(),
              // Language (English / Urdu). State LanguageController mein, GetStorage mein save
              Obx(() {
                final language = Get.find<LanguageController>();
                return SettingsRow(
                  icon: Icons.language,
                  title: l10n.language,
                  // Language ke naam hamesha apni zubaan mein dikhte hain (translate nahi hote)
                  trailingText: language.isUrdu ? 'اردو' : 'English',
                  onTap: openLanguageSheet,
                );
              }),
            ],
          ),
        ),
        SizedBox(height: 16.h),

        SectionLabel(l10n.support),
        AppCard(
          child: Column(
            children: [
              SettingsRow(
                icon: Icons.help_outline,
                title: l10n.helpAndSupport,
                onTap: () => Get.to(() => HelpSupportScreen()),
              ),
              divider(),
              SettingsRow(
                icon: Icons.info_outline,
                title: l10n.aboutApp,
                trailingText: SettingsController.appVersion,
                // TODO: no "About" screen exists in this task.
                onTap: null,
              ),
            ],
          ),
        ),

        SizedBox(height: 24.h),
        const Spacer(),
        CustomButton(
          text: l10n.logOut,
          icon: Icons.logout,
          isOutlined: true,
          onPressed: controller.logout,
        ),
      ],
    );
  }

  /// Top card: avatar, name, email. Tap = open Edit Profile.
  Widget buildProfileCard() {
    return AppCard(
      child: InkWell(
        onTap: () => Get.to(() => EditProfileScreen()),
        child: SizedBox(
          height: 80.h,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Obx(() {
              final name = controller.userName.value;
              final initials = UserAvatar.initialsOf(name);
              return Row(
                children: [
                  Container(
                    width: 52.w,
                    height: 52.w,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: initials.isEmpty
                        ? Icon(
                            Icons.person_outline,
                            size: 26.sp,
                            color: AppColors.surface,
                          )
                        : Text(
                            initials,
                            style: appFont(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColors.surface,
                            ),
                          ),
                  ),
                  SizedBox(width: 14.w),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name.isEmpty ? l10n.yourProfile : name,
                          style: appFont(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimary,
                          ).copyWith(fontWeight: FontWeight.w700),
                        ),
                        if (controller.userEmail.value.isNotEmpty) ...[
                          SizedBox(height: 2.h),
                          Text(
                            controller.userEmail.value,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: appFont(
                              fontSize: 13.sp,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    size: 20.sp,
                    color: AppColors.textMuted,
                  ),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }
}

/// One row inside a settings card: icon box, title, optional grey text, chevron.
/// Private (_) because only this file uses it.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.trailingText,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String? trailingText;
  final VoidCallback? onTap; // null = nothing happens yet

  /// null nahi to chevron ki jagah ye widget (jaise switch) dikhta hai
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 56.h,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Row(
            children: [
              Container(
                width: 36.w,
                height: 36.w,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(icon, size: 20.sp, color: AppColors.textPrimary),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  title,
                  style: appFont(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (trailingText != null) ...[
                Text(
                  trailingText!,
                  style: appFont(
                    fontSize: 13.sp,
                    color: AppColors.textMuted,
                  ),
                ),
                SizedBox(width: 8.w),
              ],
              trailing ??
                  Icon(
                    Icons.chevron_right,
                    size: 20.sp,
                    color: AppColors.textMuted,
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
