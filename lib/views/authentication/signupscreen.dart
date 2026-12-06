
// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'package:tastetogether/theme/appcolors.dart';
import 'package:tastetogether/viewmodels/authentication/auth_viewmodel.dart';
import 'package:tastetogether/views/authentication/login_view.dart';

import '../../widgets/auth/auth_footer_link.dart';
import '../../widgets/auth/auth_page_layout.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/custom_text_field.dart';
import 'package:tastetogether/l10n/l10n_helpers.dart';

/// Screen 3 of 4 - Sign Up.
class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key});

  // Creates the controller or reuses the existing registered instance.
  AuthController get controller => Get.put(AuthController(), permanent: true);

  @override
  Widget build(BuildContext context) {
    return AuthPageLayout(
      children: [
        SizedBox(height: 4.h),

        // Screen heading
        Text(
          l10n.createAccount,
          style: appFont(
            fontSize: 32.sp,
            height: 40 / 32,
            fontWeight: FontWeight.w700,
            letterSpacing: tracking(-0.64.sp),
            color: AppColors.textPrimary,
          ),
        ),

        SizedBox(height: 8.h),

        // Screen description
        Text(
          l10n.joinCommunity,
          style: appFont(
            fontSize: 15.sp,
            height: 1.5,
            fontWeight: FontWeight.w400,
            color: AppColors.textMuted,
          ),
        ),

        SizedBox(height: 24.h),

        // Signup form with field validation
        Form(
          key: controller.signupFormKey,
          child: Column(
            children: [
              // Full name field
              CustomTextField(
                label: l10n.fullName,
                hint: l10n.fullNameHint,
                prefixIcon: Icons.person_outline,
                controller: controller.fullNameController,
                validator: controller.validateRequired,
                keyboardType: TextInputType.name,
                textCapitalization: TextCapitalization.words,
              ),

              SizedBox(height: 14.h),

              // Username field
              CustomTextField(
                label: l10n.username,
                hint: 'choose_a_username',
                prefixIcon: Icons.alternate_email,
                controller: controller.usernameController,
                validator: controller.validateUsername,
              ),

              SizedBox(height: 14.h),

              // Email field
              CustomTextField(
                label: l10n.email,
                hint: l10n.emailHint,
                prefixIcon: Icons.mail_outline,
                controller: controller.signupEmailController,
                validator: controller.validateEmail,
                keyboardType: TextInputType.emailAddress,
              ),

              SizedBox(height: 14.h),

              // Password field
              CustomTextField(
                label: l10n.password,
                hint: l10n.passwordAtLeast8,
                prefixIcon: Icons.lock_outline,
                controller: controller.signupPasswordController,
                validator: controller.validateNewPassword,
                isPassword: true,
              ),

              SizedBox(height: 14.h),

              // Confirm password field
              CustomTextField(
                label: l10n.confirmPassword,
                hint: l10n.reenterPassword,
                prefixIcon: Icons.lock_outline,
                controller: controller.confirmPasswordController,
                validator: controller.validateSignupConfirmPassword,
                isPassword: true,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => controller.signup(),
              ),
            ],
          ),
        ),

        SizedBox(height: 22.h),

        // Rebuilds the button when the loading state changes.
        Obx(
          () => CustomButton(
            text: l10n.createAccount,
            isLoading: controller.isLoading.value,
            onPressed: controller.signup,
          ),
        ),

        const Spacer(),

        // Navigation to the login screen.
        AuthFooterLink(
          question: l10n.alreadyHaveAccount,
          linkText: l10n.logIn,
          onTap: () => Get.off(() => LoginScreen()),
        ),
      ],
    );
  }
}
