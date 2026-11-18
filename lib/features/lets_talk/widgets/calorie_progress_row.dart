import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:rafeek_app/util/dimensions.dart';

class CalorieProgressRow extends StatelessWidget {
  final ColorScheme colorScheme;
  final String label;
  final int calories;
  final Color color;
  final double progress;

  const CalorieProgressRow({
    super.key,
    required this.colorScheme,
    required this.label,
    required this.calories,
    required this.color,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            '$calories ${'calories_short'.tr}',
            style: TextStyle(fontSize: Dimensions.fontSizeExtraSmall.sp),
          ),
        ),
        Expanded(
          flex: 4,
          child: LinearProgressIndicator(
            backgroundColor: colorScheme.primary.withValues(alpha: 0.1),
            valueColor: AlwaysStoppedAnimation<Color>(color),
            value: progress,
            minHeight: 12.h,
            borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge.r),
          ),
        ),

        Expanded(
          flex: 3,
          child: Text(
            label,
            textAlign: TextAlign.end,
            style: TextStyle(fontSize: Dimensions.fontSizeExtraSmall.sp),
          ),
        ),
      ],
    );
  }
}
