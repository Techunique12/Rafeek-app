import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'package:rafeek_app/features/dashboard/controllers/dashboard_controller.dart';
import 'package:rafeek_app/features/dashboard/widgets/gradient_progress_widget.dart';
import 'package:rafeek_app/util/dimensions.dart';
import 'package:rafeek_app/util/images.dart';

class CaloriesCardWidget extends StatelessWidget {
  const CaloriesCardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DashboardController>(
      builder: (dashboardController) {
        return Container(
          height: 200.h,
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: Dimensions.paddingSizeLarge,
            vertical: 15.h,
          ),
          decoration: BoxDecoration(
            color: const Color(0xff2B201C),
            borderRadius: BorderRadius.circular(32.r),
            boxShadow: [
              BoxShadow(
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.12),
                blurRadius: 12.r,
                offset: Offset(0, 4.h),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildCalorieInfo(
                      value: '${dashboardController.calorieGoal} Kcal',
                      label: 'goal'.tr,
                    ),

                    SizedBox(height: 8.h),

                    _buildCalorieInfo(
                      value: '${dashboardController.consumedCalories} Kcal',
                      label: 'eaten'.tr,
                    ),

                    SizedBox(height: 10.h),

                    _buildNutritionProgress(
                      label: 'protein'.tr,
                      value: dashboardController.consumedProtein,
                      goal: dashboardController.proteinGoal,
                      progress: dashboardController.proteinProgress,
                      color: const Color(0xffF5A623),
                    ),

                    SizedBox(height: 6.h),

                    _buildNutritionProgress(
                      label: 'carbs'.tr,
                      value: dashboardController.consumedCarbs,
                      goal: dashboardController.carbsGoal,
                      progress: dashboardController.carbsProgress,
                      color: const Color(0xff4ADE80),
                    ),

                    SizedBox(height: 6.h),

                    _buildNutritionProgress(
                      label: 'fats'.tr,
                      value: dashboardController.consumedFat,
                      goal: dashboardController.fatGoal,
                      progress: dashboardController.fatProgress,
                      color: const Color(0xff60A5FA),
                    ),
                  ],
                ),
              ),

              SizedBox(width: 12.w),

              Expanded(child: _buildCaloriesProgress(dashboardController)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCalorieInfo({required String value, required String label}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            value,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white,
              fontSize: Dimensions.fontSizeSmall.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        SizedBox(width: 4.w),
        Text(
          label,
          style: TextStyle(
            color: Colors.white,
            fontSize: Dimensions.fontSizeSmall.sp,
          ),
        ),
      ],
    );
  }

  Widget _buildNutritionProgress({
    required String label,
    required int value,
    required int goal,
    required double progress,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                color: Colors.white,
                fontSize: Dimensions.fontSizeExtraSmall.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '$value/${goal}g',
              style: TextStyle(
                color: Colors.white,
                fontSize: Dimensions.fontSizeExtraSmall.sp,
              ),
            ),
          ],
        ),

        SizedBox(height: 3.h),

        ClipRRect(
          borderRadius: BorderRadius.circular(10.r),
          child: LinearProgressIndicator(
            minHeight: 6.h,
            value: progress,
            color: color,
            backgroundColor: const Color(0xff0D3E2A),
          ),
        ),
      ],
    );
  }

  Widget _buildCaloriesProgress(DashboardController controller) {
    return Stack(
      alignment: Alignment.center,
      children: [
        GradientCircularProgress(
          progress: controller.calorieProgress,
          size: 125,
          strokeWidth: 15,
        ),

        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(Images.caloriesImage, height: 13.h),

            SizedBox(height: 2.h),

            Text(
              controller.remainingCalories.toString(),
              style: TextStyle(
                fontSize: Dimensions.fontSizeLarge.sp,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),

            Text(
              'remaining'.tr,
              style: TextStyle(
                fontSize: 10.sp,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
