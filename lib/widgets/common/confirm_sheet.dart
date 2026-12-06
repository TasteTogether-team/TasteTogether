// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:tastetogether/theme/appcolors.dart';
import 'package:tastetogether/l10n/l10n_helpers.dart';

/// Neeche se aane wali "Are you sure?" sheet (Block confirm, Mute confirm).
/// Design: title 22 bold, message 15 muted, bara terracotta button, neeche Cancel.
class ConfirmSheet extends StatelessWidget {
  const ConfirmSheet({
    super.key,
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.onConfirm,
    this.cancelLabel,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final String? cancelLabel;

  /// Confirm dabane par pehle sheet band hoti hai, phir ye chalta hai
  final VoidCallback onConfirm;

  static Future<void> show({
    required String title,
    required String message,
    required String confirmLabel,
    required VoidCallback onConfirm,
    String? cancelLabel,
  }) {
    return Get.bottomSheet(
      ConfirmSheet(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        onConfirm: onConfirm,
      ),
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14.r),
    );
    final labelStyle = TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w700);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(24.w, 28.h, 24.w, 16.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 22.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            Padding(
              padding: EdgeInsets.only(top: 8.h),
              child: Text(
                message,
                style: TextStyle(
                  fontSize: 15.sp,
                  height: 1.5,
                  color: AppColors.textMuted,
                ),
              ),
            ),
            SizedBox(height: 24.h),
            SizedBox(
              width: double.infinity,
              height: 52.h,
              child: ElevatedButton(
                onPressed: () {
                  Get.back(); // pehle sheet band, phir action
                  onConfirm();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.surface,
                  elevation: 0,
                  shape: buttonShape,
                ),
                child: Text(confirmLabel, style: labelStyle),
              ),
            ),
            SizedBox(height: 8.h),
            SizedBox(
              width: double.infinity,
              height: 52.h,
              child: OutlinedButton(
                onPressed: Get.back,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textPrimary,
                  side:  BorderSide(
                    color: AppColors.fieldBorder,
                    width: 1.5,
                  ),
                  shape: buttonShape,
                ),
                child: Text(cancelLabel ?? l10n.cancel, style: labelStyle),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
