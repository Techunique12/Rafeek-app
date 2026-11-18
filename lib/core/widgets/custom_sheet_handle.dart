import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomSheetHandle extends StatelessWidget {
  final double? width;
  final double? height;
  final double? topMargin;
  final double? bottomMargin;
  final Color? color;

  const CustomSheetHandle({
    super.key,
    this.width,
    this.height,
    this.topMargin,
    this.bottomMargin,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: (width ?? 40).w,
      height: (height ?? 4).h,
      margin: EdgeInsets.only(
        top: (topMargin ?? 12).h,
        bottom: (bottomMargin ?? 16).h,
      ),
      decoration: BoxDecoration(
        color: color ?? Colors.grey.shade400,
        borderRadius: BorderRadius.circular(10.r),
      ),
    );
  }
}
