import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:rafeek_app/core/widgets/custom_text_buttom.dart';
import 'package:rafeek_app/features/onboarding/controllers/onboarding_controller.dart';
import 'package:rafeek_app/util/dimensions.dart';

class OnboardingBottomActions extends StatelessWidget {
  final OnboardingController controller;

  const OnboardingBottomActions({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSizeDefault.w,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [_buildLeftButton(context), _buildRightButton(context)],
      ),
    );
  }

  Widget _buildLeftButton(BuildContext context) {
    if (controller.isFirstPage) {
      return TextButton(
        onPressed: controller.skip,
        style: TextButton.styleFrom(
          foregroundColor: Colors.white,
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          fixedSize: Size(68.w, 44.h),
          padding: EdgeInsets.zero,
        ),
        child: Stack(
          alignment: Alignment.bottomRight,
          children: [
            Text(
              'skip'.tr,
              style: TextStyle(
                color: Colors.white,
                fontSize: Dimensions.fontSizeDefault.sp,
              ),
            ),
            Positioned(
              bottom: 3.h,
              child: Container(height: 0.5.h, width: 25.w, color: Colors.white),
            ),
          ],
        ),
      );
    }

    return IconButton(
      style: IconButton.styleFrom(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge.r),
          side: BorderSide(color: Theme.of(context).primaryColor),
        ),
        fixedSize: Size(68.w, 44.h),
      ),
      onPressed: controller.previousPage,
      icon: Icon(
        Icons.arrow_back,
        color: Colors.white,
        size: Dimensions.iconSizeDefault.sp,
      ),
    );
  }

  Widget _buildRightButton(BuildContext context) {
    if (controller.isLastPage) {
      return CustomButtonWidget(
        onPressed: controller.finishOnboarding,
        color: Theme.of(context).primaryColor,
        textColor: Colors.white,
        height: 44.h,
        width: 120.w,
        radius: Dimensions.radiusExtraLarge.r,
        buttonText: 'start_now'.tr,
      );
    }

    return IconButton(
      style: IconButton.styleFrom(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge.r),
        ),
        backgroundColor: Theme.of(context).primaryColor,
        fixedSize: Size(68.w, 44.h),
      ),
      onPressed: controller.nextPage,
      icon: Icon(
        Icons.arrow_forward,
        color: Colors.white,
        size: Dimensions.iconSizeDefault.sp,
      ),
    );
  }
}
