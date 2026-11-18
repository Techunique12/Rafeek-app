import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:rafeek_app/util/dimensions.dart';

class CaloriePercentageBadge extends StatelessWidget {
  final int percentage;
  final bool isHigh;
  final bool isDark;

  const CaloriePercentageBadge({
    super.key,
    required this.percentage,
    required this.isHigh,
    required this.isDark,
  });

  Color get _background {
    if (isHigh) {
      return isDark ? const Color(0xFF450A0A) : const Color(0xFFFEE2E2);
    }
    return isDark ? const Color(0xFF143D28) : const Color(0xFFDCFCE7);
  }

  Color get _foreground {
    if (isHigh) {
      return isDark ? const Color(0xFFFCA5A5) : const Color(0xFFDC2626);
    }
    return isDark ? const Color(0xFF86EFAC) : const Color(0xFF00A63E);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 28.h,
      width: 94.w,
      alignment: Alignment.center,
      padding: EdgeInsets.symmetric(horizontal: 8.w),
      decoration: BoxDecoration(
        color: _background,
        borderRadius: BorderRadius.circular(22.r),
      ),
      child: Text(
        'percentage_of_remaining'.trParams({'percent': percentage.toString()}),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: _foreground,
          fontSize: Dimensions.fontSizeExtraSmall.sp,
        ),
      ),
    );
  }
}
