// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:tastetogether/theme/appcolors.dart';
import 'package:tastetogether/viewmodels/authentication/auth_viewmodel.dart';
import 'package:tastetogether/widgets/auth/auth_footer_link.dart';
import 'package:tastetogether/widgets/auth/auth_page_layout.dart';
import 'package:tastetogether/widgets/common/custom_button.dart';
import 'package:tastetogether/widgets/common/custom_text_field.dart';

import 'login_view.dart';
import 'package:tastetogether/l10n/l10n_helpers.dart';

/// Reset Password screen with a reset code and new password fields.
/// Opened from the "Check your inbox" view on the Forgot Password screen.
/// The design follows the Forgot Password screen styling
/// (circle icon, 32/40 title, and 52px high fields and button).
class ResetPasswordScreen extends StatelessWidget {
  const ResetPasswordScreen({super.key});

  AuthController get controller => Get.put(AuthController(), permanent: true);

  @override
  Widget build(BuildContext context) {
    return AuthPageLayout(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 20.h,
          children: [
            Container(
              width: 64.w,
              height: 64.w,
              decoration: BoxDecoration(
                color: AppColors.border,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.lock_reset_rounded,
                size: 30.sp,
                color: AppColors.textPrimary,
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8.h,
              children: [
                Text(
                  l10n.resetPassword,
                  style: appFont(
                    fontSize: 32.sp,
                    height: 40 / 32,
                    fontWeight: FontWeight.w700,
                    letterSpacing: tracking(-0.64.sp),
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  l10n.resetPasswordSubtitle,
                  style: appFont(
                    fontSize: 15.sp,
                    height: 1.5,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
            Form(
              key: controller.resetFormKey,
              child: Column(
                spacing: 16.h,
                children: [
                  CustomTextField(
                    label: l10n.resetCode,
                    hint: l10n.resetCodeHint,
                    prefixIcon: Icons.key_outlined,
                    controller: controller.resetTokenController,
                    validator: controller.validateResetToken,
                    textInputAction: TextInputAction.next,
                  ),
                  CustomTextField(
                    label: l10n.newPassword,
                    hint: l10n.passwordAtLeast8,
                    prefixIcon: Icons.lock_outline,
                    controller: controller.resetPasswordController,
                    validator: controller.validateNewPassword,
                    isPassword: true,
                    textInputAction: TextInputAction.next,
                  ),
                  CustomTextField(
                    label: l10n.confirmNewPassword,
                    hint: l10n.reenterPassword,
                    prefixIcon: Icons.lock_outline,
                    controller: controller.resetConfirmController,
                    validator: controller.validateConfirmPassword,
                    isPassword: true,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => controller.resetPassword(),
                  ),
                ],
              ),
            ),
            // Rebuilds only the button when the loading state changes.
            Obx(
              () => CustomButton(
                text: l10n.resetPassword,
                isLoading: controller.isLoading.value,
                onPressed: controller.resetPassword,
              ),
            ),
          ],
        ),
        const Spacer(),
        AuthFooterLink(
          question: l10n.rememberedIt,
          linkText: l10n.logIn,
          onTap: () => Get.offAll(() => LoginScreen()),
        ),
      ],
    );
  }
}
