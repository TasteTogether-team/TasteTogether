// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tastetogether/l10n/l10n_helpers.dart';
import 'package:tastetogether/theme/appcolors.dart';

/// Poori app ke saare snackbars yahin se bante hain.
/// Colors AppColors se aate hain, is liye light/dark dono mein theme ke hisaab se.
class AppSnack {
  AppSnack._();

  static void success(
    String message, {
    String? title,
    SnackPosition position = SnackPosition.BOTTOM,
  }) =>
      _show(title ?? l10n.success, message, AppColors.successBg, AppColors.snackText, position);

  static void error(
    String message, {
    String? title,
    SnackPosition position = SnackPosition.BOTTOM,
  }) =>
      _show(title ?? l10n.error, message, AppColors.errorBg, AppColors.snackText, position);

  /// Neutral message (na success, na error). Light mein charcoal, dark mein
  /// off-white box, taake dono mein background se alag nazar aaye.
  static void info(
    String message, {
    String? title,
    SnackPosition position = SnackPosition.BOTTOM,
    void Function(GetSnackBar)? onTap,
  }) =>
      _show(
        title ?? 'TasteTogether',
        message,
        AppColors.textPrimary,
        AppColors.background,
        position,
        onTap: onTap,
      );

  static void _show(
    String title,
    String message,
    Color bg,
    Color text,
    SnackPosition position, {
    void Function(GetSnackBar)? onTap,
  }) {
    Get.snackbar(
      title,
      message,
      snackPosition: position,
      backgroundColor: bg,
      colorText: text,
      onTap: onTap,
    );
  }
}
