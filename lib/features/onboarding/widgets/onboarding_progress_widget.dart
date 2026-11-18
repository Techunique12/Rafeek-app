import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:rafeek_app/features/onboarding/controllers/onboarding_controller.dart';

class OnboardingProgressWidget extends GetView<OnboardingController> {
  const OnboardingProgressWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(controller.pageCount, (index) {
        final bool isActive = index == controller.currentPage.value;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: EdgeInsets.symmetric(horizontal: 2.w),
          width: isActive ? 24.w : 14.w,
          height: 8.h,
          decoration: BoxDecoration(
            color: isActive ? Theme.of(context).primaryColor : Colors.white,
            borderRadius: BorderRadius.circular(10.r),
          ),
        );
      }),
    );
  }
}
