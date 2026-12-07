import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:rafeek_app/core/app_options/controllers/app_options_controller.dart';
import 'package:rafeek_app/core/enums/legal_information_type.dart';
import 'package:rafeek_app/core/localization/model/goal_model.dart';

import 'package:rafeek_app/core/widgets/custom_dialog_widget.dart';
import 'package:rafeek_app/core/widgets/custom_text_buttom.dart';
import 'package:rafeek_app/core/widgets/loading_overlay_widget.dart';
import 'package:rafeek_app/core/widgets/premium_gate.dart';
import 'package:rafeek_app/features/auth/controllers/auth_controller.dart';
import 'package:rafeek_app/features/auth/domain/models/user_model.dart';
import 'package:rafeek_app/features/auth/screens/legal_information_sheet.dart';
import 'package:rafeek_app/features/profile/widgets/daily_calorie_widget.dart';
import 'package:rafeek_app/features/profile/controllers/profile_controller.dart';
import 'package:rafeek_app/features/profile/widgets/delete_acount_widget.dart';
import 'package:rafeek_app/features/subscription/bindings/subscription_binding.dart';
import 'package:rafeek_app/features/subscription/controllers/subscription_controller.dart';
import 'package:rafeek_app/features/subscription/widgets/subscription_plans_widget.dart';
import 'package:rafeek_app/helper/route_helper.dart';
import 'package:rafeek_app/util/dimensions.dart';
import 'package:rafeek_app/util/images.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: GetBuilder<AuthController>(
        builder: (authController) {
          final user = authController.user;

          if (user == null) {
            return const Center(child: CircularProgressIndicator.adaptive());
          }

          return GetBuilder<ProfileController>(
            builder: (profileController) {
              return ListView(
                padding: EdgeInsets.symmetric(
                  horizontal: Dimensions.paddingSizeDefault.w,
                ),
                children: [
                  // User information card
                  Container(
                    margin: EdgeInsets.symmetric(
                      vertical: Dimensions.paddingSizeDefault.h,
                    ),
                    padding: EdgeInsets.all(Dimensions.paddingSizeDefault.w),
                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      borderRadius: BorderRadius.circular(32.r),
                    ),
                    child: Column(
                      children: [
                        ListTile(
                          contentPadding: EdgeInsets.symmetric(horizontal: 4.w),
                          dense: true,
                          leading: CircleAvatar(
                            radius: 24.w,
                            backgroundColor: const Color(0xff2B201C),
                            child: Image.asset(
                              Images.personIcon,
                              fit: BoxFit.contain,
                            ),
                          ),
                          title: Text(
                            user.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: Dimensions.fontSizeDefault.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            (authController.isPremium
                                    ? 'premium_plan'
                                    : 'free_plan')
                                .tr,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.8),
                              fontSize: Dimensions.fontSizeSmall.sp,
                            ),
                          ),
                          trailing: CustomButtonWidget(
                            onPressed: () async {
                              await Get.toNamed(RouteHelper.editProfile);

                              if (!context.mounted) return;

                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                if (!context.mounted) return;

                                profileController.dailyCaloriesFocusNode
                                    .unfocus();
                              });
                            },
                            buttonText: 'edit'.tr,
                            textColor: Colors.white,
                            transparent: true,
                            isBorder: true,
                            borderColor: Colors.white,
                          ),
                        ),

                        SizedBox(height: 12.h),

                        _buildUserInfo(
                          context: context,
                          title: 'weight'.tr,
                          value: user.weight == null
                              ? '--'
                              : '${user.weightInUnit} ${user.weightUnit?.tr ?? ''}',
                        ),

                        SizedBox(height: 8.h),

                        _buildUserInfo(
                          context: context,
                          title: 'height'.tr,
                          value: user.height == null
                              ? '--'
                              : '${user.height} ${'cm'.tr}',
                        ),

                        SizedBox(height: 8.h),

                        _buildUserInfo(
                          context: context,
                          title: 'age'.tr,
                          value: user.age == null
                              ? '--'
                              : '${user.age} ${'years'.tr}',
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 12.h),

                  // Health goals
                  _buildUserGoal(context, profileController, user),

                  SizedBox(height: 12.h),

                  const DailyCalorieWidget(),

                  SizedBox(height: 12.h),

                  // Premium section
                  _buildPremiumWidget(context),

                  // Privacy policy and terms
                  _buildLegalLinksWidget(context),

                  SizedBox(height: 12.h),

                  // Logout and delete account
                  Row(
                    children: [
                      _buildLogoutButton(context, colorScheme, authController),

                      _buildDeleteAccountButton(
                        context,
                        colorScheme,
                        authController,
                      ),
                    ],
                  ),

                  SizedBox(height: 24.h),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildUserInfo({
    required BuildContext context,
    required String title,
    required String value,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    final lightColor = Color.lerp(colorScheme.primary, Colors.white, 0.35)!;

    return Container(
      height: 59.h,
      width: double.infinity,
      decoration: BoxDecoration(
        color: lightColor,
        borderRadius: BorderRadius.circular(32.r),
      ),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontSize: Dimensions.fontSizeDefault.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            title,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: Dimensions.fontSizeExtraSmall.sp,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserGoal(
    BuildContext context,
    ProfileController profileController,
    UserModel user,
  ) {
    final colorScheme = Theme.of(context).colorScheme;

    // Use the profile user when available, otherwise use the auth user.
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
            'health_goal'.tr,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: Dimensions.fontSizeLarge.sp,
              fontWeight: FontWeight.w600,
            ),
          ),

          SizedBox(height: 12.h),

          GetBuilder<AppOptionsController>(
            builder: (appOptionsController) {
              if (appOptionsController.isLoading &&
                  appOptionsController.goals.isEmpty) {
                return const Center(
                  child: CircularProgressIndicator.adaptive(),
                );
              }

              if (appOptionsController.goals.isEmpty) {
                return const SizedBox.shrink();
              }

              return Column(
                children: appOptionsController.goals.map((goal) {
                  final isSelected = user.goal == goal.id;

                  return Padding(
                    padding: EdgeInsets.only(bottom: 8.h),
                    child: _buildGoals(
                      context,
                      goal,
                      isSelected,
                      profileController,
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildGoals(
    BuildContext context,
    GoalModel goal,
    bool isSelected,
    ProfileController controller,
  ) {
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: double.infinity,
      height: 64.h,
      child: ElevatedButton(
        onPressed: () => controller.updateGoal(goal.id),
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: isSelected
              ? colorScheme.primary
              : colorScheme.surfaceContainerHighest,
          foregroundColor: colorScheme.onSurface,
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.r),
          ),
        ),
        child: Row(
          children: [
            Image.asset(
              goal.icon,
              width: 40.w,
              height: 40.w,
              fit: BoxFit.contain,
              color: isSelected ? Colors.white : null,
            ),

            SizedBox(width: 15.w),

            Expanded(
              child: Text(
                goal.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isSelected ? Colors.white : colorScheme.onSurface,
                  fontSize: Dimensions.fontSizeDefault.sp,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPremiumWidget(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return PremiumGate(
      child: const SizedBox.shrink(),
      builder: (authController) {
        final isPremium = authController.isPremium;
        final trialEndsAt = authController.user?.trialEndsAt;

        // Preserve the existing visibility condition.
        if (!isPremium && trialEndsAt != null) {
          return const SizedBox.shrink();
        }

        return Container(
          margin: EdgeInsets.only(bottom: 24.h),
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
              Row(
                children: [
                  Image.asset(Images.premium, width: 20.w),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      'get_premium'.tr,
                      style: TextStyle(
                        fontSize: Dimensions.fontSizeDefault.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 8.h),

              Text(
                'premium_features_description'.tr,
                style: TextStyle(fontSize: Dimensions.fontSizeSmall.sp),
              ),

              SizedBox(height: 8.h),

              Center(
                child: CustomButtonWidget(
                  onPressed: () {
                    if (!Get.isRegistered<SubscriptionController>()) {
                      SubscriptionBinding().dependencies();
                    }

                    if (isPremium) {
                      Get.dialog(
                        CustomDialogWidget(
                          title: 'cancel_free_trial_title'.tr,
                          message: 'cancel_free_trial_message'.tr,
                          confirmText: 'confirm'.tr,
                          onConfirm: () async {
                            final controller =
                                Get.find<SubscriptionController>();

                            await controller.cancelFreeTrial();
                          },
                          isDestructive: true,
                        ),
                      );
                    } else {
                      Get.bottomSheet(
                        const SubscriptionPlansWidget(),
                        isScrollControlled: true,
                        ignoreSafeArea: false,
                        backgroundColor: Theme.of(
                          context,
                        ).scaffoldBackgroundColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(Dimensions.radiusDefault.r),
                          ),
                        ),
                      );
                    }
                  },
                  margin: EdgeInsets.only(top: 5.h),
                  buttonText: isPremium
                      ? 'cancel_free_trial'.tr
                      : 'try_premium_free_7_days'.tr,
                  icon: Icons.auto_awesome,
                  iconColor: Colors.amber.shade200,
                  fontSize: Dimensions.fontSizeSmall.sp,
                  transparent: isPremium,
                  height: 44.h,
                  width: 287.w,
                  radius: Dimensions.radiusExtraLarge.r,
                  isBorder: isPremium,
                  borderColor: colorScheme.primary,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLegalLinksWidget(BuildContext context) {
    void showLegalInformation(LegalInformationType type) {
      Get.bottomSheet(
        LegalInformationSheet(type: type),
        isScrollControlled: true,
        ignoreSafeArea: false,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(Dimensions.radiusDefault.r),
          ),
        ),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        CustomButtonWidget(
          onPressed: () {
            showLegalInformation(LegalInformationType.privacy);
          },
          transparent: true,
          decoration: TextDecoration.underline,
          buttonText: 'privacy_policy'.tr,
        ),
        CustomButtonWidget(
          onPressed: () {
            showLegalInformation(LegalInformationType.terms);
          },
          transparent: true,
          decoration: TextDecoration.underline,
          buttonText: 'terms_and_conditions'.tr,
        ),
      ],
    );
  }

  Widget _buildDeleteAccountButton(
    BuildContext context,
    ColorScheme colorScheme,
    AuthController authController,
  ) {
    return CustomButtonWidget(
      onPressed: () => _showDeleteAccountConfirmation(context, authController),
      buttonText: 'delete_account'.tr,
      transparent: true,
      isLoading: authController.isDeletingAccount,
      textColor: colorScheme.primary,
      decoration: TextDecoration.underline,
    );
  }

  void _showDeleteAccountConfirmation(
    BuildContext context,
    AuthController authController,
  ) {
    Get.dialog(
      CustomDialogWidget(
        title: 'delete_account_confirmation'.tr,
        message: 'delete_account_warning'.tr,
        confirmText: 'confirm_delete'.tr,
        isDestructive: true,
        onConfirm: () async {
          Get.back();

          // User does not have a password
          if (authController.user?.hasPassword == false) {
            Get.showOverlay(
              asyncFunction: () async {
                await authController.deleteAccount(password: '');
              },
              loadingWidget: const LoadingOverlayWidget(),
            );
            return;
          }

          // User has a password
          _showDeleteAccountBottomSheet(context);
        },
      ),
    );
  }

  void _showDeleteAccountBottomSheet(BuildContext context) {
    Get.bottomSheet(
      const DeleteAcountWidget(),
      isScrollControlled: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(Dimensions.radiusDefault.r),
        ),
      ),
      enableDrag: true,
    );
  }

  Widget _buildLogoutButton(
    BuildContext context,
    ColorScheme colorScheme,
    AuthController authController,
  ) {
    return Expanded(
      flex: 2,
      child: CustomButtonWidget(
        onPressed: () {
          Get.dialog(
            CustomDialogWidget(
              title: 'logout'.tr,
              message: 'logout_confirmation'.tr,
              confirmText: 'logout'.tr,
              onConfirm: () async {
                await authController.logout();
              },
              isDestructive: true,
            ),
          );
        },
        isLoading: authController.isLoading,
        buttonText: 'logout'.tr,
        height: 44.h,
        color: const Color(0xffEF4444),
        radius: Dimensions.radiusExtraLarge.r,
      ),
    );
  }
}
