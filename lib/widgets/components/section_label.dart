// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:tastetogether/theme/appcolors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tastetogether/l10n/l10n_helpers.dart';

/// Small grey heading above a card: "ACCOUNT", "SUPPORT", "FREQUENTLY ASKED".
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 28.h,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Text(
          text.toUpperCase(),
          style: appFont(
            fontSize: 13.sp,
            fontWeight: FontWeight.w700,
            letterSpacing: tracking(0.52.sp),
            color: AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}
