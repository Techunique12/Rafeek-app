import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rafeek_app/util/dimensions.dart';
import 'package:shimmer/shimmer.dart';

class LoadingWidget extends StatelessWidget {
  const LoadingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final baseColor = isDark
        ? const Color(0xFF303030)
        : const Color(0xFFEDEFF2);

    final highlightColor = isDark
        ? const Color(0xFF3A3A3A)
        : const Color(0xFFF4F5F6);

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      period: const Duration(milliseconds: 1400),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: Dimensions.paddingSizeExtraLarge.w,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPlaceholder(
                context,
                height: 68.h,
                width: 327.w,
                radius: 32.r,
                color: baseColor,
              ),
              SizedBox(height: 12.h),
              _buildPlaceholder(
                context,
                height: 27.h,
                width: 112.w,
                radius: 10.r,
                color: baseColor,
              ),
              SizedBox(height: 12.h),
              _buildPlaceholder(
                context,
                height: 200.h,
                width: 327.w,
                radius: 32.r,
                color: baseColor,
              ),
              SizedBox(height: 15.h),
              _buildPlaceholder(
                context,
                height: 95.h,
                width: 327.w,
                radius: 32.r,
                color: baseColor,
              ),
              SizedBox(height: 15.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildPlaceholder(
                    context,
                    height: 127.h,
                    width: 152.w,
                    radius: 32.r,
                    color: baseColor,
                  ),
                  _buildPlaceholder(
                    context,
                    height: 127.h,
                    width: 152.w,
                    radius: 32.r,
                    color: baseColor,
                  ),
                ],
              ),
              SizedBox(height: 15.h),
              _buildPlaceholder(
                context,
                height: 102.h,
                width: 327.w,
                radius: 24.r,
                color: baseColor,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholder(
    BuildContext context, {
    required double height,
    required double width,
    required double radius,
    required Color color,
  }) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: Theme.of(
              context,
            ).colorScheme.onSurface.withValues(alpha: 0.12),
            blurRadius: 12.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
    );
  }
}
