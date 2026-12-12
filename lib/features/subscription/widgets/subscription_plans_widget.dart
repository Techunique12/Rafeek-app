import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:rafeek_app/core/widgets/custom_sheet_handle.dart';

import 'package:rafeek_app/core/widgets/custom_text_buttom.dart';
import 'package:rafeek_app/features/subscription/controllers/subscription_controller.dart';
import 'package:rafeek_app/util/dimensions.dart';
import 'package:rafeek_app/util/images.dart';

class SubscriptionPlansWidget extends StatefulWidget {
  const SubscriptionPlansWidget({super.key});

  @override
  State<SubscriptionPlansWidget> createState() =>
      _SubscriptionPlansWidgetState();
}

class _SubscriptionPlansWidgetState extends State<SubscriptionPlansWidget> {
  int selectedPlanIndex = 0;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: 750.h,
      child: GetBuilder<SubscriptionController>(
        builder: (controller) {
          final subscription = controller.subscriptionPlan;
          final plans = subscription?.plans ?? [];
          final features = subscription?.features ?? [];
          if (controller.isLoading) {
            return Center(child: CircularProgressIndicator.adaptive());
          }
          if (plans.isEmpty) {
            return Center(
              child: Text(
                'no_subscription_plans'.tr,
                style: TextStyle(fontSize: Dimensions.fontSizeDefault.sp),
              ),
            );
          }

          // Keep the selected index valid if the plans change.
          if (selectedPlanIndex >= plans.length) {
            selectedPlanIndex = 0;
          }

          return Padding(
            padding: EdgeInsets.symmetric(
              horizontal: Dimensions.paddingSizeSmall,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Bottom sheet handle.
                Center(child: CustomSheetHandle()),

                // Premium title.
                Row(
                  children: [
                    Image.asset(
                      Images.premium2,
                      width: Dimensions.iconSizeLarge.w,
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        'rafeek_premium'.tr,
                        style: TextStyle(
                          fontSize: Dimensions.fontSizeLarge.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 5.h),

                Text(
                  'rafeek_premium_description'.tr,
                  style: TextStyle(
                    fontSize: Dimensions.fontSizeSmall.sp,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),

                SizedBox(height: 14.h),

                // Features comparison table.
                Container(
                  padding: EdgeInsets.only(top: Dimensions.paddingSizeDefault),
                  decoration: BoxDecoration(
                    color: colorScheme.onSurface.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(28.r),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 4.h,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: Text(
                                'feature'.tr,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: Dimensions.fontSizeExtraSmall.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                'free'.tr,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: Dimensions.fontSizeExtraSmall.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                'Premium',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: colorScheme.primary,
                                  fontSize: Dimensions.fontSizeExtraSmall.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // SizedBox(height: 10.h),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.fromLTRB(8.w, 8.h, 8.w, 0),
                        decoration: BoxDecoration(
                          color: colorScheme.surface,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(20.r),
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: features.map((feature) {
                            return _buildFeatureRow(
                              feature.label,
                              isFree: feature.isFree,
                              colorScheme: colorScheme,
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 10.h),

                // Select subscription plan.
                Container(
                  height: 52.h,
                  padding: EdgeInsets.all(4.w),
                  decoration: BoxDecoration(
                    color: colorScheme.onSurface.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(18.r),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final itemWidth = constraints.maxWidth / plans.length;

                      final isRtl =
                          Directionality.of(context) == TextDirection.rtl;

                      return Stack(
                        children: [
                          AnimatedPositioned(
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeInOut,
                            top: 0,
                            bottom: 0,
                            width: itemWidth,
                            left: isRtl ? null : selectedPlanIndex * itemWidth,
                            right: isRtl ? selectedPlanIndex * itemWidth : null,
                            child: Container(
                              decoration: BoxDecoration(
                                color: colorScheme.primary,
                                borderRadius: BorderRadius.circular(14.r),
                              ),
                            ),
                          ),

                          Row(
                            children: plans.asMap().entries.map((entry) {
                              final index = entry.key;
                              final plan = entry.value;
                              final isSelected = selectedPlanIndex == index;

                              return Expanded(
                                child: Semantics(
                                  button: true,
                                  selected: isSelected,
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () {
                                      setState(() {
                                        selectedPlanIndex = index;
                                      });
                                    },
                                    child: Center(
                                      child: AnimatedDefaultTextStyle(
                                        duration: const Duration(
                                          milliseconds: 180,
                                        ),
                                        style: TextStyle(
                                          fontSize: Dimensions.fontSizeSmall.sp,
                                          fontWeight: FontWeight.w600,
                                          color: isSelected
                                              ? Colors.white
                                              : colorScheme.onSurface,
                                        ),
                                        child: Text(
                                          plan.label,
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      );
                    },
                  ),
                ),

                SizedBox(height: 14.h),

                // Start subscription.
                Center(
                  child: CustomButtonWidget(
                    onPressed: () => controller.startSubscription(
                      plan: plans[selectedPlanIndex].key,
                    ),
                    buttonText: controller.subscriptionPlan?.trialEndsAt != null
                        ? 'subscribe_now'.tr
                        : 'start_free_trial_7_days'.tr,
                    icon: Icons.auto_awesome,
                    iconColor: Colors.amber.shade200,
                    width: Dimensions.buttonWidth.w,
                    height: Dimensions.buttonHeight.h,
                    radius: Dimensions.radiusExtraLarge.r,
                    isLoading: controller.isActionLoading,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildFeatureRow(
    String feature, {
    required bool isFree,
    required ColorScheme colorScheme,
  }) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 5.h),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: Text(
                  feature,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: Dimensions.fontSizeExtraSmall.sp,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),

              Expanded(
                child: isFree
                    ? Icon(
                        Icons.done,
                        size: Dimensions.iconSizeDefault.sp,
                        color: colorScheme.onSurface,
                      )
                    : Text(
                        '—',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: Dimensions.fontSizeSmall.sp,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
              ),

              Expanded(
                child: Icon(
                  Icons.done,
                  color: colorScheme.primary,
                  size: Dimensions.iconSizeDefault.sp,
                ),
              ),
            ],
          ),
        ),

        Divider(
          height: 10.h,
          thickness: 0.7,
          color: colorScheme.onSurface.withValues(alpha: 0.1),
        ),
      ],
    );
  }
}
