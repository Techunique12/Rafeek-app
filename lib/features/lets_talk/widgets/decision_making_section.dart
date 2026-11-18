import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'package:rafeek_app/core/widgets/custom_text_buttom.dart';
import 'package:rafeek_app/features/lets_talk/controllers/lets_talk_controller.dart';
import 'package:rafeek_app/features/lets_talk/widgets/calorie_progress_row.dart';
import 'package:rafeek_app/util/dimensions.dart';

class DecisionMakingSection extends StatelessWidget {
  final LetsTalkController controller;

  const DecisionMakingSection({super.key, required this.controller});

  String _remainingText(int calories) {
    return 'remaining_calories_value'.trParams({'count': calories.toString()});
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final dark = Get.isDarkMode;

    final badgeBackground = dark
        ? const Color(0xFF143D28)
        : const Color(0xFFDCFCE7);

    final badgeForeground = dark
        ? const Color(0xFF86EFAC)
        : const Color(0xFF00A63E);

    return Column(
      children: [
        Container(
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
            children: [
              // Section Header.
              Row(
                children: [
                  Text(
                    'decision_analysis'.tr,
                    style: TextStyle(
                      fontSize: Dimensions.fontSizeDefault.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(width: 5.w),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        'choose_one_decision'.tr,
                        maxLines: 1,
                        style: TextStyle(fontSize: Dimensions.fontSizeSmall.sp),
                      ),
                    ),
                  ),
                ],
              ),

              // Full Quantity Option.
              InkWell(
                onTap: () => controller.selectDecision(1),
                borderRadius: BorderRadius.circular(Dimensions.radiusLarge.r),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                  margin: EdgeInsets.only(top: 10.h),
                  decoration: BoxDecoration(
                    color: controller.decisionNumber == 1
                        ? colorScheme.error.withValues(alpha: 0.1)
                        : colorScheme.onSurface.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(
                      Dimensions.radiusLarge.r,
                    ),
                    border: controller.decisionNumber == 1
                        ? Border.all(color: colorScheme.error)
                        : null,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'full_quantity_with_count'.trParams({
                              'count': controller.quantity.toString(),
                              'unit': controller.unit,
                            }),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: Dimensions.fontSizeSmall.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEF3C6),
                                borderRadius: BorderRadius.circular(
                                  Dimensions.radiusExtraLarge.r,
                                ),
                              ),
                              child: Text(
                                _remainingText(controller.remainingAfterFull),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: colorScheme.primary,
                                  fontSize: Dimensions.fontSizeExtraSmall.sp,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 3.h),

                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text:
                                  '${controller.remainingAfterFull} ${'calories_short'.tr}',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            WidgetSpan(child: SizedBox(width: 20.w)),
                            TextSpan(
                              text: 'calories_value'.tr,
                              children: [
                                TextSpan(
                                  text: controller.fullCalories.toString(),
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ],
                          style: TextStyle(
                            color: colorScheme.onSurface,
                            fontSize: Dimensions.fontSizeExtraSmall.sp,
                          ),
                          text: 'after_meal'.tr,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Medium Quantity Option.
              InkWell(
                onTap: () => controller.selectDecision(2),
                borderRadius: BorderRadius.circular(Dimensions.radiusLarge.r),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                  margin: EdgeInsets.symmetric(vertical: 10.h),
                  decoration: BoxDecoration(
                    color: controller.decisionNumber == 2
                        ? colorScheme.error.withValues(alpha: 0.1)
                        : colorScheme.onSurface.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(
                      Dimensions.radiusLarge.r,
                    ),
                    border: controller.decisionNumber == 2
                        ? Border.all(color: const Color(0xFFFFB15A))
                        : null,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 6.w,
                        runSpacing: 8.h,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            'medium_option'.tr,
                            style: TextStyle(
                              color: colorScheme.primary,
                              fontSize: Dimensions.fontSizeSmall.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.primary.withValues(
                                alpha: 0.15,
                              ),
                              borderRadius: BorderRadius.circular(
                                Dimensions.radiusLarge.r,
                              ),
                            ),
                            child: Text(
                              'suggested'.tr,
                              style: TextStyle(
                                color: colorScheme.primary,
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Container(
                            constraints: BoxConstraints(maxWidth: 140.w),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: badgeBackground,
                              borderRadius: BorderRadius.circular(
                                Dimensions.radiusLarge.r,
                              ),
                            ),
                            child: Text(
                              _remainingText(controller.remainingAfterMedium),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: badgeForeground,
                                fontSize: Dimensions.fontSizeExtraSmall.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        'enjoy_without_worry'.tr,
                        style: TextStyle(
                          fontSize: Dimensions.fontSizeExtraSmall.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 5.h),
                      Wrap(
                        spacing: 15.w,
                        runSpacing: 5.h,
                        children: [
                          Text(
                            'calories_value'.trParams({
                              'count': controller.mediumCalories.toString(),
                            }),
                            style: TextStyle(
                              fontSize: Dimensions.fontSizeExtraSmall.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${'calories_saved'.tr}: '
                            '${controller.savedCalories} '
                            '${'calories_short'.tr}',
                            style: TextStyle(
                              color: colorScheme.primary,
                              fontSize: Dimensions.fontSizeExtraSmall.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.all(10),
                        margin: EdgeInsets.only(top: 5.h),
                        decoration: BoxDecoration(
                          color: colorScheme.primary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(
                            Dimensions.radiusDefault.r,
                          ),
                        ),
                        child: Text(
                          'meal_decision_message'.trParams({
                            'count': controller.remainingAfterMedium.toString(),
                          }),
                          style: TextStyle(
                            fontSize: Dimensions.fontSizeExtraSmall.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Today's Decision Impact.
              Text(
                'decision_impact_today'.tr,
                style: TextStyle(
                  fontSize: Dimensions.fontSizeSmall.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 10.h),
              CalorieProgressRow(
                colorScheme: colorScheme,
                label: 'total_consumed'.tr,
                calories: controller.consumedCalories,
                color: const Color(0xFF51A2FF),
                progress: (controller.consumedCalories / 2000).clamp(0.0, 1.0),
              ),
              SizedBox(height: 5.h),
              CalorieProgressRow(
                colorScheme: colorScheme,
                label: 'full_quantity'.tr,
                calories: controller.chosenCalories,
                color: const Color(0xFFFF6467),
                progress: (controller.chosenCalories / 2000).clamp(0.0, 1.0),
              ),
            ],
          ),
        ),

        SizedBox(height: 25.h),

        // Action Buttons.
        Row(
          children: [
            Expanded(
              flex: 185,
              child: CustomButtonWidget(
                onPressed: controller.saveMeal,
                buttonText: 'calculate_and_log_meal'.tr,
                fontSize: Dimensions.fontSizeSmall.sp,
                height: 44.h,
                width: double.infinity,
                radius: Dimensions.radiusExtraLarge.r,
                isLoading: controller.isSavingMeal,
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              flex: 132,
              child: CustomButtonWidget(
                onPressed: controller.backToQuantity,
                buttonText: 'change_quantity'.tr,
                fontSize: Dimensions.fontSizeSmall.sp,
                height: 44.h,
                width: double.infinity,
                transparent: true,
                isBorder: true,
                radius: Dimensions.radiusExtraLarge.r,
              ),
            ),
          ],
        ),

        SizedBox(height: 25.h),
      ],
    );
  }
}
