import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rafeek_app/util/dimensions.dart';

class CustomValidatorWidget extends StatelessWidget {
  final String message;
  final Color? color;
  final IconData icon;

  const CustomValidatorWidget({
    super.key,
    required this.message,
    this.color,
    this.icon = Icons.error_outline,
  });

  @override
  Widget build(BuildContext context) {
    final errorColor = color ?? Theme.of(context).colorScheme.error;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(
          context,
        ).colorScheme.errorContainer.withValues(alpha: 0.1),
        border: Border.all(color: errorColor),
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault.r),
      ),
      padding: EdgeInsets.all(Dimensions.paddingSizeDefault),
      margin: EdgeInsets.only(top: 6.h, left: 4.w),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: Dimensions.iconSizeDefault.sp, color: errorColor),

          SizedBox(width: 5.w),

          Expanded(
            child: Text(
              message,
              style: TextStyle(fontSize: Dimensions.fontSizeSmall.sp),
            ),
          ),
        ],
      ),
    );
  }
}
