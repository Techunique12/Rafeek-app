import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:rafeek_app/core/food/domain/models/food_model.dart';
import 'package:rafeek_app/features/lets_talk/widgets/calorie_percentage_badge.dart';
import 'package:rafeek_app/util/dimensions.dart';

class FoodItemCard extends StatelessWidget {
  final FoodModel food;
  final int percentage;
  final bool isHigh;
  final bool isDark;
  final ColorScheme colorScheme;
  final VoidCallback onTap;

  const FoodItemCard({
    super.key,
    required this.food,
    required this.percentage,
    required this.isHigh,
    required this.isDark,
    required this.colorScheme,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final calories = food.calories.round();

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(19.r),
      child: Container(
        height: 81.h,
        width: 327.w,
        padding: const EdgeInsets.all(16),
        margin: EdgeInsets.only(bottom: 10.h),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(19.r),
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
                  percentage: percentage,
                  isHigh: isHigh,
                  isDark: isDark,
                ),
              ],
            ),
            SizedBox(height: 5.h),

            Text(
              '${food.unit} ${food.servingGrams} ${'gram'.tr} = $calories ${'sos_calories'.tr}',
              style: TextStyle(
                color: colorScheme.onSurfaceVariant,
                fontSize: Dimensions.fontSizeExtraSmall.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
