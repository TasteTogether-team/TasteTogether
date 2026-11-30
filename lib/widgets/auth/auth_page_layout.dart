// Used in 4 screens: Login, Sign Up, Forgot Password, Reset Password.
// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:tastetogether/theme/appcolors.dart';

class AuthPageLayout extends StatelessWidget {
  const AuthPageLayout({super.key, required this.children, this.onBack});

  final List<Widget> children;

  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [

            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(24.w, 0, 24.w, 20.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 56.h,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: IconButton(
                          onPressed: onBack ?? () => Get.back(),
                          padding: EdgeInsets.zero,
                          alignment: Alignment.centerLeft,
                          constraints: BoxConstraints(
                            minWidth: 44.w,
                            minHeight: 44.h,
                          ),
                          icon: Icon(
                            Icons.arrow_back,
                            size: 24.sp,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                    ...children,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
