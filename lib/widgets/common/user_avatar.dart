// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tastetogether/theme/appcolors.dart';

/// Initials wala gol avatar. style: 0 = sand, 1 = terracotta, 2 = charcoal
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.initials,
    this.size = 40,
    this.fontSize = 14,
    this.style = 0,
    this.color,
    this.imageUrl,
  });

  /// "Layla Hassan" -> "LH". Naam khali ho to khali string.
  static String initialsOf(String name) {
    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    return words.take(2).map((w) => w[0].toUpperCase()).join();
  }

  final String initials;
  final double size;
  final double fontSize;
  final int style;

  /// null nahi to style ki jagah ye rang (API ka avatarColor)
  final Color? color;

  /// Profile photo ka URL. null / khali ho ya load na ho to initials dikhte hain.
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = color != null
        ? (color!, AppColors.surface)
        : switch (style) {
            1 => (AppColors.primary, AppColors.surface),
            2 => (AppColors.textPrimary, AppColors.surface),
            _ => (AppColors.border, AppColors.textPrimary),
          };

    final label = Text(
      initials,
      style: TextStyle(
        fontSize: fontSize.sp,
        fontWeight: FontWeight.w700,
        color: fg,
      ),
    );
    final url = imageUrl?.trim() ?? '';

    return Container(
      width: size.r,
      height: size.r,
      alignment: Alignment.center,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: url.isEmpty
          ? label
          : Image.network(
              url,
              width: size.r,
              height: size.r,
              fit: BoxFit.cover,
              // load na ho to initials
              errorBuilder: (_, _, _) => label,
              loadingBuilder: (_, child, progress) =>
                  progress == null ? child : label,
            ),
    );
  }
}
