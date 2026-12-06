// ignore_for_file: deprecated_member_use
import 'dart:io';
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tastetogether/theme/appcolors.dart';
import 'package:tastetogether/l10n/l10n_helpers.dart';

/// Select ki hui photo + remove button
class SelectedPhotoTile extends StatelessWidget {
  const SelectedPhotoTile({
    super.key,
    required this.path,
    required this.onRemove,
  });

  final String path;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 88.r,
      height: 88.r,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14.r),
              child: Image.file(File(path), fit: BoxFit.cover),
            ),
          ),
          PositionedDirectional(
            top: -8.r,
            end: -8.r,
            child: GestureDetector(
              onTap: onRemove,
              child: Container(
                width: 28.r,
                height: 28.r,
                decoration: BoxDecoration(
                  color: AppColors.textPrimary,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.background, width: 2),
                ),
                child: Icon(Icons.close, size: 14.r, color: AppColors.surface),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Dashed border wala "Add photo" dabba
class AddPhotoTile extends StatelessWidget {
  const AddPhotoTile({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: CustomPaint(
        painter: DashedBorderPainter(radius: 14.r),
        child: SizedBox(
          width: 88.r,
          height: 88.r,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 4.h,
            children: [
              Icon(
                Icons.photo_camera_outlined,
                size: 24.r,
                color: AppColors.primaryDeep,
              ),
              Text(
                l10n.addPhoto,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryDeep,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DashedBorderPainter extends CustomPainter {
  DashedBorderPainter({required this.radius});

  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
      );
    const dash = 6.0;
    const gap = 4.0;
    for (final PathMetric m in path.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, d + dash), paint);
        d += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant DashedBorderPainter old) => old.radius != radius;
}
