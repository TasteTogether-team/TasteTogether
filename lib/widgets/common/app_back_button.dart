// Used in 7 screens: Dish Details, Restaurant Details, All Dishes, All Reviews, Public Profile, Followers, Notifications.
// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Back',
      onPressed: Get.back,
      icon: Icon(Icons.arrow_back_rounded, size: 24.r),
    );
  }
}
