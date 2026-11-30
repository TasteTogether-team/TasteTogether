// Used in 5 screens: Login, Sign Up, Forgot Password, Reset Password, Edit Profile.
// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tastetogether/theme/appcolors.dart';

class CustomTextField extends StatefulWidget {
  const CustomTextField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    this.prefixIcon,
    this.validator,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.textCapitalization = TextCapitalization.none,
    this.onFieldSubmitted,
    this.isPassword = false,
    this.maxLines = 1,
    this.maxLength,
  });

  final String label;
  final String hint;
  final IconData? prefixIcon;
  final TextEditingController controller;
  final FormFieldValidator<String>? validator;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final TextCapitalization textCapitalization;
  final ValueChanged<String>? onFieldSubmitted;
  final bool isPassword;
  final int maxLines;
  final int? maxLength;

  @override
  State<CustomTextField> createState() => CustomTextFieldState();
}

class CustomTextFieldState extends State<CustomTextField> {
  bool obscure = true;

  OutlineInputBorder border(Color color, double width) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(14.r),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isMultiline = widget.maxLines > 1;
    final bool hasIcon = widget.prefixIcon != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: GoogleFonts.dmSans(
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 6.h),
        TextFormField(
          controller: widget.controller,
          validator: widget.validator,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          textCapitalization: widget.textCapitalization,
          onFieldSubmitted: widget.onFieldSubmitted,
          obscureText: widget.isPassword && obscure,

          minLines: widget.maxLines,
          maxLines: widget.maxLines,
          maxLength: widget.maxLength,

          autovalidateMode: AutovalidateMode.onUserInteraction,
          cursorColor: AppColors.primary,

          style: isMultiline
              ? GoogleFonts.dmSans(
                  fontSize: 16.sp,
                  color: AppColors.textPrimary,
                ).copyWith(fontSize: 15.sp, height: 22 / 15)
              : GoogleFonts.dmSans(
                  fontSize: 16.sp,
                  color: AppColors.textPrimary,
                ),
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: isMultiline
                ? GoogleFonts.dmSans(
                    fontSize: 16.sp,
                    color: AppColors.textMuted,
                  ).copyWith(fontSize: 15.sp)
                : GoogleFonts.dmSans(
                    fontSize: 16.sp,
                    color: AppColors.textMuted,
                  ),
            filled: true,
            fillColor: AppColors.surface,

            counterText: '',
            contentPadding: isMultiline

                ? EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 28.h)
                : EdgeInsets.symmetric(
                    horizontal: hasIcon ? 0 : 16.w,
                    vertical: 15.h,
                  ),

            prefixIcon: hasIcon
                ? Padding(
                    padding: EdgeInsets.only(left: 16.w, right: 12.w),
                    child: Icon(
                      widget.prefixIcon,
                      size: 20.sp,
                      color: AppColors.textMuted,
                    ),
                  )
                : null,
            prefixIconConstraints: const BoxConstraints(),
            suffixIcon: widget.isPassword
                ? IconButton(
                    onPressed: () => setState(() => obscure = !obscure),
                    icon: Icon(
                      obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 20.sp,
                      color: AppColors.textMuted,
                    ),
                  )
                : null,
            errorStyle: GoogleFonts.dmSans(
              fontSize: 12.sp,
              color: AppColors.primaryDeep,
            ),
            errorMaxLines: 2,
            enabledBorder: border(AppColors.fieldBorder, 1),
            focusedBorder: border(AppColors.primary, 2),
            errorBorder: border(AppColors.primaryDeep, 1),
            focusedErrorBorder: border(AppColors.primaryDeep, 2),
          ),
        ),
      ],
    );
  }
}
