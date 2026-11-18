import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:rafeek_app/core/widgets/custom_sheet_handle.dart';
import 'package:rafeek_app/core/widgets/custom_text_buttom.dart';
import 'package:rafeek_app/features/auth/controllers/auth_controller.dart';

import 'package:rafeek_app/features/subscription/bindings/subscription_binding.dart';
import 'package:rafeek_app/features/subscription/controllers/subscription_controller.dart';
import 'package:rafeek_app/features/subscription/domain/models/subscription_model.dart';
import 'package:rafeek_app/features/subscription/widgets/subscription_plans_widget.dart';
import 'package:rafeek_app/util/dimensions.dart';
import 'package:rafeek_app/util/images.dart';

class SubscriptionRequiredScreen extends StatefulWidget {
  final bool showDragHeader;
  const SubscriptionRequiredScreen({super.key, this.showDragHeader = false});

  @override
  State<SubscriptionRequiredScreen> createState() =>
      _SubscriptionRequiredScreenState();
}

class _SubscriptionRequiredScreenState
    extends State<SubscriptionRequiredScreen> {
  static const Color _darkSurface = Color(0xFF242424);
  static const Color _darkMuted = Color(0xFFB3B3B3);

  @override
  void initState() {
    super.initState();

    if (!Get.isRegistered<SubscriptionController>()) {
      SubscriptionBinding().dependencies();
    }
  }

  @override
  void dispose() {
    if (Get.isRegistered<SubscriptionController>()) {
      Get.delete<SubscriptionController>();
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final primaryColor = colorScheme.primary;

    final mutedColor = Get.isDarkMode
        ? _darkMuted
        : colorScheme.onSurface.withValues(alpha: 0.65);

    final cardColor = Get.isDarkMode
        ? _darkSurface
        : colorScheme.surfaceContainerHighest;

    return GetBuilder<SubscriptionController>(
      builder: (controller) {
        final plan = controller.subscriptionPlana;

        return AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Dimensions.paddingSizeExtraLarge,
              vertical: 15,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.showDragHeader) CustomSheetHandle(),
                  // Premium title and badge
                  Padding(
                    padding: EdgeInsetsDirectional.only(end: 15.w),
                    child: RichText(
                      text: TextSpan(
                        text: 'premium_title'.tr,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontSize: Dimensions.fontSizeExtraOverLarge.sp,
                          fontWeight: FontWeight.w900,
                          height: 1.15,
                        ),
                        children: [
                          WidgetSpan(
                            child: Container(
                              margin: EdgeInsets.symmetric(horizontal: 10),
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.w,
                                vertical: 7.h,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(),
                                borderRadius: BorderRadius.circular(30.r),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Image.asset(
                                    Images.logo,
                                    width: 20.w,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurface,
                                  ),
                                  SizedBox(width: 5.w),
                                  Text(
                                    'PREMIUM',
                                    style: TextStyle(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurface,
                                      fontSize:
                                          Dimensions.fontSizeExtraSmall.sp,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 14.h),

                  Text(
                    'premium_subtitle'.tr,
                    style: TextStyle(
                      color: mutedColor,
                      fontSize: Dimensions.fontSizeDefault.sp,
                      height: 1.6,
                    ),
                  ),

                  SizedBox(height: 18.h),

                  // Premium illustration
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: Container(
                      width: 100.w,
                      height: 100.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: primaryColor.withValues(alpha: 0.10),
                      ),
                      child: Icon(
                        Icons.workspace_premium_rounded,
                        size: 65.sp,
                        color: primaryColor,
                      ),
                    ),
                  ),

                  SizedBox(height: 24.h),
                  GetBuilder<AuthController>(
                    builder: (authController) {
                      final isPremium = authController.isPremium;
                      final trialEndsAt = authController.user?.trialEndsAt;

                      // Preserve the existing visibility condition.
                      if (!isPremium && trialEndsAt == null) {
                        return CustomButtonWidget(
                          width: Dimensions.buttonWidth.w,
                          onPressed: () {
                            if (Get.isBottomSheetOpen ?? false) Get.close(1);
                            Get.bottomSheet(
                              const SubscriptionPlansWidget(),
                              isScrollControlled: true,
                              ignoreSafeArea: false,
                              backgroundColor: Theme.of(
                                context,
                              ).scaffoldBackgroundColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(
                                    Dimensions.radiusDefault.r,
                                  ),
                                ),
                              ),
                            );
                          },
                          buttonText: 'try_premium_free_7_days'.tr,
                          icon: Icons.auto_awesome,
                          iconColor: Colors.amber.shade200,
                        );
                      }

                      return CustomButtonWidget(
                        width: Dimensions.buttonWidth.w,
                        onPressed: () {
                          // TODO:
                          // Call the trial method from
                          // SubscriptionController here.
                        },
                        buttonText: 'subscribe_now'.tr,
                      );
                    },
                  ),
                  SizedBox(height: 10.h),

                  // Premium benefits
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(Dimensions.paddingSizeDefault.w),
                    decoration: BoxDecoration(
                      color: cardColor,
                      border: Border.all(
                        color: colorScheme.onSurface.withValues(alpha: 0.12),
                      ),
                      borderRadius: BorderRadius.circular(18.r),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'premium_benefits_title'.tr,
                          style: TextStyle(
                            color: colorScheme.onSurface,
                            fontSize: Dimensions.fontSizeDefault.sp,
                            fontWeight: FontWeight.w800,
                          ),
                        ),

                        SizedBox(height: 8.h),

                        Divider(
                          color: colorScheme.onSurface.withValues(alpha: 0.12),
                        ),

                        if (controller.isLoading)
                          Center(
                            child: Padding(
                              padding: EdgeInsets.all(24.w),
                              child: CircularProgressIndicator.adaptive(),
                            ),
                          )
                        else if (plan == null)
                          Center(
                            child: Padding(
                              padding: EdgeInsets.all(12.w),
                              child: Text(
                                'no_subscription_plans'.tr,
                                style: TextStyle(
                                  fontSize: Dimensions.fontSizeExtraSmall.sp,
                                ),
                              ),
                            ),
                          )
                        else
                          ...plan.features
                              .where((feature) => !feature.isFree)
                              .take(6)
                              .map(
                                (feature) => _buildFeature(
                                  feature: feature,
                                  primaryColor: primaryColor,
                                ),
                              ),
                      ],
                    ),
                  ),

                  SizedBox(height: 16.h),

                  Center(
                    child: Text(
                      'premium_free_features_note'.tr,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: mutedColor,
                        fontSize: Dimensions.fontSizeSmall.sp,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFeature({
    required SubscriptionFeatureModel feature,
    required Color primaryColor,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 7.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (feature.key == 'sos_button')
            Icon(
              Icons.emergency_outlined,
              size: Dimensions.iconSizeDefault,
              color: primaryColor,
            )
          else
            Image.asset(
              imageUriPath(feature.key),
              width: Dimensions.iconSizeDefault,
              color: primaryColor,
            ),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              feature.label,
              style: TextStyle(
                fontSize: Dimensions.fontSizeDefault.sp,
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String imageUriPath(String key) {
    switch (key) {
      case 'smart_companion':
        return Images.smartCompanion;
      case 'lets_talk':
        return Images.middleSolution;
      case 'advanced_analytics':
        return Images.analysisIcon;
      case 'behavior_analysis':
        return Images.beatIcon;

      default:
        return Images.premium;
    }
  }
}
