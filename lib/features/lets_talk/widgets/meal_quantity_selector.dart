import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:rafeek_app/core/widgets/custom_text_buttom.dart';
import 'package:rafeek_app/features/lets_talk/controllers/lets_talk_controller.dart';
import 'package:rafeek_app/util/dimensions.dart';

class MealQuantitySelector extends StatelessWidget {
  final LetsTalkController controller;

  const MealQuantitySelector({super.key, required this.controller});

  String _caloriesText(int calories) => '$calories ${'calories_short'.tr}';

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Container(
          height: 223.h,
          width: 327.w,
          padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(32.r),
            boxShadow: [
              BoxShadow(
                color: colorScheme.onSurface.withValues(alpha: 0.12),
                blurRadius: 12.r,
                offset: Offset(0, 4.h),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'select_meal_quantity'.tr,
                style: TextStyle(
                  fontSize: Dimensions.fontSizeDefault.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    style: IconButton.styleFrom(
                      backgroundColor: colorScheme.primary,
                      padding: EdgeInsets.all(Dimensions.paddingSizeDefault.sp),
                    ),
                    onPressed: controller.increaseQuantity,
                    icon: Icon(
                      Icons.add,
                      color: Colors.white,
                      size: Dimensions.iconSizeMedium.sp,
                    ),
                  ),
                  SizedBox(width: 20.w),
                  Column(
                    children: [
                      Text(
                        '${controller.quantity}',
                        style: TextStyle(
                          color: colorScheme.primary,
                          fontSize: 48.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'piece'.tr,
                        style: TextStyle(
                          fontSize: Dimensions.fontSizeSmall.sp,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(width: 20.w),
                  IconButton(
                    onPressed: controller.decreaseQuantity,
                    style: IconButton.styleFrom(
                      backgroundColor: colorScheme.onSurface.withValues(
                        alpha: 0.08,
                      ),
                      padding: EdgeInsets.all(Dimensions.paddingSizeDefault.sp),
                    ),
                    icon: Icon(
                      Icons.remove,
                      size: Dimensions.iconSizeMedium.sp,
                    ),
                  ),
                ],
              ),
              Container(
                height: 52.h,
                width: 287.w,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(Dimensions.radiusLarge.r),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'expected_calories'.tr,
                      style: TextStyle(
                        fontSize: Dimensions.fontSizeSmall.sp,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    Text(
                      _caloriesText(controller.totalCalories),
                      style: TextStyle(
                        color: colorScheme.primary,
                        fontSize: Dimensions.fontSizeLarge.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 25.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: CustomButtonWidget(
                onPressed: controller.goToDecision,
                buttonText: 'calculate_impact'.tr,
                fontSize: Dimensions.fontSizeSmall.sp,
                icon: Icons.arrow_back,
                height: 44.h,
                width: 158.5.w,
                radius: Dimensions.radiusExtraLarge.r,
                isLoading: controller.isAnalyzing,
              ),
            ),
            Expanded(
              child: CustomButtonWidget(
                onPressed: controller.backToSearch,
                buttonText: 'back'.tr,
                fontSize: Dimensions.fontSizeSmall.sp,
                height: 44.h,
                width: 158.5.w,
                transparent: true,
                isBorder: true,
                radius: Dimensions.radiusExtraLarge.r,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
