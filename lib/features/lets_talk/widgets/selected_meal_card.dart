import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:rafeek_app/features/lets_talk/controllers/lets_talk_controller.dart';
import 'package:rafeek_app/features/lets_talk/widgets/calorie_percentage_badge.dart';
import 'package:rafeek_app/util/dimensions.dart';

class SelectedMealCard extends StatelessWidget {
  final LetsTalkController controller;

  const SelectedMealCard({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final food = controller.selectedFood!;
    final calories = controller.totalCalories;

    return Container(
      width: 327.w,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge.r),
        boxShadow: [
          BoxShadow(
            color: colorScheme.onSurface.withValues(alpha: 0.12),
            blurRadius: 12.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  food.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: Dimensions.fontSizeSmall.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              CaloriePercentageBadge(
                percentage: controller.percentageOfRemaining(calories),
                isHigh: controller.isHighRemaining(calories),
                isDark: Get.isDarkMode,
              ),
            ],
          ),
          SizedBox(height: 5.h),
          Text(
            'one_piece_calories'.trParams({
              'calories': food.calories.round().toString(),
            }),
            style: TextStyle(fontSize: Dimensions.fontSizeExtraSmall.sp),
          ),
        ],
      ),
    );
  }
}
