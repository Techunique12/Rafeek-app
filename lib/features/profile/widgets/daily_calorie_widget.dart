import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:rafeek_app/core/widgets/custom_text_field.dart';
import 'package:rafeek_app/features/profile/controllers/profile_controller.dart';
import 'package:rafeek_app/util/dimensions.dart';

class DailyCalorieWidget extends GetView<ProfileController> {
  const DailyCalorieWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.all(Dimensions.paddingSizeDefault.w),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(32.r),
        boxShadow: [
          BoxShadow(
            color: colorScheme.onSurface.withValues(alpha: 0.12),
            blurRadius: 12.r,
            offset: Offset(4.w, 4.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'daily_calorie_goal'.tr,
            style: TextStyle(
              fontSize: Dimensions.fontSizeDefault.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 8.h),
          Row(
            children: [
              Expanded(
                child: CustomTextField(
                  controller: controller.dailyCaloriesController,
                  focusNode: controller.dailyCaloriesFocusNode,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  autofocus: false,
                  onSubmitted: (_) {
                    controller.updateDailyCalories();
                    controller.dailyCaloriesFocusNode.unfocus();
                  },
                ),
              ),
              SizedBox(width: 8.w),
              Text(
                'profile_calories_per_day'.tr,
                style: TextStyle(fontSize: Dimensions.fontSizeSmall.sp),
              ),
            ],
          ),
          SizedBox(height: 8.h),
        ],
      ),
    );
  }
}
