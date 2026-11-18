import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rafeek_app/util/dimensions.dart';

class CustomSegmentedControl<T extends Object> extends StatelessWidget {
  final T groupValue;
  final Map<T, String> labels;
  final ValueChanged<T> onValueChanged;
  final Color? backgroundColor;
  final Color? thumbColor;
  final Color? selectedTextColor;
  final Color? unselectedTextColor;

  const CustomSegmentedControl({
    super.key,
    required this.groupValue,
    required this.labels,
    required this.onValueChanged,
    this.backgroundColor,
    this.thumbColor,
    this.selectedTextColor,
    this.unselectedTextColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return CupertinoSlidingSegmentedControl<T>(
      groupValue: groupValue,
      backgroundColor:
          backgroundColor ?? theme.colorScheme.surfaceContainerHighest,
      thumbColor: thumbColor ?? theme.colorScheme.surface,
      padding: EdgeInsets.all(4.w),
      children: {
        for (final entry in labels.entries)
          entry.key: Padding(
            padding: EdgeInsets.symmetric(vertical: 10.h),
            child: Text(
              entry.value,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: Dimensions.fontSizeSmall.sp,
                fontWeight: FontWeight.w600,
                color: entry.key == groupValue
                    ? selectedTextColor ?? theme.primaryColor
                    : unselectedTextColor ?? theme.colorScheme.onSurface,
              ),
            ),
          ),
      },
      onValueChanged: (value) {
        if (value != null) {
          onValueChanged(value);
        }
      },
    );
  }
}
