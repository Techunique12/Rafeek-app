import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rafeek_app/util/dimensions.dart';

class SocialLoginWidget extends StatelessWidget {
  final String image;
  final VoidCallback? onTap;

  const SocialLoginWidget({super.key, required this.image, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge.r),
      child: Container(
        padding: EdgeInsets.all(Dimensions.paddingSizeSmall.sp),
        decoration: BoxDecoration(
          border: Border.all(color: Theme.of(context).highlightColor),
          borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge.r),
        ),
        child: Image.asset(
          image,
          color: Theme.of(context).textTheme.bodyMedium?.color,
          fit: BoxFit.contain,
          width: 24.w,
          height: 24.w,
        ),
      ),
    );
  }
}
